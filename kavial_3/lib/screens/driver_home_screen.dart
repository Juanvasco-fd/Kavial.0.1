import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart' as latLng;

class DriverHomeScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const DriverHomeScreen({Key? key, required this.userData}) : super(key: key);

  @override
  DriverHomeScreenState createState() => DriverHomeScreenState();
}

class DriverHomeScreenState extends State<DriverHomeScreen> {
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionStream;
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _routeNameController = TextEditingController();

  latLng.LatLng? _currentPosition;
  latLng.LatLng? _destination;
  List<latLng.LatLng> _routePoints = [];
  List<latLng.LatLng> _traveledRoute = [];
  bool _isRouteLoading = false;
  bool _isGeocoding = false;
  bool _isNavigating = false;
  double _currentSpeed = 0.0;
  double _distanceTraveled = 0.0;
  double _totalDistance = 0.0;

  List<Map<String, dynamic>> _favoriteRoutes = [];
  bool _isLoadingFavorites = false;

  int _currentMapLayer = 0;
  final List<Map<String, String>> _mapLayers = [
    {'name': 'OpenStreetMap', 'url': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'},
    {'name': 'Satélite', 'url': 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}'},
    {'name': 'Oscuro', 'url': 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png'},
  ];

  bool _isPanelOpen = false;

  static const String _apiBaseUrl = 'https://parachutic-kolton-evangelistic.ngrok-free.dev';

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    }
    _initializeLocationStream();
    _loadFavoriteRoutes();
  }

  @override
  void dispose() {
    if (!kIsWeb) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    }
    _positionStream?.cancel();
    _destinationController.dispose();
    _routeNameController.dispose();
    super.dispose();
  }

  Future<void> _initializeLocationStream() async {
    try {
      // ✅ AHORA _determinePosition se encarga de los diálogos
      final initialPosition = await _determinePosition();
      if (mounted) {
        setState(() => _currentPosition = latLng.LatLng(initialPosition.latitude, initialPosition.longitude));
        _mapController.move(_currentPosition!, 15.0);
      }

      _positionStream = Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          )
      ).listen((Position position) {
        if (!mounted) return;
        final newPoint = latLng.LatLng(position.latitude, position.longitude);
        if (_isNavigating && _currentPosition != null) {
          _distanceTraveled += _calculateDistance(_currentPosition!, newPoint) / 1000.0;
          _traveledRoute.add(newPoint);
        }
        setState(() {
          _currentPosition = newPoint;
          _currentSpeed = position.speed * 3.6;
        });
        if (_isNavigating) {
          _mapController.move(_currentPosition!, 16.0);
        }
      });

    } catch (e) {
      _showError(e.toString());
    }
  }

  // ✅ FUNCIÓN _determinePosition TOTALMENTE RECONSTRUIDA
  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // 1. VERIFICAR SI LOS SERVICIOS DE UBICACIÓN ESTÁN ACTIVOS.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled && mounted) {
      // Si no están activos, mostramos un diálogo para que el usuario los active.
      await _showLocationServiceDialog();
      serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Los servicios de ubicación son necesarios para continuar.';
      }
    }

    // 2. VERIFICAR PERMISOS DE LA APP/WEB
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'El permiso de ubicación fue denegado. No se puede iniciar el mapa.';
      }
    }
    
    if (permission == LocationPermission.deniedForever && mounted) {
      // Los permisos están bloqueados permanentemente. Guiamos al usuario.
      await _showPermissionPermanentlyDeniedDialog();
      throw 'Permiso de ubicación bloqueado. No se puede iniciar el mapa.';
    } 

    // 3. SI TODO ESTÁ BIEN, OBTENEMOS LA POSICIÓN.
    return await Geolocator.getCurrentPosition();
  }

  // ✅ NUEVO: DIÁLOGO PARA ACTIVAR SERVICIOS DE UBICACIÓN
  Future<void> _showLocationServiceDialog() async {
    if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Activar Ubicación'),
        content: const Text('Para usar el mapa, por favor activa los servicios de ubicación de tu dispositivo o navegador.'),
        actions: <Widget>[
          TextButton(child: const Text('Cancelar'), onPressed: () => Navigator.of(context).pop()),
          ElevatedButton(child: const Text('Abrir Ajustes'), onPressed: () {
            Navigator.of(context).pop();
            Geolocator.openLocationSettings();
          }),
        ],
      ),
    );
  }

  // DIÁLOGO PARA PERMISOS BLOQUEADOS
  Future<void> _showPermissionPermanentlyDeniedDialog() async {
     if (!mounted) return;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permiso de Ubicación Bloqueado'),
        content: const Text('El permiso para acceder a la ubicación ha sido bloqueado. Para usar el mapa, ve a la configuración de la aplicación (o del navegador) y activa el permiso manualmente.'),
        actions: <Widget>[
          TextButton(child: const Text('Cerrar'), onPressed: () => Navigator.of(context).pop()),
          ElevatedButton(child: const Text('Abrir Configuración'), onPressed: () {
            Navigator.of(context).pop();
            Geolocator.openAppSettings();
          }),
        ],
      ),
    );
  }

  Future<void> _getRoute() async {
    if (_destination == null || _currentPosition == null) {
      _showError('Selecciona un destino y asegura tu ubicación');
      return;
    }

    setState(() {
      _isRouteLoading = true;
      _traveledRoute = [_currentPosition!];
      _distanceTraveled = 0.0;
    });

    try {
      final result = await _getRouteFromOSRM();

      if (result != null && result['points']!.isNotEmpty) {
        _totalDistance = result['distance'] ?? _calculateDirectDistance();
        setState(() {
          _routePoints = result['points']!;
          _isNavigating = true;
          _isPanelOpen = true;
        });
        _showTemporaryMessage('✅ Ruta calculada - ${_totalDistance.toStringAsFixed(1)} km');
      } else {
        _createDirectRoute();
        _showTemporaryMessage('⚠️ No se encontró ruta. Usando línea directa.');
      }

    } catch (e) {
      _showError('Error al crear ruta: ${e.toString().replaceAll("Exception: ", "")}');
    } finally {
      if(mounted) setState(() => _isRouteLoading = false);
    }
  }

  Future<Map<String, dynamic>?> _getRouteFromOSRM() async {
    try {
      final url = 'https://router.project-osrm.org/route/v1/driving/${_currentPosition!.longitude},${_currentPosition!.latitude};${_destination!.longitude},${_destination!.latitude}?overview=full&geometries=geojson';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final coordinates = data['routes'][0]['geometry']['coordinates'];
          final distance = (data['routes'][0]['distance'] ?? 0) / 1000.0;

          return {
            'points': coordinates.map<latLng.LatLng>((coord) => latLng.LatLng(coord[1], coord[0])).toList(),
            'distance': distance,
          };
        }
      }
    } catch (e) {
      // Ignorar error para que el fallback funcione
    }
    return null;
  }

  void _createDirectRoute() {
    if (_currentPosition == null || _destination == null) return;
    _totalDistance = _calculateDirectDistance();
    setState(() {
      _routePoints = [_currentPosition!, _destination!];
      _isNavigating = true;
      _isPanelOpen = true;
    });
  }
  
  void _endRoute() {
    setState(() {
      _destination = null;
      _routePoints = [];
      _traveledRoute = [];
      _isNavigating = false;
      _isPanelOpen = false;
      _destinationController.clear();
      _totalDistance = 0.0;
      _distanceTraveled = 0.0;
    });
    _showTemporaryMessage('Ruta finalizada');
  }

  double _calculateDistance(latLng.LatLng p1, latLng.LatLng p2) {
    return latLng.Distance().as(latLng.LengthUnit.Meter, p1, p2);
  }

  double _calculateDirectDistance() {
    if (_currentPosition == null || _destination == null) return 0.0;
    return _calculateDistance(_currentPosition!, _destination!) / 1000.0;
  }

  void _changeMapLayer() {
    setState(() => _currentMapLayer = (_currentMapLayer + 1) % _mapLayers.length);
    _showTemporaryMessage('Mapa: ${_mapLayers[_currentMapLayer]['name']}');
  }

  void _centerOnCurrentLocation() {
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, 16.0);
      _showTemporaryMessage('Centrado en tu ubicación');
    }
  }
  
  Future<void> _geocodeAndSetDestination([String? address]) async {
      final targetAddress = address ?? _destinationController.text;
      if (targetAddress.isEmpty) return;

      setState(() => _isGeocoding = true);
      try {
        final url = Uri.parse('https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(targetAddress)}&format=json&limit=1&countrycodes=co');
        final response = await http.get(url, headers: {'User-Agent': 'KavialApp'});

        if (response.statusCode == 200) {
          final results = json.decode(response.body);
          if (results.isNotEmpty) {
            final lat = double.parse(results[0]['lat']);
            final lon = double.parse(results[0]['lon']);
            setState(() => _destination = latLng.LatLng(lat, lon));
            _mapController.move(_destination!, 14.0);
          } else {
            _showError('Dirección no encontrada.');
          }
        } else {
          _showError('Error del servidor.');
        }
      } catch (e) {
        _showError('Error de red: ${e.toString()}');
      } finally {
        if(mounted) setState(() => _isGeocoding = false);
      }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 5), backgroundColor: Colors.red[700]));
  }

  void _showTemporaryMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2), backgroundColor: Colors.amber[800]));
  }

  Future<void> _loadFavoriteRoutes() async {
    setState(() => _isLoadingFavorites = true);
    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/api/rutas_favoritas/${widget.userData["id"]}'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      );
      if (response.statusCode == 200) {
        setState(() => _favoriteRoutes = List<Map<String, dynamic>>.from(json.decode(response.body)));
      }
    } catch (e) {
      // Fail silently
    } finally {
      if(mounted) setState(() => _isLoadingFavorites = false);
    }
  }

  void _showSaveRouteDialog() {
    if (_destination == null) return;
    _routeNameController.text = _destinationController.text.isNotEmpty ? _destinationController.text.split(',').first : '';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guardar Ruta Favorita'),
        content: TextField(
          controller: _routeNameController,
          decoration: const InputDecoration(labelText: 'Nombre para la ruta'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            child: const Text('Cancelar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          ElevatedButton(
            child: const Text('Guardar'),
            onPressed: () {
              _saveRoute();
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  Future<void> _saveRoute() async {
    if (_destination == null || _routeNameController.text.trim().isEmpty) {
        _showError("El nombre de la ruta no puede estar vacío");
        return;
    }

    final routeData = {
      "usuario_id": widget.userData['id'],
      "nombre_ruta": _routeNameController.text.trim(),
      "destino_nombre": _destinationController.text.isNotEmpty ? _destinationController.text : 'Destino sin nombre',
      "destino_lat": _destination!.latitude,
      "destino_lon": _destination!.longitude,
    };

    try {
      final response = await http.post(
        Uri.parse('$_apiBaseUrl/api/rutas_favoritas'),
        headers: {
          'Content-Type': 'application/json',
          'ngrok-skip-browser-warning': 'true',
        },
        body: json.encode(routeData),
      );

      if (response.statusCode == 201) {
        _loadFavoriteRoutes();
        _showTemporaryMessage('Ruta guardada con éxito');
      } else {
        _showError('No se pudo guardar la ruta. Intenta otro nombre.');
      }
    } catch (e) {
      _showError('Error de red al guardar la ruta');
    }
  }

  void _showFavoritesDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return _isLoadingFavorites
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Rutas Favoritas', style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 10),
                    _favoriteRoutes.isEmpty
                      ? const Text("No tienes rutas guardadas.")
                      : Expanded(
                          child: ListView.builder(
                            itemCount: _favoriteRoutes.length,
                            itemBuilder: (context, index) {
                              final route = _favoriteRoutes[index];
                              return ListTile(
                                leading: const Icon(Icons.star, color: Colors.amber),
                                title: Text(route['nombre_ruta'] ?? 'Ruta sin nombre'),
                                subtitle: Text(route['destino_nombre'] ?? 'Destino sin nombre'),
                                onTap: () {
                                  Navigator.of(context).pop();
                                  _destinationController.text = route['destino_nombre'] ?? '';
                                  setState(() {
                                    _destination = latLng.LatLng(
                                      route['destino_lat'] ?? 0.0,
                                      route['destino_lon'] ?? 0.0,
                                    );
                                  });
                                  _getRoute();
                                },
                              );
                            },
                          ),
                        ),
                  ],
                ),
              );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modo Conductor'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(icon: const Icon(Icons.star), onPressed: _showFavoritesDialog, tooltip: 'Rutas favoritas'),
          IconButton(icon: const Icon(Icons.layers), onPressed: _changeMapLayer, tooltip: 'Cambiar mapa'),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition ?? const latLng.LatLng(6.0855, -75.3356),
              initialZoom: 15.0,
              onTap: (_, __) => FocusScope.of(context).unfocus(),
            ),
            children: [
              TileLayer(
                urlTemplate: _mapLayers[_currentMapLayer]['url'],
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: 'com.example.kavial_3',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(points: _traveledRoute, color: Colors.yellow.withOpacity(0.8), strokeWidth: 5),
                ],
              ),
              PolylineLayer(
                polylines: [
                  Polyline(points: _routePoints, color: Colors.amber, strokeWidth: 6, borderColor: Colors.black.withOpacity(0.5), borderStrokeWidth: 2),
                ],
              ),
              MarkerLayer(markers: [
                if (_destination != null)
                  Marker(
                    width: 80, height: 80, point: _destination!,
                    child: const Icon(Icons.location_on, color: Colors.red, size: 40)
                  ),
                if (_currentPosition != null)
                  Marker(
                      width: 80, height: 80, point: _currentPosition!,
                      child: const Icon(Icons.navigation_rounded, color: Colors.amber, size: 35, shadows: [Shadow(color: Colors.black, blurRadius: 10)])
                  ),
              ]),
            ],
          ),
          if (!_isNavigating)
            Positioned(
              top: 10, left: 15, right: 15,
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _destinationController,
                        decoration: const InputDecoration(
                          labelText: '¿A dónde quieres ir?',
                          contentPadding: EdgeInsets.symmetric(horizontal: 20),
                          border: InputBorder.none,
                        ),
                        onSubmitted: (_) => _geocodeAndSetDestination(),
                      ),
                    ),
                    _isGeocoding
                        ? const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator())
                        : IconButton(icon: const Icon(Icons.search), onPressed: () => _geocodeAndSetDestination()),
                  ],
                ),
              ),
            ),
          if(_isNavigating)
            Positioned(
              top: 0, left: 0, right: 0,
              child: Card(
                margin: EdgeInsets.zero,
                shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(16))),
                color: Colors.black.withOpacity(0.8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoColumn('Velocidad', _currentSpeed.toStringAsFixed(0), 'km/h'),
                      _buildInfoColumn('Recorrido', _distanceTraveled.toStringAsFixed(1), 'km'),
                      _buildInfoColumn('Restante', (_totalDistance - _distanceTraveled).clamp(0, 999).toStringAsFixed(1), 'km'),
                    ],
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 20, left: 20, right: 20,
            child: _isRouteLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                : _isNavigating
                    ? Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.cancel),
                              label: const Text('FINALIZAR'),
                              onPressed: _endRoute,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red[700],
                                minimumSize: const Size(double.infinity, 50),
                                textStyle: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton(
                            onPressed: _showSaveRouteDialog,
                            child: const Icon(Icons.save),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.amber[900],
                              minimumSize: const Size(60, 50),
                            ),
                          ),
                        ],
                      )
                    : ElevatedButton(
                        child: const Text('INICIAR RUTA'),
                        onPressed: _getRoute,
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[700], foregroundColor: Colors.black, minimumSize: const Size(double.infinity, 50)),
                      ),
          ),
          Positioned(
            bottom: 90, right: 20,
            child: FloatingActionButton(
              heroTag: 'center_fab',
              onPressed: _centerOnCurrentLocation,
              backgroundColor: Colors.black.withOpacity(0.7),
              child: const Icon(Icons.my_location, color: Colors.amber),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoColumn(String title, String value, String unit) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: const TextStyle(color: Colors.amber, fontSize: 24, fontWeight: FontWeight.bold)),
        Text('$title ($unit)', style: const TextStyle(color: Colors.white70, fontSize: 12)),
      ],
    );
  }
}

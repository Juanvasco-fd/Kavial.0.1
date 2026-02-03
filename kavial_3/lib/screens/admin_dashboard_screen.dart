// lib/screens/admin_dashboard_screen.dart
// ✅ VERSIÓN 3.3 - AÑADIDO ACCESO A LA LISTA DE CLIENTES

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'admin_chat_screen.dart';
import 'admin_client_list_screen.dart'; // ✅ IMPORTADO

// --- MODELOS DE DATOS ---
class AppUser {
  final int id;
  final String nombre;
  final String correo;
  final String createdAt;
  final String placa;
  final String tipoVehiculo;
  final String marca;
  final String modelo;
  final String fechaSoat;
  final String aseguradora;
  final String fechaTecno;
  final String centroDiagnostico;

  AppUser({
    required this.id, required this.nombre, required this.correo, required this.createdAt,
    required this.placa, required this.tipoVehiculo, required this.marca, required this.modelo,
    required this.fechaSoat, required this.aseguradora, required this.fechaTecno, required this.centroDiagnostico,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? 'N/A',
      correo: json['correo'] ?? 'N/A',
      createdAt: json['created_at'] ?? '',
      placa: json['placa'] ?? 'N/A',
      tipoVehiculo: json['tipo_vehiculo'] ?? 'N/A',
      marca: json['marca'] ?? 'N/A',
      modelo: json['modelo'] ?? 'N/A',
      fechaSoat: json['fecha_soat'] ?? 'N/A',
      aseguradora: json['aseguradora'] ?? 'N/A',
      fechaTecno: json['fecha_tecno'] ?? 'N/A',
      centroDiagnostico: json['centro_diagnostico'] ?? 'N/A',
    );
  }
}

class FavoriteRoute {
  final int id;
  final String nombreRuta;
  final String destinoNombre;

  FavoriteRoute({required this.id, required this.nombreRuta, required this.destinoNombre});

  factory FavoriteRoute.fromJson(Map<String, dynamic> json) {
    return FavoriteRoute(
      id: json['id'] ?? 0,
      nombreRuta: json['nombre_ruta'] ?? 'Ruta sin nombre',
      destinoNombre: json['destino_nombre'] ?? 'Destino sin nombre',
    );
  }
}

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  _AdminDashboardScreenState createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  bool _isLoading = true;
  List<AppUser> _users = [];
  String? _error;
  static const String _apiBaseUrl = "https://parachutic-kolton-evangelistic.ngrok-free.dev";

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await http.get(
        Uri.parse('$_apiBaseUrl/api/admin/users'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (mounted) setState(() => _users = data.map((json) => AppUser.fromJson(json)).toList());
      } else {
        if (mounted) setState(() => _error = "Error al cargar usuarios: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) setState(() => _error = "Error de conexión: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updatePassword(AppUser user, String newPassword) async {
    final url = Uri.parse('$_apiBaseUrl/api/admin/users/${user.id}/password');
    try {
      final response = await http.put(url, headers: {'Content-Type': 'application/json', 'ngrok-skip-browser-warning': 'true'}, body: json.encode({'new_password': newPassword}));
      final responseData = json.decode(response.body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(responseData['message'] ?? 'Respuesta desconocida'), backgroundColor: response.statusCode == 200 ? Colors.green : Colors.red));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error de red: ${e.toString()}'), backgroundColor: Colors.red));
    }
  }

  Future<void> _deleteUser(AppUser user) async {
    final url = Uri.parse('$_apiBaseUrl/api/admin/users/${user.id}');
    try {
      final response = await http.delete(url, headers: {'ngrok-skip-browser-warning': 'true'});
      final responseData = json.decode(response.body);
      if (response.statusCode == 200 && responseData['success'] == true) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Usuario ${user.nombre} eliminado con éxito.'), backgroundColor: Colors.green));
        setState(() => _users.removeWhere((u) => u.id == user.id));
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${responseData['error'] ?? 'No se pudo eliminar'}'), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error de red: ${e.toString()}'), backgroundColor: Colors.red));
    }
  }

  Future<List<FavoriteRoute>> _fetchFavoriteRoutes(int userId) async {
    final url = Uri.parse('$_apiBaseUrl/api/rutas_favoritas/$userId');
    try {
      final response = await http.get(url, headers: {'ngrok-skip-browser-warning': 'true'});
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => FavoriteRoute.fromJson(json)).toList();
      } else {
        throw Exception('Error al cargar las rutas: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 30, 30, 30),
      appBar: AppBar(
        title: const Text('Panel de Administrador'),
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            color: const Color.fromARGB(255, 45, 45, 45),
            child: ListTile(
              leading: const Icon(Icons.people_outline, color: Colors.white),
              title: const Text('Ver Lista de Clientes', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AdminClientListScreen())),
            ),
          ),
          Card(
            margin: const EdgeInsets.fromLTRB(12, 6, 12, 12),
            color: const Color.fromARGB(255, 45, 45, 45),
            child: ListTile(
              leading: const Icon(Icons.chat_bubble_outline, color: Colors.white),
              title: const Text('Moderar Chat Global', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white70, size: 16),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (context) => const AdminChatScreen())),
            ),
          ),
          const Divider(indent: 20, endIndent: 20, color: Colors.white24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text('Usuarios Recientes', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.orange)));
    if (_error != null) return Center(child: Padding(padding: const EdgeInsets.all(16.0), child: Text(_error!, style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center)));
    if (_users.isEmpty) return const Center(child: Text('No se encontraron usuarios.', style: TextStyle(color: Colors.white70)));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final user = _users[index];
        return Card(
          color: const Color.fromARGB(255, 45, 45, 45),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
          elevation: 2,
          child: ListTile(
            leading: CircleAvatar(backgroundColor: Colors.orangeAccent, child: Text(user.nombre.isNotEmpty ? user.nombre[0].toUpperCase() : '?', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
            title: Text(user.nombre, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            subtitle: Text(user.correo, style: const TextStyle(color: Colors.white70)),
            trailing: IconButton(icon: const Icon(Icons.more_vert, color: Colors.white70), onPressed: () => _showUserOptions(user)),
          ),
        );
      },
    );
  }

  void _showUserOptions(AppUser user) {
    showModalBottomSheet(
      backgroundColor: const Color.fromARGB(255, 45, 45, 45),
      context: context,
      builder: (context) => Wrap(children: [
        ListTile(leading: const Icon(Icons.directions_car, color: Colors.white70), title: const Text('Ver Vehículo', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(context); _showVehicleDetailsDialog(user); }),
        const Divider(height: 1, color: Colors.white24),
        ListTile(leading: const Icon(Icons.star_outline, color: Colors.white70), title: const Text('Ver Rutas Favoritas', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(context); _showFavoriteRoutesDialog(user); }),
        const Divider(height: 1, color: Colors.white24),
        ListTile(leading: const Icon(Icons.lock_reset, color: Colors.white70), title: const Text('Cambiar Contraseña', style: TextStyle(color: Colors.white)), onTap: () { Navigator.pop(context); _showChangePasswordDialog(user); }),
        const Divider(height: 1, color: Colors.white24),
        ListTile(leading: Icon(Icons.delete_forever, color: Colors.orange[800]), title: Text('Eliminar Usuario', style: TextStyle(color: Colors.orange[800])), onTap: () { Navigator.pop(context); _showDeleteConfirmationDialog(user); }),
      ]),
    );
  }

  void _showVehicleDetailsDialog(AppUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 30, 30, 30),
        title: Text('Vehículo de ${user.nombre}', style: const TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: ListBody(children: <Widget>[
            _buildDetailRow('Placa', user.placa), _buildDetailRow('Tipo', user.tipoVehiculo), _buildDetailRow('Marca', user.marca), _buildDetailRow('Modelo', user.modelo),
            const Divider(height: 20, color: Colors.white24), _buildDetailRow('Venc. SOAT', _formatDate(user.fechaSoat, simple: true)), _buildDetailRow('Aseguradora', user.aseguradora),
            const Divider(height: 20, color: Colors.white24), _buildDetailRow('Venc. Tecnomecánica', _formatDate(user.fechaTecno, simple: true)), _buildDetailRow('Centro Diag.', user.centroDiagnostico),
          ]),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar', style: TextStyle(color: Colors.orange)))],
      ),
    );
  }

  void _showFavoriteRoutesDialog(AppUser user) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 30, 30, 30),
          title: Text('Rutas de ${user.nombre}', style: const TextStyle(color: Colors.white)),
          content: SizedBox(
            width: double.maxFinite,
            child: FutureBuilder<List<FavoriteRoute>>(
              future: _fetchFavoriteRoutes(user.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.orange)));
                }
                if (snapshot.hasError) {
                  return Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red));
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('Este usuario no tiene rutas guardadas.', style: TextStyle(color: Colors.white70)));
                }
                final routes = snapshot.data!;
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: routes.length,
                  itemBuilder: (context, index) {
                    final route = routes[index];
                    return ListTile(
                      leading: const Icon(Icons.star, color: Colors.amber),
                      title: Text(route.nombreRuta, style: const TextStyle(color: Colors.white)),
                      subtitle: Text(route.destinoNombre, style: const TextStyle(color: Colors.white70)),
                    );
                  },
                );
              },
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cerrar', style: TextStyle(color: Colors.orange)))],
        );
      },
    );
  }

  Widget _buildDetailRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('$title:', style: const TextStyle(color: Colors.white70)), Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.right))]),
    );
  }

  void _showChangePasswordDialog(AppUser user) {
    final passwordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 30, 30, 30),
        title: Text('Nueva Contraseña para ${user.nombre}', style: const TextStyle(color: Colors.white)),
        content: Form(key: formKey, child: TextFormField(controller: passwordController, obscureText: true, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Nueva Contraseña', labelStyle: const TextStyle(color: Colors.white70), border: const OutlineInputBorder()))),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.white70))), ElevatedButton(onPressed: () { if (formKey.currentState!.validate()) { _updatePassword(user, passwordController.text); Navigator.pop(context); } }, child: const Text('Actualizar'), style: ElevatedButton.styleFrom(backgroundColor: Colors.orange))],
      ),
    );
  }

  void _showDeleteConfirmationDialog(AppUser user) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color.fromARGB(255, 30, 30, 30),
        title: const Text('Confirmar Eliminación', style: const TextStyle(color: Colors.white)),
        content: Text('¿Estás seguro de que quieres eliminar a ${user.nombre}? Esta acción no se puede deshacer.', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.white70))),
          ElevatedButton(onPressed: () { _deleteUser(user); Navigator.pop(context); }, child: const Text('ELIMINAR'), style: ElevatedButton.styleFrom(backgroundColor: Colors.red[900]))
        ],
      ),
    );
  }

  String _formatDate(String isoDate, {bool simple = false}) {
    if (isoDate.isEmpty || isoDate == 'N/A') return 'N/A';
    try {
      final date = DateTime.parse(isoDate);
      if (simple) return '${date.day}/${date.month}/${date.year}';
      return '${date.day}/${date.month}/${date.year} a las ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return isoDate;
    }
  }
}

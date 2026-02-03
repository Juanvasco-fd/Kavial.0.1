// lib/screens/soat_tecno.dart
// ✅ VERSIÓN CORREGIDA CON ESTRUCTURA DE DATOS SEPARADA

import 'package:flutter/material.dart';
import 'package:kavial/api_service.dart';

class SoatTecnoScreen extends StatefulWidget {
  final String nombreUsuario;

  const SoatTecnoScreen({Key? key, required this.nombreUsuario}) : super(key: key);

  @override
  _SoatTecnoScreenState createState() => _SoatTecnoScreenState();
}

class _SoatTecnoScreenState extends State<SoatTecnoScreen> {
  final _placaController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _vehicleData;
  Map<String, dynamic>? _soatData;
  Map<String, dynamic>? _tecnicoData;
  String? _errorMessage;

  Future<void> _verificarPlaca() async {
    final placa = _placaController.text.trim();

    if (placa.isEmpty) {
      _showError("❌ Debes ingresar una placa");
      return;
    }
    if (!_isValidPlaca(placa)) {
      _showError("❌ Formato de placa inválido (ej: ABC-123 o ABC12A)");
      return;
    }

    setState(() {
      _isLoading = true;
      _vehicleData = null;
      _soatData = null;
      _tecnicoData = null;
      _errorMessage = null;
    });

    try {
      final vehicleData = await ApiService.verificarPlaca(placa);

      if (mounted) {
        setState(() {
          _vehicleData = {
            'placa': vehicleData['placa'] ?? placa.toUpperCase(),
            'nombre_propietario': vehicleData['nombre_propietario'] ?? 'No disponible',
            'tipo_vehiculo': vehicleData['tipo_vehiculo'] ?? 'No disponible',
            'marca': vehicleData['marca'] ?? 'No disponible',
            'modelo': vehicleData['modelo'] ?? 'No disponible',
          };

          //DATOS ESPECÍFICOS PARA SOAT
          _soatData = {
            'numero_soat': vehicleData['numero_soat'] ?? 'No registrado',
            'fecha_vencimiento_soat': vehicleData['fecha_soat'] ?? vehicleData['fecha_vencimiento_soat'] ?? 'No registrado',
            'aseguradora': vehicleData['aseguradora'] ?? 'No disponible',
            'estado_soat': _determinarEstadoSOAT(vehicleData['fecha_soat'] ?? vehicleData['fecha_vencimiento_soat']),
          };

          // ✅ DATOS ESPECÍFICOS PARA TECNOMECÁNICA
          _tecnicoData = {
            'fecha_vencimiento_tecnomecanica': vehicleData['fecha_tecno'] ?? vehicleData['fecha_vencimiento_tecnomecanica'] ?? 'No registrado',
            'centro_diagnostico': vehicleData['centro_diagnostico'] ?? 'No disponible',
            'estado_tecnomecanica': _determinarEstadoTecno(vehicleData['fecha_tecno'] ?? vehicleData['fecha_vencimiento_tecnomecanica']),
          };
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = e.toString().replaceAll("Exception: ", "");
        });
        _showError('❌ ${_errorMessage}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _determinarEstadoSOAT(String? fechaVencimiento) {
    if (fechaVencimiento == null || fechaVencimiento.isEmpty || fechaVencimiento == 'No registrado') {
      return 'No registrado';
    }

    try {
      final vencimiento = DateTime.parse(fechaVencimiento);
      final hoy = DateTime.now();
      final diferencia = vencimiento.difference(hoy).inDays;

      if (diferencia < 0) return 'VENCIDO';
      if (diferencia <= 30) return 'POR VENCER';
      return 'VIGENTE';
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  String _determinarEstadoTecno(String? fechaVencimiento) {
    if (fechaVencimiento == null || fechaVencimiento.isEmpty || fechaVencimiento == 'No registrado') {
      return 'No registrado';
    }

    try {
      final vencimiento = DateTime.parse(fechaVencimiento);
      final hoy = DateTime.now();
      final diferencia = vencimiento.difference(hoy).inDays;

      if (diferencia < 0) return 'VENCIDO';
      if (diferencia <= 30) return 'POR VENCER';
      return 'VIGENTE';
    } catch (e) {
      return 'Fecha inválida';
    }
  }

  bool _isValidPlaca(String placa) {
    final regex = RegExp(r'^[A-Z]{3}-?(\d{3}|\d{2}[A-Z])$', caseSensitive: false);
    return regex.hasMatch(placa);
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'OK',
            textColor: Colors.white,
            onPressed: () {},
          ),
        ),
      );
    }
  }

  void _limpiarFormulario() {
    _placaController.clear();
    setState(() {
      _vehicleData = null;
      _soatData = null;
      _tecnicoData = null;
      _errorMessage = null;
    });
  }

  @override
  void dispose() {
    _placaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar SOAT y Tecno'),
        centerTitle: true,
        backgroundColor: Colors.orange,
        elevation: 0,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/verificar_documentos.jpeg',
            fit: BoxFit.cover,
          ),
          Container(
            color: Colors.black.withOpacity(0.7),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '¡Hola, ${widget.nombreUsuario}!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Ingresa una placa para verificar su estado',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 30),

                TextField(
                  controller: _placaController,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                  textCapitalization: TextCapitalization.characters,
                  enabled: !_isLoading,
                  decoration: InputDecoration(
                    hintText: 'ABC-123 o ABC12A',
                    hintStyle: TextStyle(color: Colors.white.withOpacity(0.3)),
                    filled: true,
                    fillColor: const Color.fromARGB(255, 40, 40, 40),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.directions_car, color: Colors.orange),
                  ),
                  onSubmitted: (_) => _verificarPlaca(),
                ),
                const SizedBox(height: 20),

                _isLoading
                    ? const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: Colors.orange),
                      SizedBox(height: 16),
                      Text(
                        'Verificando placa...',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                )
                    : ElevatedButton(
                  onPressed: _verificarPlaca,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'VERIFICAR',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 40),

                if (_vehicleData != null) ...[
                  _buildVehicleCard(_vehicleData!),
                  const SizedBox(height: 16),
                  if (_soatData != null) _buildSoatCard(_soatData!),
                  const SizedBox(height: 16),
                  if (_tecnicoData != null) _buildTecnicoCard(_tecnicoData!),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _limpiarFormulario,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Verificar otra placa'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[700],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ] else if (_errorMessage != null) ...[
                  Card(
                    color: Colors.red.withOpacity(0.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          const Icon(Icons.error, color: Colors.red, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.red, fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleCard(Map<String, dynamic> data) {
    return Card(
      color: const Color.fromARGB(255, 45, 45, 45),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                data['placa']?.toString().toUpperCase() ?? 'PLACA',
                style: const TextStyle(
                  color: Colors.orange,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(color: Colors.white24, height: 30),
            _buildResultRow(Icons.person, 'Propietario', data['nombre_propietario'] ?? 'N/A'),
            _buildResultRow(Icons.directions_car, 'Tipo de Vehículo', data['tipo_vehiculo'] ?? 'N/A'),
            _buildResultRow(Icons.business_center, 'Marca', data['marca'] ?? 'N/A'),
            _buildResultRow(Icons.model_training, 'Modelo', data['modelo'] ?? 'N/A'),
          ],
        ),
      ),
    );
  }

  Widget _buildSoatCard(Map<String, dynamic> data) {
    final estado = data['estado_soat'] ?? 'No registrado';
    Color colorEstado = Colors.green;

    if (estado == 'VENCIDO') colorEstado = Colors.red;
    if (estado == 'POR VENCER') colorEstado = Colors.orange;

    return Card(
      color: const Color.fromARGB(255, 60, 45, 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: colorEstado, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                '📋 CERTIFICADO SOAT',
                style: TextStyle(
                  color: Colors.orange,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(color: Colors.white24, height: 20),
            _buildResultRow(
              Icons.calendar_today,
              'Vencimiento',
              _formatDate(data['fecha_vencimiento_soat']),
            ),
            _buildResultRow(
              Icons.business,
              'Aseguradora',
              data['aseguradora'] ?? 'No disponible',
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: colorEstado.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colorEstado),
              ),
              child: Text(
                'ESTADO: $estado',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorEstado,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTecnicoCard(Map<String, dynamic> data) {
    final estado = data['estado_tecnomecanica'] ?? 'No registrado';
    Color colorEstado = Colors.green;

    if (estado == 'VENCIDO') colorEstado = Colors.red;
    if (estado == 'POR VENCER') colorEstado = Colors.orange;

    return Card(
      color: const Color.fromARGB(255, 0, 45, 60),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: colorEstado, width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: Text(
                '🔧 REVISIÓN TECNOMECÁNICA',
                style: TextStyle(
                  color: Colors.lightBlue,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(color: Colors.white24, height: 20),
            _buildResultRow(
              Icons.calendar_today,
              'Vencimiento',
              _formatDate(data['fecha_vencimiento_tecnomecanica']),
            ),
            _buildResultRow(
              Icons.location_on,
              'Centro de Diagnóstico',
              data['centro_diagnostico'] ?? 'No disponible',
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: colorEstado.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: colorEstado),
              ),
              child: Text(
                'ESTADO: $estado',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorEstado,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Colors.orangeAccent, size: 20),
          const SizedBox(width: 15),
          Text(
            '$title: ',
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty || dateString == 'No registrado') {
      return 'No registrado';
    }
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return dateString;
    }
  }
}
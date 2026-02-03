// lib/screens/register_screen.dart
// ✅ VERSIÓN SIMPLIFICADA CON CAMPOS ESENCIALES

import 'package:flutter/material.dart';
import 'package:kavial/api_service.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({Key? key}) : super(key: key);

  @override
  _RegistrationScreenState createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  // Controladores para los campos del formulario - DATOS PERSONALES
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _telefonoController = TextEditingController();

  // CONTROLADORES SIMPLIFICADOS - DATOS ESENCIALES DEL VEHÍCULO
  final _placaController = TextEditingController();
  final _tipoVehiculoController = TextEditingController();
  final _marcaController = TextEditingController();
  final _modeloController = TextEditingController();
  final _fechaSoatController = TextEditingController();
  final _aseguradoraController = TextEditingController();
  final _fechaTecnoController = TextEditingController();
  final _centroDiagnosticoController = TextEditingController();

  @override
  void dispose() {
    // Dispose de todos los controladores
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _telefonoController.dispose();
    _placaController.dispose();
    _tipoVehiculoController.dispose();
    _marcaController.dispose();
    _modeloController.dispose();
    _fechaSoatController.dispose();
    _aseguradoraController.dispose();
    _fechaTecnoController.dispose();
    _centroDiagnosticoController.dispose();
    super.dispose();
  }

  // Lógica para registrar al usuario - ACTUALIZADA CON CAMPOS SIMPLIFICADOS
  Future<void> _register() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      try {
        final registrationData = {
          "nombre": _nombreController.text.trim(),
          "correo": _correoController.text.trim(),
          "contrasena": _contrasenaController.text.trim(),
          "telefono": _telefonoController.text.trim(),
          "vehiculo": {
            "placa": _placaController.text.trim().toUpperCase(),
            "tipo_vehiculo": _tipoVehiculoController.text.trim(),
            "marca": _marcaController.text.trim(), // ✅ MARCA DEL VEHÍCULO
            "modelo": _modeloController.text.trim(), // ✅ MODELO DEL VEHÍCULO
            "fecha_soat": _fechaSoatController.text,
            "aseguradora": _aseguradoraController.text.trim(), // ✅ ASEGURADORA
            "fecha_tecno": _fechaTecnoController.text,
            "centro_diagnostico": _centroDiagnosticoController.text.trim(), // ✅ CENTRO DIAGNÓSTICO
          }
        };

        await ApiService.registerUser(registrationData);

        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('¡Registro exitoso! Ahora puedes iniciar sesión.'),
          backgroundColor: Colors.green,
        ));
        Navigator.of(context).pop();

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: ${e.toString().replaceAll("Exception: ", "")}'),
          backgroundColor: Colors.red,
        ));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  // Función para mostrar el selector de fecha (sin cambios)
  Future<void> _selectDate(BuildContext context, TextEditingController controller) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      controller.text = "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 30, 30, 30),
      appBar: AppBar(
        title: const Text('Crea tu Cuenta de Conductor'),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // --- Sección de Datos Personales ---
              const Text(
                'Tus Datos Personales',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orangeAccent),
              ),
              const SizedBox(height: 16),
              _buildTextField(controller: _nombreController, label: 'Nombre Completo', icon: Icons.person),
              const SizedBox(height: 12),
              _buildTextField(controller: _correoController, label: 'Correo Electrónico', icon: Icons.email, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _buildTextField(controller: _contrasenaController, label: 'Contraseña', icon: Icons.lock, obscureText: true),
              const SizedBox(height: 12),
              _buildTextField(controller: _telefonoController, label: 'Teléfono (Opcional)', icon: Icons.phone, keyboardType: TextInputType.phone),

              const SizedBox(height: 32),

              // --- Sección de Datos del Vehículo - EXPANDIDA ---
              const Text(
                'Datos de tu Vehículo',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.orangeAccent),
              ),
              const SizedBox(height: 16),

              // ✅ FILA PARA PLACA Y TIPO DE VEHÍCULO
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(controller: _placaController, label: 'Placa', icon: Icons.confirmation_number, textCapitalization: TextCapitalization.characters),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(controller: _tipoVehiculoController, label: 'Tipo (Moto/Carro)', icon: Icons.two_wheeler),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ✅ FILA PARA MARCA Y MODELO
              Row(
                children: [
                  Expanded(
                    child: _buildTextField(controller: _marcaController, label: 'Marca', icon: Icons.business_center),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(controller: _modeloController, label: 'Modelo', icon: Icons.model_training),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ✅ SECCIÓN SOAT
              const Text(
                'Información SOAT',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(controller: _fechaSoatController, label: 'Vencimiento SOAT'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(controller: _aseguradoraController, label: 'Aseguradora', icon: Icons.security),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // ✅ SECCIÓN TECNOMECÁNICA
              const Text(
                'Información Tecnomecánica',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildDateField(controller: _fechaTecnoController, label: 'Vencimiento Tecno'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildTextField(controller: _centroDiagnosticoController, label: 'Centro Diagnóstico', icon: Icons.location_on),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // --- Botón de Registro ---
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.orange))
                  : ElevatedButton(
                onPressed: _register,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.black,
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  elevation: 10,
                ),
                child: const Text('Completar Registro'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ MÉTODO REUTILIZABLE PARA CREAR CAMPOS DE TEXTO
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      textCapitalization: textCapitalization,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.orangeAccent),
        prefixIcon: Icon(icon, color: Colors.orangeAccent),
        filled: true,
        fillColor: const Color.fromARGB(255, 40, 40, 40),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.orangeAccent)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.orange, width: 2)),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.redAccent, width: 1)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.red, width: 2)),
      ),
      validator: (v) => v!.isEmpty && !label.contains('Opcional') ? 'Este campo es requerido' : null,
    );
  }

  // ✅ MÉTODO REUTILIZABLE PARA CAMPOS DE FECHA
  Widget _buildDateField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: true,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.orangeAccent),
        prefixIcon: const Icon(Icons.calendar_today, color: Colors.orangeAccent),
        filled: true,
        fillColor: const Color.fromARGB(255, 40, 40, 40),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.orangeAccent)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Colors.orange, width: 2)),
      ),
      onTap: () => _selectDate(context, controller),
      validator: (v) => v!.isEmpty ? 'Debes seleccionar una fecha' : null,
    );
  }
}
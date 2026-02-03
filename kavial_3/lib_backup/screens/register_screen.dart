import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  // Controladores para cada campo
  final nombreController = TextEditingController();
  final cedulaController = TextEditingController();
  final telefonoController = TextEditingController();
  final tipoVehiculoController = TextEditingController();
  final placaController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool _isLoading = false;

  // ✅ URL CORREGIDA - Apunta a nuestra API de ngrok
  final String baseUrl = "https://parachutic-kolton-evangelistic.ngrok-free.dev";

  Future<void> register() async {
    // Validar campos requeridos
    if (nombreController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("❌ Complete los campos requeridos")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // ✅ LLAMADA CORREGIDA a nuestra API
      final response = await http.post(
        Uri.parse("$baseUrl/api/crear_usuario.php"), // ← URL correcta
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nombre": nombreController.text,
          "correo": emailController.text,
          "contrasena": passwordController.text,
          "telefono":
              telefonoController.text.isEmpty ? null : telefonoController.text,
        }),
      );

      final data = jsonDecode(response.body);

      if (data["success"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("✅ Usuario creado con éxito")),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ Error: ${data['error'] ?? 'Error desconocido'}"),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Error de conexión: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registro'),
        centerTitle: true,
        backgroundColor: const Color.fromARGB(255, 30, 30, 30),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 30),
            const Text(
              'Crear nueva cuenta',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Colors.orangeAccent,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),

            // Campos requeridos para la API
            _buildTextField(
              label: 'Nombre completo *',
              icon: Icons.person,
              controller: nombreController,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              label: 'Cédula',
              icon: Icons.badge,
              controller: cedulaController,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              label: 'Número de teléfono',
              icon: Icons.phone,
              controller: telefonoController,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              label: 'Tipo de vehículo',
              icon: Icons.directions_car,
              controller: tipoVehiculoController,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              label: 'Placa',
              icon: Icons.confirmation_number,
              controller: placaController,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              label: 'Email *',
              icon: Icons.email,
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              label: 'Contraseña *',
              icon: Icons.lock,
              controller: passwordController,
              obscureText: true,
            ),
            const SizedBox(height: 30),

            // Botón de registro
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton.icon(
                  onPressed: register,
                  icon: const Icon(Icons.person_add),
                  label: const Text(
                    'Crear cuenta',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    elevation: 10,
                    shadowColor: Colors.orangeAccent,
                  ),
                ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required IconData icon,
    required TextEditingController controller,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.orangeAccent),
        prefixIcon: Icon(icon, color: Colors.orangeAccent),
        filled: true,
        fillColor: const Color.fromARGB(255, 40, 40, 40),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.orangeAccent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.orange, width: 2),
        ),
      ),
    );
  }
}

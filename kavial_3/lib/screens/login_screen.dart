// lib/screens/login_screen.dart
// Navega  a 'HomeScreen' DESPUÉS DEL LOGIN

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// ¡LA CLAVE! ESTE LOGIN IMPORTA Y NAVEGA A TU 'home_screen.dart'
import 'package:kavial/screens/home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool _isLoading = false;
  final String baseUrl = "https://parachutic-kolton-evangelistic.ngrok-free.dev";

  Future<void> login() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("❌ Email y contraseña son requeridos")));
      return;
    }
    setState(() => _isLoading = true);
    final loginUrl = Uri.parse("$baseUrl/api/login");

    try {
      final response = await http.post(loginUrl, headers: {"Content-Type": "application/json"}, body: jsonEncode({"correo": emailController.text.trim(), "contrasena": passwordController.text.trim()})).timeout(const Duration(seconds: 20));
      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["status"] == "success") {
        final userData = data['data'] as Map<String, dynamic>;

        if (!mounted) return;

        // ✅ ¡AQUÍ ESTÁ LA NAVEGACIÓN QUE TÚ QUIERES!
        // DESPUÉS DEL LOGIN, VA AL HomeScreen Y LE PASA LOS DATOS.
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(userData: userData),
          ),
        );

      } else {
        final errorMessage = data['message'] ?? 'Credenciales incorrectas';
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ $errorMessage"), backgroundColor: Colors.red));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("❌ Error de conexión: ${e.toString()}"), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // La interfaz de Login no cambia...
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 30, 30, 30),
      appBar: AppBar(title: const Text('Iniciar Sesión'), centerTitle: true, backgroundColor: Colors.orange),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 40),
            const Icon(Icons.drive_eta, color: Colors.orange, size: 100),
            const SizedBox(height: 20),
            const Text("Bienvenido de Nuevo", textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 40),
            TextField(controller: emailController, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Email', labelStyle: const TextStyle(color: Colors.orangeAccent), prefixIcon: const Icon(Icons.email, color: Colors.orangeAccent), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))), keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 20),
            TextField(controller: passwordController, style: const TextStyle(color: Colors.white), decoration: InputDecoration(labelText: 'Contraseña', labelStyle: const TextStyle(color: Colors.orangeAccent), prefixIcon: const Icon(Icons.lock, color: Colors.orangeAccent), border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))), obscureText: true),
            const SizedBox(height: 30),
            _isLoading ? const Center(child: CircularProgressIndicator(color: Colors.orange)) : ElevatedButton(onPressed: login, style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 18), backgroundColor: Colors.orange, foregroundColor: Colors.black), child: const Text('ENTRAR', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
          ],
        ),
      ),
    );
  }
}

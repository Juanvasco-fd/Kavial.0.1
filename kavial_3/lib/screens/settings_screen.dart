// lib/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:kavial/screens/login_screen.dart'; // Importamos la pantalla de login

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  // --- MÉTODO PARA CERRAR SESIÓN ---
  Future<void> _logout(BuildContext context) async {
    // Aquí podrías limpiar datos guardados en el futuro (SharedPreferences, etc.)

    // Navegamos de vuelta al Login y eliminamos todas las pantallas anteriores
    // para que el usuario no pueda "volver" con el botón de atrás.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 30, 30, 30),
      appBar: AppBar(
        title: const Text('Configuración'),
        backgroundColor: Colors.orange,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.settings, color: Colors.white54, size: 80),
            const SizedBox(height: 20),
            const Text(
              'Ajustes de la Aplicación',
              style: TextStyle(color: Colors.white, fontSize: 22),
            ),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text('CERRAR SESIÓN', style: TextStyle(color: Colors.white)),
              onPressed: () => _logout(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

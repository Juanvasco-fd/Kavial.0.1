// lib/screens/profile_screen.dart
//Esta pantalla muestra los datos del usuario

import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const ProfileScreen({Key? key, required this.userData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Extraemos los datos para que sea más fácil usarlos
    final String nombre = userData['nombre'] ?? 'No disponible';
    final String correo = userData['correo'] ?? 'No disponible';
    final String telefono = userData['telefono'] ?? 'No registrado';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        backgroundColor: Colors.orangeAccent,
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo de pantalla
          Image.asset(
            'assets/images/inicio.jpeg', // Puedes cambiar esta imagen
            fit: BoxFit.cover,
          ),
          // Capa oscura para mejorar la legibilidad
          Container(
            color: Colors.black.withOpacity(0.6),
          ),
          // Contenido de la pantalla
          Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 20),
                // Ícono de perfil grande
                const CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.orangeAccent,
                  child: Icon(Icons.person, size: 80, color: Colors.black),
                ),
                const SizedBox(height: 20),
                // Nombre del usuario
                Text(
                  nombre,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                // Correo del usuario
                Text(
                  correo,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                  ),
                ),
                const Divider(color: Colors.white24, height: 60, indent: 30, endIndent: 30),
                // Tarjeta con la información detallada
                Card(
                  color: const Color.fromARGB(255, 45, 45, 45),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      children: [
                        _buildInfoRow(Icons.email, 'Correo Electrónico', correo),
                        const SizedBox(height: 16),
                        _buildInfoRow(Icons.phone, 'Teléfono', telefono),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget reutilizable para mostrar una fila de información
  Widget _buildInfoRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, color: Colors.orangeAccent, size: 24),
        const SizedBox(width: 16),
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16)),
        const Spacer(),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

import 'package:flutter/material.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // se elimina  el Scaffold para evitar conflictos.
    // Ahora es un widget simple que puede ser mostrado dentro de HomeScreen.
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.dashboard, size: 100, color: Colors.orangeAccent),
          const SizedBox(height: 20),
          const Text(
            'Pantalla Principal',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text('Bienvenido a tu app Kavial'),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {},
            child: const Text('Acción Principal'),
          ),
        ],
      ),
    );
  }
}

// lib/screens/test_screen.dart
//Pantalla de pruebas limpias

import 'package:flutter/material.dart';

class TestScreen extends StatefulWidget {
  const TestScreen({Key? key}) : super(key: key);

  @override
  State<TestScreen> createState() => _TestScreenState();
}

class _TestScreenState extends State<TestScreen> {
  String _message = "Presiona el botón para probar algo.";

  void _runTest() {
    // Aquí puedes poner cualquier código que quieras probar.
    // Por ejemplo, una llamada a un método del ApiService.
    setState(() {
      _message = "¡La prueba se ejecutó! La hora es: ${DateTime.now().toIso8601String()}";
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Prueba ejecutada con éxito."),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 30, 30, 30),
      appBar: AppBar(
        title: const Text('Pantalla de Pruebas'),
        backgroundColor: Colors.teal, // Un color diferente para distinguirla
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Icon(Icons.science, color: Colors.tealAccent, size: 80),
              const SizedBox(height: 20),
              Text(
                'Estado de la Prueba:',
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
              const SizedBox(height: 10),
              Text(
                _message,
                style: TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _runTest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                ),
                child: const Text(
                  'EJECUTAR PRUEBA',
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

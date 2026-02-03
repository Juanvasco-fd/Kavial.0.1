import 'package:flutter/material.dart';
import 'chat_screen.dart';

// Esta clase representa la pantalla principal del conductor.
// Usamos StatelessWidget porque su estado no cambia por ahora.
class DriverHomeScreen extends StatelessWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Fondo oscuro con tono azul futurista.
      backgroundColor: Colors.orange,

      // AppBar con estilo futurista
      appBar: AppBar(
        backgroundColor: Colors.blueGrey,
        title: const Text(
          'Perfil',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.orange, // Color brillante estilo neón
          ),
        ),
        centerTitle: true,
        elevation: 10,
        shadowColor: Colors.orangeAccent,
      ),

      // Cuerpo principal con contenido centrado
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Texto principal
            const Text(
              '¡Bienvenido, conductor!',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 40),

            // Botón "Ir a Mis Vehículos" (ejemplo de botón reutilizable)
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChatScreen()),
                ); // Aquí podrías navegar a otra pantalla con Navigator.push
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: Colors.black,
                elevation: 20,
                shadowColor: Colors.orange,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 18,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Foro Comunicativo',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),

            const SizedBox(height: 20),

            // Botón secundario
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Volver atrás
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                foregroundColor: const Color.fromARGB(255, 0, 0, 0),
                shadowColor: Colors.orange,
                padding: const EdgeInsets.symmetric(
                  horizontal: 35,
                  vertical: 16,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}

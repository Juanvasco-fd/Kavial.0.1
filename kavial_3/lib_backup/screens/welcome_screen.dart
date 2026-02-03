import 'package:flutter/material.dart';
import 'test_api_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  void _navigateToTestAPI(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TestApiScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Fondo de imagen
          const Image(
            image: AssetImage('assets/images/trafic.png'),
            fit: BoxFit.cover,
          ),

          // Contenido principal
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 100),

              const Text(
                'WELCOME DRIVERS',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                'INICIO DE PRUEBA  aaaa',
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),

              const Spacer(),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Column(
                  children: [
                    // Botón INICIAR SESIÓN
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {},
                        child: const Text('INICIAR SESIÓN'),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Botón REGISTRARSE
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {},
                        child: const Text('REGISTRARSE y un '),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // ✅ BOTÓN DE PRUEBA API (SIMPLIFICADO)
                    SizedBox(
                      width: double.infinity,
                      height: 45,
                      child: ElevatedButton(
                        onPressed: () => _navigateToTestAPI(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        child: const Text('PROBAR CONEXIÓN API'),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 80),
            ],
          ),
        ],
      ),
    );
  }
}

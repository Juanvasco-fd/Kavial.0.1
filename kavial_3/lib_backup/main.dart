import 'dart:async';
import 'package:flutter/material.dart';

// 🔹 Firebase (asegúrate de tener firebase_core en pubspec.yaml)
//import 'package:firebase_core/firebase_core.dart';

// 🔹 Tus pantallas
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/home_screen.dart';
import 'screens/connection_test_screen.dart'; // ← NUEVA

// 🔹 Tu ApiService
import 'api_service.dart';

Future<void> main() async {
  // Inicializa binding + Firebase
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'BebasNeue',
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange),
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const WelcomeScreen(),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/home': (context) => const HomeScreen(),
        '/connection-test': (context) => const ConnectionTestScreen(), // ← NUEVA
      },
    );
  }
}

// ✅ PANTALLA DE BIENVENIDA CON VERIFICACIÓN DE CONEXIÓN
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  String connectionStatus = 'Probando conexión...';
  bool isCheckingConnection = true;
  bool isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkApiConnection();
  }

  Future<void> _checkApiConnection() async {
    setState(() {
      isCheckingConnection = true;
      connectionStatus = 'Conectando con la API...';
    });

    final isConnected = await ApiService.checkConnection();

    setState(() {
      isCheckingConnection = false;
      this.isConnected = isConnected;
      connectionStatus = isConnected ? 'API Conectada ✅' : 'Error de API ❌';
    });

    // Si hay error, mostrar snackbar después de un delay
    if (!isConnected) {
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('No se pudo conectar con el servidor'),
              backgroundColor: Colors.red[400],
              duration: const Duration(seconds: 3),
            ),
          );
        }
      });
    }
  }

  void _navigateToHomeWithConnectionCheck() {
    if (isConnected) {
      Navigator.pushNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Verifica la conexión con el servidor primero'),
          backgroundColor: Colors.orange[400],
          action: SnackBarAction(
            label: 'Reintentar',
            textColor: Colors.white,
            onPressed: _checkApiConnection,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Image(
            image: AssetImage('assets/images/trafic.png'),
            fit: BoxFit.cover,
          ),

          // Botón de diagnóstico (esquina superior derecha)
          Positioned(
            top: 50,
            right: 20,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: IconButton(
                icon: const Icon(Icons.medical_services, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/connection-test'),
                tooltip: 'Diagnóstico de conexión',
              ),
            ),
          ),

          // Estado de conexión (esquina superior izquierda)
          Positioned(
            top: 50,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isConnected
                    ? Colors.green.withOpacity(0.8)
                    : isCheckingConnection
                    ? Colors.orange.withOpacity(0.8)
                    : Colors.red.withOpacity(0.8),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isCheckingConnection)
                    SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  else
                    Icon(
                      isConnected ? Icons.wifi : Icons.wifi_off,
                      size: 16,
                      color: Colors.white,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    connectionStatus,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (!isCheckingConnection)
                    IconButton(
                      icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
                      onPressed: _checkApiConnection,
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                ],
              ),
            ),
          ),

          // Título
          const Positioned(
            top: 400,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'welcome driver',
                style: TextStyle(
                  fontSize: 60,
                  color: Colors.black,
                  letterSpacing: 3,
                ),
              ),
            ),
          ),

          // Botones principales
          Positioned(
            bottom: 110,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: _navigateToHomeWithConnectionCheck,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(150, 50),
                backgroundColor: isConnected ? Colors.orange : Colors.grey,
                elevation: 6,
                shadowColor: isConnected ? Colors.orangeAccent : Colors.grey,
                foregroundColor: Colors.black,
              ),
              child: Text(
                isConnected ? 'Inicio de prueba' : 'Esperando conexión...',
                style: TextStyle(
                  color: isConnected ? Colors.black : Colors.black54,
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 40,
            left: 20,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/login'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(150, 50),
                backgroundColor: Colors.orange,
                elevation: 6,
                foregroundColor: Colors.black,
                shadowColor: Colors.orangeAccent,
              ),
              child: const Text('Iniciar Sesión'),
            ),
          ),

          Positioned(
            bottom: 40,
            right: 20,
            child: ElevatedButton(
              onPressed: () => Navigator.pushNamed(context, '/register'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(150, 50),
                backgroundColor: Colors.orange,
                elevation: 6,
                foregroundColor: Colors.black,
                shadowColor: Colors.orangeAccent,
              ),
              child: const Text('Register'),
            ),
          ),
        ],
      ),
    );
  }
}
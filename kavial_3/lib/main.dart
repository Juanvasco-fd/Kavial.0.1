// lib/main.dart
// VERSIÓN CORREGIDA Y FINAL

import 'package:flutter/material.dart';

// Se importan las pantallas necesarias para las rutas
import 'screens/welcome_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/test_api_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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

      // La ruta inicial es '/'
      initialRoute: '/',

      // ✅ MAPA DE RUTAS CORREGIDO Y VERIFICADO
      routes: {
        // La ruta '/' (la inicial) apunta a la pantalla de bienvenida.
        '/': (context) => const WelcomeScreen(),

        // Rutas secundarias que no necesitan datos iniciales
        '/login': (context) => const LoginScreen(),

        // ✅ CORREGIDO: Se quitó 'const' de las pantallas con estado (StatefulWidget)
        '/register': (context) => RegistrationScreen(),
        '/connection-test': (context) => TestApiScreen(),
      },
    );
  }
}

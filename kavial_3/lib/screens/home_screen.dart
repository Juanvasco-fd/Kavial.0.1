// lib/screens/home_screen.dart
// ✅ VERSIÓN CON IMÁGENES DE PUBLICIDAD REALES

import 'package:flutter/material.dart';
import 'package:kavial/screens/login_screen.dart';
import 'package:kavial/screens/settings_screen.dart';
import 'package:kavial/screens/soat_tecno.dart';
import 'package:kavial/screens/driver_home_screen.dart';
import 'package:kavial/screens/chat_screen.dart';
import 'package:kavial/screens/profile_screen.dart';

// Lista de imagenes publicitarias
final List<Map<String, String>> promotions = [
  {"image": "assets/images/publicidad.jpg", "title": "Promoción Especial", "subtitle": "Descuentos en productos seleccionados"},
  {"image": "assets/images/publicidad1.jpg", "title": "Nuevos Accesorios", "subtitle": "Equipa tu moto con lo último"},
  {"image": "assets/images/publicidad2.jpg", "title": "Mantenimiento al Día", "subtitle": "Agenda tu cita en nuestro taller"},
  {"image": "assets/images/publicidad3.jpg", "title": "Seguridad Primero", "subtitle": "Cascos y protecciones certificadas"},
];

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const HomeScreen({Key? key, required this.userData}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  void _pushTo(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void _logout() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()), (Route<dynamic> route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final String nombreUsuario = widget.userData['nombre'] ?? 'Usuario';

    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 30, 30, 30),
      appBar: AppBar(
        title: const Text('Kavial'),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),

      drawer: _buildLeftDrawer(nombreUsuario),
      endDrawer: _buildRightDrawer(nombreUsuario),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            child: Text('¡Bienvenido, $nombreUsuario!', style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 20),
            child: Text('Nuestras promociones para ti', style: TextStyle(color: Colors.orange, fontSize: 16, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: _buildPromotionsList(),
          ),
        ],
      ),
    );
  }

  // --- WIDGETS DE MENÚS (Extraídos para mayor claridad) ---
  Drawer _buildLeftDrawer(String nombreUsuario) {
    return Drawer(
      backgroundColor: const Color.fromARGB(255, 35, 35, 35),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Colors.orange),
            child: Center(child: Text('Menú Principal', style: TextStyle(color: Colors.black, fontSize: 24, fontWeight: FontWeight.bold))),
          ),
          ListTile(
            leading: const Icon(Icons.shield_outlined, color: Colors.white70),
            title: const Text('Verificar SOAT/Tecno', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _pushTo(context, SoatTecnoScreen(nombreUsuario: nombreUsuario));
            },
          ),
          ListTile(
            leading: const Icon(Icons.map, color: Colors.white70),
            title: const Text('Ir al Mapa (Conductor)', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _pushTo(context, DriverHomeScreen(userData: widget.userData));
            },
          ),
        ],
      ),
    );
  }

  Drawer _buildRightDrawer(String nombreUsuario) {
    return Drawer(
      backgroundColor: const Color.fromARGB(255, 35, 35, 35),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          InkWell(
            onTap: () {
              Navigator.pop(context);
              _pushTo(context, ProfileScreen(userData: widget.userData));
            },
            child: DrawerHeader(
              decoration: const BoxDecoration(color: Colors.orangeAccent),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_pin, color: Colors.black, size: 60),
                  const SizedBox(height: 10),
                  Text('¡Hola, $nombreUsuario!', style: const TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Toca aquí para ver tu perfil', style: TextStyle(color: Colors.black54, fontSize: 14)),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline, color: Colors.white70),
            title: const Text('Chat Global', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _pushTo(context, ChatScreen(userData: widget.userData));
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings, color: Colors.white70),
            title: const Text('Ajustes', style: TextStyle(color: Colors.white)),
            onTap: () {
              Navigator.pop(context);
              _pushTo(context, const SettingsScreen());
            },
          ),
          const Divider(color: Colors.white24, indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.white70),
            title: const Text('Cerrar Sesión', style: TextStyle(color: Colors.white)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  // --- WIDGET PARA LA LISTA DE PUBLICIDAD ---
  Widget _buildPromotionsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: promotions.length,
      itemBuilder: (context, index) {
        final promo = promotions[index];
        return Card(
          color: const Color.fromARGB(255, 50, 50, 50), // Color de la tarjeta
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          clipBehavior: Clip.antiAlias,
          elevation: 4,
          child: Column(
            children: [
              Image.asset(
                promo['image']!,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  height: 160,
                  color: Colors.grey[800],
                  child: const Center(child: Icon(Icons.hide_image_outlined, color: Colors.white70, size: 50)),
                ),
              ),
              ListTile(
                title: Text(promo['title']!, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                subtitle: Text(promo['subtitle']!, style: TextStyle(color: Colors.orange[200], fontSize: 14)),
                dense: true,
              ),
            ],
          ),
        );
      },
    );
  }
}

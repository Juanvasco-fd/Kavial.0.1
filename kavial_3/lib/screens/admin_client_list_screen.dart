// lib/screens/admin_client_list_screen.dart
// ✅ PANTALLA TRANSFORMADA EN DASHBOARD DE ACTIVIDAD DE USUARIOS

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // Necesario para formatear fechas

// Modelo para representar los datos de actividad de un usuario
class UserActivity {
  final int id;
  final String nombre;
  final String email;
  final int totalMensajes;
  final DateTime? ultimaActividad;

  UserActivity({
    required this.id,
    required this.nombre,
    required this.email,
    required this.totalMensajes,
    this.ultimaActividad,
  });

  factory UserActivity.fromJson(Map<String, dynamic> json) {
    return UserActivity(
      id: json['id'] ?? 0,
      nombre: json['nombre'] ?? 'N/A',
      email: json['email'] ?? 'N/A',
      totalMensajes: json['total_mensajes'] ?? 0,
      ultimaActividad: json['ultima_actividad'] != null
          ? DateTime.tryParse(json['ultima_actividad'])
          : null,
    );
  }
}

// Modelo para los datos generales del dashboard
class DashboardData {
  final int totalUsuarios;
  final int usuariosActivosHoy;
  final List<UserActivity> usuarios;

  DashboardData({
    required this.totalUsuarios,
    required this.usuariosActivosHoy,
    required this.usuarios,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    var userList = json['usuarios'] as List? ?? [];
    List<UserActivity> users = userList.map((i) => UserActivity.fromJson(i)).toList();

    return DashboardData(
      totalUsuarios: json['total_usuarios'] ?? 0,
      usuariosActivosHoy: json['usuarios_activos_hoy'] ?? 0,
      usuarios: users,
    );
  }
}


class AdminClientListScreen extends StatefulWidget {
  const AdminClientListScreen({Key? key}) : super(key: key);

  @override
  _AdminClientListScreenState createState() => _AdminClientListScreenState();
}

class _AdminClientListScreenState extends State<AdminClientListScreen> {
  bool _isLoading = true;
  DashboardData? _dashboardData;
  String? _error;
  // ✅ Apuntamos al nuevo endpoint del backend que nos da los datos del dashboard
  static const String _apiBaseUrl = "https://parachutic-kolton-evangelistic.ngrok-free.dev";
  static const String _dashboardEndpoint = "/api/admin/dashboard";

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      // ✅ Realiza la llamada al nuevo endpoint del dashboard
      final response = await http.get(
        Uri.parse('$_apiBaseUrl$_dashboardEndpoint'),
        headers: {'ngrok-skip-browser-warning': 'true'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        if (mounted) {
          setState(() {
            _dashboardData = DashboardData.fromJson(data);
          });
        }
      } else {
        if (mounted) setState(() => _error = "Error al cargar el dashboard: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) setState(() => _error = "Error de red: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 30, 30, 30),
      appBar: AppBar(
        title: const Text('Dashboard de Actividad'), // ✅ Título actualizado
        backgroundColor: Colors.orange[800],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchDashboardData, // ✅ Llama a la función de refresco
            tooltip: 'Actualizar',
          )
        ],
      ),
      body: _buildBody(),
    );
  }

  // ✅ El cuerpo ahora es un RefreshIndicator que muestra el dashboard completo
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.orange));
    }
    if (_error != null) {
      return Center(child: Text(_error!, style: const TextStyle(color: Colors.white70)));
    }
    if (_dashboardData == null) {
      return const Center(child: Text('No se pudieron cargar los datos.', style: TextStyle(color: Colors.white70)));
    }

    return RefreshIndicator(
      onRefresh: _fetchDashboardData,
      color: Colors.orange,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildSummaryCards(),
          const SizedBox(height: 24),
          const Text('Actividad de Usuarios', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          _buildUserActivityList(),
        ],
      ),
    );
  }

  // ✅ Nuevo Widget para las tarjetas de resumen
  Widget _buildSummaryCards() {
    int totalUsuarios = _dashboardData?.totalUsuarios ?? 0;
    int activosHoy = _dashboardData?.usuariosActivosHoy ?? 0;

    return Row(
      children: [
        Expanded(
          child: Card(
            color: const Color.fromARGB(255, 50, 50, 50),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('$totalUsuarios', style: const TextStyle(color: Colors.orange, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Usuarios Totales', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card(
            color: const Color.fromARGB(255, 50, 50, 50),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text('$activosHoy', style: const TextStyle(color: Colors.orange, fontSize: 32, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Activos Hoy', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ✅ Nuevo Widget para la lista de actividad
  Widget _buildUserActivityList() {
    List<UserActivity> usuarios = _dashboardData?.usuarios ?? [];

    if (usuarios.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 20.0),
        child: Center(child: Text('No hay actividad de usuarios registrada.', style: TextStyle(color: Colors.white70))),
      );
    }

    return Column(
      children: usuarios.map((user) {
        String ultimaActividadStr = user.ultimaActividad != null
            ? 'Activo: ${DateFormat('dd/MM/yy hh:mm a').format(user.ultimaActividad!)}'
            : 'Sin actividad registrada';

        return Card(
          color: const Color.fromARGB(255, 50, 50, 50),
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orangeAccent,
              child: Text(user.nombre.isNotEmpty ? user.nombre[0].toUpperCase() : '?', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
            title: Text(user.nombre, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            subtitle: Text(ultimaActividadStr, style: const TextStyle(color: Colors.white70)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${user.totalMensajes}', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const Text('Msjs', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// lib/api_service.dart
// ✅ VERSIÓN CORREGIDA PARA NGROK Y VERIFICACIÓN DE PLACA

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String _baseUrl = 'https://parachutic-kolton-evangelistic.ngrok-free.dev';

  // ✅ CABECERAS PARA EVITAR LA PÁGINA DE ADVERTENCIA DE NGROK
  static const Map<String, String> _jsonHeaders = {
    'Content-Type': 'application/json',
    'ngrok-skip-browser-warning': 'true',
  };

  static const Map<String, String> _getHeaders = {
    'ngrok-skip-browser-warning': 'true',
  };

  // --- LOGIN ---
  static Future<Map<String, dynamic>> login(String correo, String password) async {
    final url = Uri.parse('$_baseUrl/api/login');
    try {
      print('📡 POST $url');

      final response = await http.post(
        url,
        headers: _jsonHeaders,
        body: json.encode({'correo': correo, 'contrasena': password}),
      ).timeout(const Duration(seconds: 20));

      print('✅ Response Status: ${response.statusCode}');
      print('✅ Response Body: ${response.body}');

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success' && data['data'] != null) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Respuesta inesperada del servidor');
      }
    } on http.ClientException catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Timeout: El servidor tardó demasiado en responder');
      }
      throw Exception('Error al conectar con el servidor: ${e.toString()}');
    }
  }

  // --- REGISTRO ---
  static Future<void> registerUser(Map<String, dynamic> userData) async {
    final url = Uri.parse('$_baseUrl/api/crear_usuario');
    try {
      print('📡 POST $url');
      print('📤 Body: ${json.encode(userData)}');

      final response = await http.post(
        url,
        headers: _jsonHeaders,
        body: json.encode(userData),
      ).timeout(const Duration(seconds: 20));

      print('✅ Response Status: ${response.statusCode}');
      print('✅ Response Body: ${response.body}');

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return;
      } else {
        throw Exception(data['error'] ?? 'El servidor indicó un fallo en el registro.');
      }
    } on http.ClientException catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Timeout: El servidor tardó demasiado en responder');
      }
      throw Exception('Fallo al registrar usuario: ${e.toString()}');
    }
  }

  // --- VERIFICAR PLACA (ARREGLADO Y MEJORADO) ---
  static Future<Map<String, dynamic>> verificarPlaca(String placa) async {
    // 🔧 CORRECCIONES PRINCIPALES:
    // 1. Validar que la placa no esté vacía
    // 2. Convertir a mayúsculas correctamente
    // 3. Manejar diferentes formatos de respuesta

    if (placa.isEmpty) {
      throw Exception('La placa no puede estar vacía');
    }

    final placaLimpia = placa.trim().toUpperCase();
    final url = Uri.parse('$_baseUrl/api/vehicle/$placaLimpia');

    try {
      print('📡 GET $url');

      final response = await http.get(
        url,
        headers: _getHeaders,
      ).timeout(const Duration(seconds: 15));

      print('✅ Response Status: ${response.statusCode}');
      print('✅ Response Body: ${response.body}');

      // 🔧 Manejo robusto de errores
      if (response.statusCode == 404) {
        throw Exception('Vehículo no encontrado con placa: $placaLimpia');
      }

      if (response.statusCode != 200) {
        throw Exception('Error del servidor: ${response.statusCode}');
      }

      final data = json.decode(response.body);

      // 🔧 Validar que la respuesta tenga los datos necesarios
      if (data == null) {
        throw Exception('Respuesta vacía del servidor');
      }

      // Aceptar diferentes formatos de respuesta
      if (data is Map && data.containsKey('placa')) {
        return Map<String, dynamic>.from(data);
      } else if (data is Map && data.containsKey('data')) {
        // Si está envuelto en 'data'
        return Map<String, dynamic>.from(data['data'] ?? data);
      } else if (data is Map && data.containsKey('error')) {
        throw Exception(data['error']);
      } else {
        // Si la respuesta es directa
        return Map<String, dynamic>.from(data);
      }

    } on http.ClientException catch (e) {
      throw Exception('Error de conexión: ${e.toString()}');
    } catch (e) {
      if (e.toString().contains('TimeoutException')) {
        throw Exception('Timeout: El servidor tardó demasiado en responder');
      }
      throw Exception(e.toString().replaceAll("Exception: ", ""));
    }
  }

  // --- OBTENER DATOS DEL SOAT ---
  static Future<Map<String, dynamic>> obtenerSoat(String placa) async {
    final placaLimpia = placa.trim().toUpperCase();
    final url = Uri.parse('$_baseUrl/api/soat/$placaLimpia');

    try {
      print('📡 GET $url (SOAT)');

      final response = await http.get(
        url,
        headers: _getHeaders,
      ).timeout(const Duration(seconds: 15));

      print('✅ Response Status: ${response.statusCode}');
      print('✅ Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Map<String, dynamic>.from(data);
      } else {
        throw Exception('No se pudo obtener información del SOAT');
      }
    } catch (e) {
      throw Exception('Error al obtener SOAT: ${e.toString()}');
    }
  }

  // --- OBTENER DATOS DE TECNIMOTOS ---
  static Future<Map<String, dynamic>> obtenerTecnico(String placa) async {
    final placaLimpia = placa.trim().toUpperCase();
    final url = Uri.parse('$_baseUrl/api/tecnico/$placaLimpia');

    try {
      print('📡 GET $url (TÉCNICO)');

      final response = await http.get(
        url,
        headers: _getHeaders,
      ).timeout(const Duration(seconds: 15));

      print('✅ Response Status: ${response.statusCode}');
      print('✅ Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Map<String, dynamic>.from(data);
      } else {
        throw Exception('No se pudo obtener información técnica del vehículo');
      }
    } catch (e) {
      throw Exception('Error al obtener información técnica: ${e.toString()}');
    }
  }
}
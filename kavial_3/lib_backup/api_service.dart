// lib/api_service.dart
// ✅ VERSIÓN FINAL CORREGIDA: Se relaja la validación de la respuesta de registro.

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  // La URL base de ngrok está bien, no se toca.
  static const String _baseUrl = 'https://parachutic-kolton-evangelistic.ngrok-free.dev';

  // --- REGISTRO ---
  static Future<void> registerUser(Map<String, dynamic> userData) async {
    final url = Uri.parse('$_baseUrl/api/crear_usuario.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(userData),
      ).timeout(const Duration(seconds: 20));

      // ✅ CORRECCIÓN PRINCIPAL:
      // Si el código de estado NO es 200, entonces sí es un error.
      // Si es 200, asumimos que el registro fue exitoso y no analizamos más.
      if (response.statusCode != 200) {
        // Intentamos decodificar el error si es posible, si no, mostramos el código de estado.
        try {
          final data = json.decode(response.body);
          throw Exception(data['error'] ?? 'Error del servidor (${response.statusCode})');
        } catch (_) {
          throw Exception('Error del servidor (${response.statusCode})');
        }
      }
      // Si llegamos aquí, significa que el statusCode fue 200, por lo tanto, el registro fue exitoso.
      // La validación estricta de "success: true" ha sido removida.

    } catch (e) {
      // Este throw captura cualquier excepción anterior (timeout, error de red, etc.)
      throw Exception('Fallo al registrar usuario: $e');
    }
  }

  // --- LOGIN (Sin cambios, ya funcionaba) ---
  static Future<Map<String, dynamic>> login(String correo, String password) async {
    final url = Uri.parse('$_baseUrl/api/login.php');
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'correo': correo, 'contrasena': password}),
      ).timeout(const Duration(seconds: 15));

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == 'success' && data['data'] != null) {
        return data['data'];
      } else {
        throw Exception(data['message'] ?? 'Respuesta inesperada del servidor');
      }
    } catch (e) {
      throw Exception('Error al conectar con el servidor: ${e.toString()}');
    }
  }

  // --- VERIFICAR PLACA (Sin cambios por ahora) ---
  static Future<Map<String, dynamic>> verificarPlaca(String placa) async {
    final url = Uri.parse("$_baseUrl/api/vehicle.php?placa=$placa");
    try {
      final response = await http.get(url).timeout(const Duration(seconds: 15));
      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['placa'] != null) {
        return data;
      } else {
        throw Exception(data['error'] ?? 'Vehículo no encontrado');
      }
    } catch (e) {
      throw Exception('Error de red al verificar la placa: $e');
    }
  }
}

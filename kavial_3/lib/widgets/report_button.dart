import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ReportButton extends StatefulWidget {
  const ReportButton({super.key});

  @override
  State<ReportButton> createState() => _ReportButtonState();
}

class _ReportButtonState extends State<ReportButton> {
  bool _sending = false;

  Future<void> _sendReport(String type) async {
    setState(() => _sending = true);

    try {
      // Obtener ubicación con Geolocator
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Aquí puedes enviar el reporte a tu backend
      // Por ahora solo lo mostramos en consola
      final reportData = {
        'type': type,
        'lat': position.latitude,
        'lon': position.longitude,
        'timestamp': DateTime.now().toIso8601String(),
      };

      print('Reporte enviado: $reportData');

      // Si tienes un backend, descomenta esto:
      /*
      final response = await http.post(
        Uri.parse('https://tu-backend.com/api/reports'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(reportData),
      );

      if (response.statusCode != 200) {
        throw Exception('Error al enviar reporte');
      }
      */

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reporte enviado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al enviar reporte: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed: _sending
          ? null
          : () async {
        final res = await showModalBottomSheet<String>(
          context: context,
          builder: (context) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    '¿Qué deseas reportar?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.car_crash, color: Colors.red),
                  title: const Text('Accidente'),
                  onTap: () => Navigator.pop(context, 'accidente'),
                ),
                ListTile(
                  leading: const Icon(Icons.traffic, color: Colors.orange),
                  title: const Text('Tráfico'),
                  onTap: () => Navigator.pop(context, 'trafico'),
                ),
                ListTile(
                  leading: const Icon(Icons.local_police, color: Colors.blue),
                  title: const Text('Policía'),
                  onTap: () => Navigator.pop(context, 'policia'),
                ),
                ListTile(
                  leading: const Icon(Icons.warning, color: Colors.amber),
                  title: const Text('Otro'),
                  onTap: () => Navigator.pop(context, 'otro'),
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
        if (res != null) {
          await _sendReport(res);
        }
      },
      label: _sending ? const Text('Enviando...') : const Text('Reportar'),
      icon: _sending
          ? const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      )
          : const Icon(Icons.report),
      backgroundColor: _sending ? Colors.grey : Colors.orange,
    );
  }
}
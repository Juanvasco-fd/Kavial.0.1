import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:location/location.dart';

class ReportButton extends StatefulWidget {
  const ReportButton({super.key});

  @override
  State<ReportButton> createState() => _ReportButtonState();
}

class _ReportButtonState extends State<ReportButton> {
  final FirebaseFirestore _fire = FirebaseFirestore.instance;
  bool _sending = false;

  Future<void> _sendReport(String type) async {
    setState(() => _sending = true);

    try {
      final loc = await Location().getLocation();
      await _fire.collection('reports').add({
        'type': type,
        'lat': loc.latitude,
        'lon': loc.longitude,
        'timestamp': FieldValue.serverTimestamp(),
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Reporte enviado')));
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton.extended(
      onPressed:
          _sending
              ? null
              : () async {
                final res = await showModalBottomSheet<String>(
                  context: context,
                  builder:
                      (_) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ListTile(
                              title: const Text('Accidente'),
                              onTap: () => Navigator.pop(context, 'accidente'),
                            ),
                            ListTile(
                              title: const Text('Tráfico'),
                              onTap: () => Navigator.pop(context, 'trafico'),
                            ),
                            ListTile(
                              title: const Text('Policía'),
                              onTap: () => Navigator.pop(context, 'policia'),
                            ),
                            ListTile(
                              title: const Text('Otro'),
                              onTap: () => Navigator.pop(context, 'otro'),
                            ),
                          ],
                        ),
                      ),
                );
                if (res != null) _sendReport(res);
              },
      label: _sending ? const Text('Enviando...') : const Text('Reportar'),
      icon: const Icon(Icons.report),
    );
  }
}

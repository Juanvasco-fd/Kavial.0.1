import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // IMPORTANTE para usar DateFormat

void main() {
  runApp(const MaterialApp(home: SoatTecnomecanicaPage()));
}

class SoatTecnomecanicaPage extends StatefulWidget {
  const SoatTecnomecanicaPage({super.key});

  @override
  State<SoatTecnomecanicaPage> createState() => _SoatTecnomecanicaPageState();
}

class _SoatTecnomecanicaPageState extends State<SoatTecnomecanicaPage> {
  final _tipoController = TextEditingController(); // "carro" o "moto"
  final _soatController = TextEditingController();
  final _tecnoController = TextEditingController();

  String resultado = '';

  void verificarDocumentos() {
    final tipo = _tipoController.text.trim().toLowerCase();
    final soatTexto = _soatController.text.trim();
    final tecnoTexto = _tecnoController.text.trim();

    if (tipo != 'carro' && tipo != 'moto') {
      setState(() {
        resultado = '❌ Tipo de vehículo no válido. Usa "carro" o "moto".';
      });
      return;
    }

    if (soatTexto.isEmpty || tecnoTexto.isEmpty) {
      setState(() {
        resultado = '❌ Todos los campos son obligatorios.';
      });
      return;
    }

    try {
      final fechaSoat = DateFormat('yyyy-MM-dd').parse(soatTexto);
      final fechaTecno = DateFormat('yyyy-MM-dd').parse(tecnoTexto);
      final ahora = DateTime.now();

      final multaSoat = fechaSoat.isBefore(ahora);
      final multaTecno = fechaTecno.isBefore(ahora);

      setState(() {
        resultado =
            '''
Tipo de vehículo: $tipo

SOAT:
  Fecha de vencimiento: ${DateFormat('yyyy-MM-dd').format(fechaSoat)}
  ${multaSoat ? '🟥 Multa por vencimiento' : '✅ En regla'}

Tecnomecánica:
  Fecha de vencimiento: ${DateFormat('yyyy-MM-dd').format(fechaTecno)}
  ${multaTecno ? '🟥 Multa por vencimiento' : '✅ En regla'}
''';
      });
    } catch (e) {
      setState(() {
        resultado = '❌ Error en el formato de fecha. Usa YYYY-MM-DD.';
      });
    }
  }

  @override
  void dispose() {
    _tipoController.dispose();
    _soatController.dispose();
    _tecnoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('SOAT y Tecnomecánica')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _tipoController,
              decoration: const InputDecoration(
                labelText: 'Tipo de vehículo (carro o moto)',
              ),
            ),
            TextField(
              controller: _soatController,
              decoration: const InputDecoration(
                labelText: 'Fecha de vencimiento del SOAT (YYYY-MM-DD)',
              ),
            ),
            TextField(
              controller: _tecnoController,
              decoration: const InputDecoration(
                labelText:
                    'Fecha de vencimiento de la Tecnomecánica (YYYY-MM-DD)',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: verificarDocumentos,
              child: const Text('Verificar'),
            ),
            const SizedBox(height: 20),
            Text(resultado, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

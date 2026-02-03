import 'package:flutter/material.dart';
import '../api_service.dart';

class ConnectionTestScreen extends StatefulWidget {
  const ConnectionTestScreen({super.key});

  @override
  State<ConnectionTestScreen> createState() => _ConnectionTestScreenState();
}

class _ConnectionTestScreenState extends State<ConnectionTestScreen> {
  Map<String, dynamic> connectionStatus = {};
  bool isLoading = false;
  List<Map<String, dynamic>> testHistory = []; // CORREGIDO: List<Map<String, dynamic>>

  Future<void> testConnection() async {
    setState(() {
      isLoading = true;
      connectionStatus = {'message': 'Probando conexión...'};
    });

    final result = await ApiService.checkConnectionDetailed();

    setState(() {
      isLoading = false;
      connectionStatus = result;
      testHistory.insert(0, {
        ...result,
        'time': DateTime.now().toString().substring(11, 19)
      });

      // Mantener solo los últimos 5 tests
      if (testHistory.length > 5) {
        testHistory.removeLast();
      }
    });
  }

  Future<void> testAllMethods() async {
    setState(() => isLoading = true);

    final results = <String, dynamic>{};

    // Test 1: Conexión básica
    results['basicConnection'] = await ApiService.checkConnection();

    // Test 2: Obtener items
    try {
      final items = await ApiService.getItems();
      results['getItems'] = {'success': true, 'count': items.length};
    } catch (e) {
      results['getItems'] = {'success': false, 'error': e.toString()};
    }

    // Test 3: Crear item
    try {
      await ApiService.createItem(
          'Test ${DateTime.now().second}',
          'Item de prueba'
      );
      results['createItem'] = {'success': true};
    } catch (e) {
      results['createItem'] = {'success': false, 'error': e.toString()};
    }

    setState(() {
      isLoading = false;
      connectionStatus = {
        'success': results['basicConnection'] == true,
        'message': 'Pruebas completadas',
        'details': results
      };
    });
  }

  @override
  void initState() {
    super.initState();
    testConnection();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnóstico de Conexión'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: testConnection,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Tarjeta de estado actual
            Card(
              color: connectionStatus['success'] == true
                  ? Colors.green[50]
                  : Colors.red[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          connectionStatus['success'] == true
                              ? Icons.wifi
                              : Icons.wifi_off,
                          color: connectionStatus['success'] == true
                              ? Colors.green
                              : Colors.red,
                          size: 40,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                connectionStatus['success'] == true
                                    ? 'CONECTADO'
                                    : 'SIN CONEXIÓN',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: connectionStatus['success'] == true
                                      ? Colors.green
                                      : Colors.red,
                                ),
                              ),
                              Text(
                                connectionStatus['message'] ?? 'Probando...',
                                style: const TextStyle(fontSize: 14),
                              ),
                              if (connectionStatus['serverUrl'] != null)
                                Text(
                                  'Servidor: ${connectionStatus['serverUrl']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (isLoading)
                      const LinearProgressIndicator()
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Botones de acción
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : testConnection,
                    icon: const Icon(Icons.wifi),
                    label: const Text('Probar Conexión'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : testAllMethods,
                    icon: const Icon(Icons.architecture),
                    label: const Text('Test Completo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Historial de tests
            const Text(
              'Historial de Pruebas:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            Expanded(
              child: ListView.builder(
                itemCount: testHistory.length,
                itemBuilder: (context, index) {
                  final test = testHistory[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: test['success'] == true
                        ? Colors.green[50]
                        : Colors.red[50],
                    child: ListTile(
                      leading: Icon(
                        test['success'] == true ? Icons.check : Icons.error,
                        color: test['success'] == true
                            ? Colors.green
                            : Colors.red,
                      ),
                      title: Text(test['message'] ?? 'Test'),
                      subtitle: Text('Hora: ${test['time']}'),
                      trailing: Text(
                        test['success'] == true ? '✅' : '❌',
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Información para el usuario
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '📱 Para probar en otros celulares:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('1. Instala la app en el celular'),
                  Text('2. Conéctate a internet (WiFi o datos)'),
                  Text('3. Presiona "Probar Conexión"'),
                  Text('4. Debe mostrar "CONECTADO" en verde'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
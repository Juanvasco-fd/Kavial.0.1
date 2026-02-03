import 'package:flutter/material.dart';
import '../api_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<dynamic> items = [];
  bool isLoading = false;
  String connectionStatus = '';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => isLoading = true);
    try {
      final itemsData = await ApiService.getItems();
      setState(() => items = itemsData);
    } catch (e) {
      print('Error loading items: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  Future<void> _addSampleItem() async {
    try {
      await ApiService.createItem('Item desde Flutter', 'Creado desde la app móvil');
      await _loadItems(); // Recargar la lista
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item agregado correctamente')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al agregar: $e')),
      );
    }
  }

  Future<void> _testConnection() async {
    final result = await ApiService.checkConnectionDetailed();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(result['success'] == true ? 'Conexión Exitosa' : 'Error de Conexión'),
        content: Text(result['success'] == true
            ? 'API conectada correctamente'
            : 'Error: ${result['error']}'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Screen'),
        backgroundColor: Colors.orange,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadItems,
          ),
          IconButton(
            icon: const Icon(Icons.wifi),
            onPressed: _testConnection,
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Header info
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Items: ${items.length}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  onPressed: _addSampleItem,
                  child: const Text('Agregar Item'),
                ),
              ],
            ),
          ),

          // Lista de items
          Expanded(
            child: items.isEmpty
                ? const Center(
              child: Text(
                'No hay items\nUsa el botón "Agregar Item"',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
                : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    title: Text(item['name']?.toString() ?? 'Sin nombre'),
                    subtitle: Text(item['description']?.toString() ?? 'Sin descripción'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () async {
                        final id = item['id'];
                        if (id != null) {
                          await ApiService.deleteItem(id);
                          await _loadItems();
                        }
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
// lib/screens/admin_chat_screen.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class ChatMessage {
  final int id;
  final String nombreUsuario;
  final String? mensaje; // Puede ser nulo si es una imagen
  final String timestamp;
  final String tipo; // 'text' o 'media'
  final String? urlMedia; // URL si es una imagen

  ChatMessage({
    required this.id, 
    required this.nombreUsuario, 
    this.mensaje, 
    required this.timestamp,
    required this.tipo,
    this.urlMedia,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] ?? 0,
      nombreUsuario: json['nombre_usuario'] ?? 'N/A',
      mensaje: json['mensaje'],
      timestamp: json['timestamp'] ?? '',
      tipo: json['tipo'] ?? 'text',
      urlMedia: json['url_media'],
    );
  }
}

class AdminChatScreen extends StatefulWidget {
  const AdminChatScreen({Key? key}) : super(key: key);

  @override
  _AdminChatScreenState createState() => _AdminChatScreenState();
}

class _AdminChatScreenState extends State<AdminChatScreen> {
  bool _isLoading = true;
  List<ChatMessage> _messages = [];
  String? _error;
  static const String _apiBaseUrl = "https://parachutic-kolton-evangelistic.ngrok-free.dev";

  @override
  void initState() {
    super.initState();
    _fetchMessages();
  }

  Future<void> _fetchMessages() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    try {
      final response = await http.get(Uri.parse('$_apiBaseUrl/api/admin/all_messages'), headers: {'ngrok-skip-browser-warning': 'true'});
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        if (mounted) setState(() => _messages = data.map((json) => ChatMessage.fromJson(json)).toList());
      } else {
        if (mounted) setState(() => _error = "Error: ${response.statusCode}");
      }
    } catch (e) {
      if (mounted) setState(() => _error = "Error de red: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteMessage(ChatMessage message) async {
    final url = Uri.parse('$_apiBaseUrl/api/admin/messages/${message.id}');
    try {
      final response = await http.delete(url, headers: {'ngrok-skip-browser-warning': 'true'});
      final responseData = json.decode(response.body);
      if (response.statusCode == 200 && responseData['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Mensaje eliminado'), backgroundColor: Colors.green));
        setState(() => _messages.removeWhere((m) => m.id == message.id));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${responseData['error'] ?? 'No se pudo eliminar'}'), backgroundColor: Colors.red));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error de red: ${e.toString()}'), backgroundColor: Colors.red));
    }
  }

  void _showDeleteConfirmationDialog(ChatMessage message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[850],
        title: const Text('Confirmar Eliminación', style: TextStyle(color: Colors.white)),
        content: Text('¿Estás seguro de que quieres eliminar este mensaje de ${message.nombreUsuario}?', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar', style: TextStyle(color: Colors.white70))),
          ElevatedButton(
            onPressed: () {
              _deleteMessage(message);
              Navigator.pop(context);
            },
            child: const Text('ELIMINAR'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[700]),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Moderar Chat Global'), backgroundColor: Colors.orange[500], actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchMessages, tooltip: 'Actualizar')]),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator(color: Colors.orange));
    if (_error != null) return Center(child: Text(_error!, style: const TextStyle(color: Colors.white70)));
    if (_messages.isEmpty) return const Center(child: Text('No hay mensajes en el chat.', style: TextStyle(color: Colors.white70)));

    return ListView.builder(
      reverse: true,
      padding: const EdgeInsets.all(8.0),
      itemCount: _messages.length,
      itemBuilder: (context, index) {
        final message = _messages[index];
        final time = message.timestamp.length > 16 ? message.timestamp.substring(11, 16) : 'N/A';
        
        Widget title;
        if (message.tipo == 'media') {
          title = Row(children: [
            Icon(Icons.image, color: Colors.orange[200], size: 16),
            const SizedBox(width: 8),
            Text("[Imagen]", style: TextStyle(color: Colors.orange[200], fontStyle: FontStyle.italic)),
          ]);
        } else {
          title = Text(message.mensaje ?? '[Mensaje vacío]', style: const TextStyle(color: Colors.white));
        }

        return Card(
          color: Colors.grey[900],
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
          child: ListTile(
            title: title,
            subtitle: Text('De: ${message.nombreUsuario}  -  $time', style: const TextStyle(color: Colors.white60)),
            trailing: IconButton(
              icon: Icon(Icons.delete_outline, color: Colors.orange[400]),
              onPressed: () => _showDeleteConfirmationDialog(message),
              tooltip: 'Eliminar mensaje',
            ),
          ),
        );
      },
    );
  }
}

// lib/screens/chat_screen.dart

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:image_picker/image_picker.dart';

class ChatMessage {
  final int id, usuarioId;
  final String nombreUsuario, tipo, timestamp;
  final String? mensaje, urlMedia;

  ChatMessage({
    required this.id, required this.usuarioId, required this.nombreUsuario, 
    this.mensaje, required this.tipo, this.urlMedia, required this.timestamp
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
        id: json['id'] ?? 0,
        usuarioId: json['usuario_id'] ?? 0,
        nombreUsuario: json['nombre_usuario'] ?? 'Usuario Desconocido',
        mensaje: json['mensaje'],
        tipo: json['tipo'] ?? 'text',
        urlMedia: json['url_media'],
        timestamp: json['timestamp'] ?? ''
    );
  }
}

class ChatScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const ChatScreen({Key? key, required this.userData}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  WebSocketChannel? _channel;
  List<ChatMessage> _messages = [];
  bool _isLoading = true;
  String? _error;

  static const String _apiBaseUrl = "https://parachutic-kolton-evangelistic.ngrok-free.dev";
  static const String _wsUrl = "wss://parachutic-kolton-evangelistic.ngrok-free.dev/ws/chat";

  @override
  void initState() {
    super.initState();
    _fetchMessages();
    _connectWebSocket();
  }

  @override
  void dispose() {
    _channel?.sink.close();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _connectWebSocket() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      _channel!.stream.listen(
            (message) {
          try {
            final newMessage = ChatMessage.fromJson(jsonDecode(message));
            if (mounted) {
              setState(() => _messages.add(newMessage));
              WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
            }
          } catch (e) {
            debugPrint('Error al procesar mensaje WS: $e');
          }
        },
        onError: (error) {
          if (mounted) setState(() => _error = "Error de WebSocket: $error");
        },
        cancelOnError: true,
      );
    } catch (e) {
      if (mounted) setState(() => _error = "Error al conectar WebSocket: $e");
    }
  }

  Future<void> _fetchMessages() async {
    try {
      final response = await http.get(Uri.parse('$_apiBaseUrl/api/mensajes'), headers: {'ngrok-skip-browser-warning': 'true'});
      if (mounted) {
        if (response.statusCode == 200) {
          List<dynamic> messagesJson = json.decode(response.body);
          setState(() {
            _messages = messagesJson.map((json) => ChatMessage.fromJson(json)).toList();
          });
          WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
        } else {
          setState(() => _error = "Error al cargar mensajes: ${response.statusCode}");
        }
      }
    } catch (e) {
      if (mounted) setState(() => _error = "Error de red: $e");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _sendMessage() {
    if (_controller.text.trim().isNotEmpty) {
      final user = widget.userData;
      final message = {
        'usuario_id': user['id'],
        'nombre_usuario': user['nombre'],
        'mensaje': _controller.text.trim(),
      };

      http.post(Uri.parse('$_apiBaseUrl/api/mensajes'), body: json.encode(message), headers: {'Content-Type': 'application/json', 'ngrok-skip-browser-warning': 'true'})
          .catchError((e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error al enviar: $e")));
      });
      _controller.clear();
    }
  }

  Future<void> _sendImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source, imageQuality: 50);

    if (image != null) {
      final user = widget.userData;
      var request = http.MultipartRequest('POST', Uri.parse('$_apiBaseUrl/api/mensajes_media'));
      request.headers['ngrok-skip-browser-warning'] = 'true';
      request.fields['usuario_id'] = user['id'].toString();
      request.fields['nombre_usuario'] = user['nombre'];
      request.files.add(await http.MultipartFile.fromPath('file', image.path));

      try {
        await request.send();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error de red al enviar imagen: $e")));
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(context: context, builder: (BuildContext context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            ListTile(leading: const Icon(Icons.photo_library), title: const Text('Galería'), onTap: () { Navigator.pop(context); _sendImage(ImageSource.gallery); }),
            ListTile(leading: const Icon(Icons.photo_camera), title: const Text('Cámara'), onTap: () { Navigator.pop(context); _sendImage(ImageSource.camera); }),
          ],
        ),
      ),    );
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(_scrollController.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    }
  }

  void _showFullImage(String imageUrl) {
    showDialog(context: context, builder: (context) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.black,
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Stack(children: [
            Center(child: InteractiveViewer(panEnabled: true, boundaryMargin: const EdgeInsets.all(20.0), minScale: 0.5, maxScale: 4.0, child: Image.network(imageUrl, headers: const {'ngrok-skip-browser-warning': 'true'}, fit: BoxFit.contain, loadingBuilder: (context, child, progress) => progress == null ? child : const Center(child: CircularProgressIndicator(color: Colors.white)), errorBuilder: (context, error, stackTrace) => const Center(child: Text('Error al cargar la imagen.', style: TextStyle(color: Colors.red))),),),),
            Positioned(top: 10, right: 10, child: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context))),
          ]),
        ),
      ),    );
  }

  @override
  Widget build(BuildContext context) {
    final userId = widget.userData['id'] ?? 0;
    return Scaffold(
      appBar: AppBar(title: const Text('Chat Global'), backgroundColor: Colors.orange, centerTitle: true),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage("assets/images/chat.jpg"),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            children: [
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.orange)))
                    : _error != null ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                    : ListView.builder(
                  controller: _scrollController,
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    final bool isMe = message.usuarioId == userId;
                    return _buildMessageBubble(message, isMe);
                  },
                ),
              ),
              _buildMessageInput(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message, bool isMe) {
    final fullMediaUrl = message.urlMedia != null ? '$_apiBaseUrl${message.urlMedia}' : null;
    Widget content;

    if (message.tipo == 'media' && fullMediaUrl != null) {
      content = GestureDetector(
        onTap: () => _showFullImage(fullMediaUrl),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(fullMediaUrl, headers: const {'ngrok-skip-browser-warning': 'true'}, width: 200, errorBuilder: (context, error, stackTrace) => Container(padding: const EdgeInsets.all(8), color: Colors.red.withOpacity(0.8), child: const Text('Error al cargar imagen', style: TextStyle(color: Colors.white))), loadingBuilder: (context, child, progress) => progress == null ? child : const SizedBox(width: 100, height: 100, child: Center(child: CircularProgressIndicator(color: Colors.white70, strokeWidth: 2)))),
        ),
      );
    } else {
      content = Text(message.mensaje ?? '', style: TextStyle(color: isMe ? Colors.black : Colors.white));
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: isMe ? Colors.orangeAccent.withOpacity(0.9) : Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(15)),
          child: Column(
            crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              if (!isMe) Text(message.nombreUsuario, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber, fontSize: 12)),
              if (!isMe) const SizedBox(height: 4),
              content,
              Padding(padding: const EdgeInsets.only(top: 4.0), child: Text('${message.timestamp.substring(11, 16)}', style: TextStyle(fontSize: 10, color: isMe ? Colors.black54 : Colors.white70))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      color: Colors.black.withOpacity(0.7),
      child: Row(children: [
        IconButton(icon: const Icon(Icons.camera_alt_outlined, color: Colors.white70), onPressed: _showImageSourceDialog),
        Expanded(child: TextField(controller: _controller, style: const TextStyle(color: Colors.white), decoration: InputDecoration.collapsed(hintText: 'Escribe un mensaje...', hintStyle: TextStyle(color: Colors.grey[400])), onSubmitted: (text) => _sendMessage())),
        IconButton(icon: const Icon(Icons.send, color: Colors.orange), onPressed: _sendMessage),
      ]),
    );
  }
}

// pages/chatter_screen.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../config/constants.dart';
import 'package:http/http.dart' as http;
import '../config/environment.dart' as env;

class ChatterScreen extends StatefulWidget {
  final int userId;
  final String username;
  final String email;

  ChatterScreen({
    required this.userId,
    required this.username,
    required this.email,
  });

  @override
  _ChatterScreenState createState() => _ChatterScreenState();
}

class _ChatterScreenState extends State<ChatterScreen> {
  final chatMsgTextController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String selectedCategory = 'Chat';
  List<Map<String, dynamic>> messages = [];
  Map<String, List<Map<String, dynamic>>> categories = {
    'Closet': [],
    'Peinados': [],
    'Historial': [],
  };

  @override
  void initState() {
    super.initState();
    fetchChatMessages();
    fetchCategoryImages('Closet');
    fetchCategoryImages('Peinados');
  }

  Future<void> fetchChatMessages() async {
    final response = await ApiService.get('api/chat/messages/${widget.userId}');
    if (response.statusCode == 200) {
      setState(() {
        messages = List<Map<String, dynamic>>.from(jsonDecode(response.body));
      });
    }
  }

  Future<void> fetchCategoryImages(String category) async {
    final Map<String, int> categoriesMap = {
      'Closet': 1,
      'Peinados': 2,
      'Chat': 3,
    };

    final categoryId = categoriesMap[category];
    if (categoryId == null) return;

    final response = await ApiService.get(
      'images?user_id=${widget.userId}&category_id=$categoryId',
    );

    if (response.statusCode == 200) {
      setState(() {
        categories[category] = List<Map<String, dynamic>>.from(
          jsonDecode(response.body),
        );
      });
    }
  }

  Future<void> fetchHistoryImages() async {
    final response = await ApiService.get('images/history/${widget.userId}');
    if (response.statusCode == 200) {
      setState(() {
        categories['Historial'] = List<Map<String, dynamic>>.from(
          jsonDecode(response.body),
        );
      });
    }
  }

  Future<void> sendImage(ImageSource source) async {
  final pickedFile = await _picker.pickImage(
    source: source,
    imageQuality: 70,
  );

  if (pickedFile == null) return;

  try {
    Map<String, int> categoriesMap = {'Closet': 1, 'Peinados': 2, 'Chat': 3};
    final categoryId = categoriesMap[selectedCategory]!;

    // SUBIR IMAGEN AL SERVIDOR
    final response = await ApiService.postMultipart(
      'images',
      fields: {
        'user_id': widget.userId.toString(),
        'category_id': categoryId.toString(),
      },
      file: File(pickedFile.path),
      fileKey: 'image',
    );

    final res = await http.Response.fromStream(response);
    if (res.statusCode != 200) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al subir imagen: ${res.statusCode}')),
      );
      return;
    }

    final imgData = jsonDecode(res.body);
    final filename = imgData['filename'];

    // SI ES CHAT: AGREGAR MENSAJE + ENVIAR AL WEBHOOK
    if (selectedCategory == 'Chat') {
      await ApiService.post('api/chat/messages', {
        'user_id': widget.userId,
        'text': null,
        'sender': 'user',
        'image': filename,
      });

      setState(() {
        messages.add({
          'sender': 'user',
          'text': null,
          'image': filename,
        });
      });

      // 🔥🔥 ENVIAR AL WEBHOOK N8N
      final webhookResponse = await http.post(
        Uri.parse(env.Environment.WEBHOOK_N8N),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': widget.userId,
          'type': 'image',
          'sender': widget.username,
          'image': 'http://142.93.19.137:3000/uploads/$filename',
        }),
      );

      // 🔥 Manejar respuesta del webhook (texto o imagenes)
      if (webhookResponse.statusCode == 200) {
        final data = jsonDecode(webhookResponse.body);

        if (data['output'] != null && data['output'] is List) {
          final List<Map<String, dynamic>> newMessages = [];

          for (var item in data['output']) {
            if (item['type'] == 'text') {
              await ApiService.post('api/chat/messages', {
                'user_id': widget.userId,
                'text': item['content'],
                'sender': 'ai',
              });

              newMessages.add({
                'sender': 'ai',
                'text': item['content'],
                'image': null,
              });
            }

            if (item['type'] == 'image') {
              final url = item['url'];

              await ApiService.post('api/chat/messages', {
                'user_id': widget.userId,
                'image': url,
                'text': null,
                'sender': 'ai',
              });

              newMessages.add({
                'sender': 'ai',
                'text': null,
                'image': url,
              });
            }
          }

          setState(() {
            messages.addAll(newMessages);
          });
        }
      }
    }

    // SI ES CLOSET O PEINADOS
    else {
      setState(() {
        categories[selectedCategory]!.add(imgData);
      });
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error subiendo imagen: $e')),
    );
  }
}

  Future<void> sendMessage() async {
    final text = chatMsgTextController.text.trim();
    if (text.isEmpty) return;

    final senderName = widget.email.split('@')[0];

    final response = await ApiService.post('api/chat/messages', {
      'user_id': widget.userId,
      'text': text,
      'sender': 'user',
    });

    if (response.statusCode == 200) {
      setState(() {
        messages.add({'sender': 'user', 'text': text, 'image': null});
        chatMsgTextController.clear();
      });

      final webhookResponse = await http.post(
        Uri.parse(env.Environment.WEBHOOK_N8N),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'user_id': widget.userId,
          'type': 'text',
          'text': text,
          'sender': widget.username,
          'image': null,
        }),
      );

      if (webhookResponse.statusCode == 200) {
        final data = jsonDecode(webhookResponse.body);
        if (data['output'] != null && data['output'] is List) {
          final List<Map<String, dynamic>> newMessages = [];
          for (var item in data['output']) {
            if (item['type'] == 'text') {
              await ApiService.post('api/chat/messages', {
                'user_id': widget.userId,
                'text': item['content'],
                'sender': 'ai',
              });
              newMessages.add({
                'sender': 'ai',
                'text': item['content'],
                'image': null,
              });
            } else if (item['type'] == 'image') {
              final url = item['url'];
              await ApiService.post('api/chat/messages', {
                'user_id': widget.userId,
                'image': url,
                'text': null,
                'sender': 'ai',
              });
              newMessages.add({'sender': 'ai', 'text': null, 'image': url});
            }
          }
          setState(() {
            messages.addAll(newMessages);
          });
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al enviar el mensaje: ${response.statusCode}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('CHAT-Z')),
      drawer: Drawer(
        child: ListView(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(widget.username),
              accountEmail: Text(widget.email),
            ),
            ListTile(
              leading: Icon(Icons.chat),
              title: Text('Chat'),
              onTap: () {
                Navigator.pop(context); // cierra Drawer
                setState(() => selectedCategory = 'Chat');
              },
            ),
            ListTile(
              leading: Icon(Icons.checkroom),
              title: Text('Closet'),
              onTap: () {
                Navigator.pop(context);
                setState(() => selectedCategory = 'Closet');
                fetchCategoryImages('Closet');
              },
            ),
            ListTile(
              leading: Icon(Icons.face),
              title: Text('Peinados'),
              onTap: () {
                Navigator.pop(context);
                setState(() => selectedCategory = 'Peinados');
                fetchCategoryImages('Peinados');
              },
            ),
            ListTile(
              leading: Icon(Icons.history),
              title: Text('Historial de uso'),
              onTap: () {
                Navigator.pop(context);
                setState(() => selectedCategory = 'Historial');
                fetchHistoryImages();
              },
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: selectedCategory == 'Chat'
                ? ChatStream(messages: messages, username: widget.username)
                : CategoryImagesView(images: categories[selectedCategory]!),
          ),
          if (selectedCategory == 'Chat')
            Container(
              padding: EdgeInsets.all(10),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.photo),
                    onPressed: () => sendImage(ImageSource.gallery),
                  ),
                  IconButton(
                    icon: Icon(Icons.camera_alt),
                    onPressed: () => sendImage(ImageSource.camera),
                  ),
                  Expanded(
                    child: TextField(
                      controller: chatMsgTextController,
                      decoration: kMessageTextFieldDecoration,
                    ),
                  ),
                  IconButton(icon: Icon(Icons.send), onPressed: sendMessage),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: selectedCategory != 'Chat'
          ? FloatingActionButton(
              backgroundColor: Colors.deepPurple,
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  builder: (context) => Container(
                    height: 120,
                    child: Column(
                      children: [
                        ListTile(
                          leading: Icon(Icons.photo),
                          title: Text('Galería'),
                          onTap: () {
                            Navigator.pop(context);
                            sendImage(ImageSource.gallery);
                          },
                        ),
                        ListTile(
                          leading: Icon(Icons.camera_alt),
                          title: Text('Cámara'),
                          onTap: () {
                            Navigator.pop(context);
                            sendImage(ImageSource.camera);
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: Icon(Icons.add_a_photo),
            )
          : null,
    );
  }
}

// -------------------------
// Chat Stream
// -------------------------
class ChatStream extends StatelessWidget {
  final List<Map<String, dynamic>> messages;
  final String username;

  ChatStream({required this.messages, required this.username});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      reverse: true,
      padding: EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final msg = messages[messages.length - 1 - index];
        final displaySender = msg['sender'] == 'user' ? username : 'AI 🤖';
        return MessageBubble(
          msgText: msg['text'],
          msgImage: msg['image'],
          msgSender: displaySender,
          user: msg['sender'] == 'user',
        );
      },
    );
  }
}

// -------------------------
// Category Images
// -------------------------
class CategoryImagesView extends StatelessWidget {
  final List<Map<String, dynamic>> images;

  CategoryImagesView({required this.images});

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return Center(child: Text('No hay imágenes'));
    return GridView.builder(
      padding: EdgeInsets.all(10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        final img = images[index];
        final url = 'http://142.93.19.137:3000/uploads/${img['filename']}';
        return Padding(
          padding: EdgeInsets.all(4),
          child: Image.network(url, fit: BoxFit.cover),
        );
      },
    );
  }
}

// ===============================================================
// MESSAGE BUBBLE
// ===============================================================

class MessageBubble extends StatelessWidget {
  final String? msgText;
  final String msgSender;
  final String? msgImage;
  final bool user;

  MessageBubble({
    this.msgText,
    required this.msgSender,
    required this.user,
    this.msgImage,
  });

  /// 🔥 FUNCIÓN CLAVE
  /// Arregla imágenes locales (filename) y URLs completas (IA)
  String _resolveImageUrl(String img) {
    if (img.startsWith('http')) {
      return img; // ya es URL completa
    }
    return 'http://142.93.19.137:3000/uploads/$img';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: user
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              msgSender,
              style: TextStyle(
                fontSize: 13,
                fontFamily: 'Poppins',
                color: Colors.black87,
              ),
            ),
          ),
          Material(
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(50),
              topLeft: user ? Radius.circular(50) : Radius.circular(0),
              bottomRight: Radius.circular(50),
              topRight: user ? Radius.circular(0) : Radius.circular(50),
            ),
            color: user ? Colors.blue : Colors.white,
            elevation: 5,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              child: msgImage != null
                  ? Image.network(_resolveImageUrl(msgImage!), width: 200)
                  : Text(
                      msgText ?? '',
                      style: TextStyle(
                        color: user ? Colors.white : Colors.blue,
                        fontFamily: 'Poppins',
                        fontSize: 15,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
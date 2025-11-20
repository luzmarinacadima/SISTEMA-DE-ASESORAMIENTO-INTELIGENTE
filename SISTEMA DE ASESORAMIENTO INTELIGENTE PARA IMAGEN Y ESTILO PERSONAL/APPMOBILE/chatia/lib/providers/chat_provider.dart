import 'package:flutter/material.dart';
import '../models/message.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  List<Message> _messages = [];
  List<Message> get messages => _messages;

  Future<void> loadMessages(int userId) async {
    _messages = await ChatService.getMessages(userId);
    notifyListeners();
  }

  Future<void> sendMessage(int userId, String text, {String? imageUrl}) async {
    await ChatService.sendMessage(userId, text, imageUrl: imageUrl);
    await loadMessages(userId);
  }
}

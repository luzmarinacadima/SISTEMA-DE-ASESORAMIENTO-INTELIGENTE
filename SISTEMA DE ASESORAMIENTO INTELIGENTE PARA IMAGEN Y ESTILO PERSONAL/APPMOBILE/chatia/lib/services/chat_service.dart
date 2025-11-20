import 'dart:convert';
import '../models/message.dart';
import 'api_service.dart';

class ChatService {
  static Future<void> sendMessage(
    int userId,
    String text, {
    String? imageUrl,
  }) async {
    await ApiService.post("chat/messages", {
      "user_id": userId,
      "message": text,
      "sender": "user",
      "image_url": imageUrl,
    });
  }

  static Future<List<Message>> getMessages(int userId) async {
    final res = await ApiService.get("chat/messages/$userId");
    if (res.statusCode == 200) {
      List data = jsonDecode(res.body);
      return data.map((e) => Message.fromJson(e)).toList();
    }
    return [];
  }
}

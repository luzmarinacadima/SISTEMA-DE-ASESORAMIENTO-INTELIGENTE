import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';

class ChatScreen extends StatelessWidget {
  final int userId;

  ChatScreen({required this.userId});

  @override
  Widget build(BuildContext context) {
    final chatProvider = Provider.of<ChatProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Chat con IA")),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              reverse: true,
              itemCount: chatProvider.messages.length,
              itemBuilder: (context, index) {
                final msg = chatProvider.messages[index];
                return MessageBubble(
                  msgText: msg.text,
                  msgSender: msg.sender,
                  user: msg.sender == "user",
                  imageUrl: msg.imageUrl,
                );
              },
            ),
          ),
          ChatInput(userId: userId),
        ],
      ),
    );
  }
}

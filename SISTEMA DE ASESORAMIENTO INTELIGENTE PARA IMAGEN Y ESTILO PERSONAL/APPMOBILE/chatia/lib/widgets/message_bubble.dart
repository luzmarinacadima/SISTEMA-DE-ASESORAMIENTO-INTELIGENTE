import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  final String msgText;
  final String msgSender;
  final bool user;
  final String? imageUrl;

  MessageBubble({
    required this.msgText,
    required this.msgSender,
    required this.user,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
        padding: EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: user ? Colors.blue : Colors.grey[200],
          borderRadius: BorderRadius.circular(15),
        ),
        child: Column(
          crossAxisAlignment: user
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            if (imageUrl != null)
              Image.network(imageUrl!, width: 200, fit: BoxFit.cover),
            if (msgText.isNotEmpty)
              Text(
                msgText,
                style: TextStyle(
                  color: user ? Colors.white : Colors.black,
                  fontSize: 16,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

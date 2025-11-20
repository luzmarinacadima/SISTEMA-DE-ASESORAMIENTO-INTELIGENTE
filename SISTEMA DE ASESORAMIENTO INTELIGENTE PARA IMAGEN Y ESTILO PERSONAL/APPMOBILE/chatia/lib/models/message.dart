class Message {
  final int id;
  final int userId;
  final String text;
  final String sender;
  final String? imageUrl;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.userId,
    required this.text,
    required this.sender,
    this.imageUrl,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'],
      userId: json['user_id'],
      text: json['message'] ?? '',
      sender: json['sender'],
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

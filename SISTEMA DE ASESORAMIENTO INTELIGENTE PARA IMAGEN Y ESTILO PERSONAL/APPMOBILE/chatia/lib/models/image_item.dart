class ImageItem {
  final int id;
  final int userId;
  final String url;
  final String category;

  ImageItem({
    required this.id,
    required this.userId,
    required this.url,
    required this.category,
  });

  factory ImageItem.fromJson(Map<String, dynamic> json) {
    return ImageItem(
      id: json['id'],
      userId: json['user_id'],
      url: json['url'],
      category: json['category'],
    );
  }
}

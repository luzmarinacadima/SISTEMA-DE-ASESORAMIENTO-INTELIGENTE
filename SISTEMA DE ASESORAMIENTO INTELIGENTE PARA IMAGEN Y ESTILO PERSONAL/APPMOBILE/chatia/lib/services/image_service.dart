import 'dart:convert';
import '../models/image_item.dart';
import 'api_service.dart';

class ImageService {
  static Future<List<ImageItem>> getImages(int userId, String category) async {
    final res = await ApiService.get("images/$userId/$category");
    if (res.statusCode == 200) {
      List data = jsonDecode(res.body);
      return data.map((e) => ImageItem.fromJson(e)).toList();
    }
    return [];
  }

  static Future<void> uploadImage(
    int userId,
    String imageUrl,
    String category,
  ) async {
    await ApiService.post("images/upload", {
      "user_id": userId,
      "url": imageUrl,
      "category": category,
    });
  }
}

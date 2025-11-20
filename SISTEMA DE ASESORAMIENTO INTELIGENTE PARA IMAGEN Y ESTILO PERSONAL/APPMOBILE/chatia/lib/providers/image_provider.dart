import 'package:flutter/material.dart';
import '../models/image_item.dart';
import '../services/image_service.dart';

class ImageProviderApp extends ChangeNotifier {
  List<ImageItem> _images = [];
  List<ImageItem> get images => _images;

  Future<void> loadImages(int userId, String category) async {
    _images = await ImageService.getImages(userId, category);
    notifyListeners();
  }

  Future<void> addImage(int userId, String url, String category) async {
    await ImageService.uploadImage(userId, url, category);
    await loadImages(userId, category);
  }
}

import 'package:flutter/material.dart';
import '../models/image_item.dart';

class ImageGrid extends StatelessWidget {
  final List<ImageItem> images;

  ImageGrid({required this.images});

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) {
      return Center(child: Text("No hay imágenes"));
    }

    return GridView.builder(
      padding: EdgeInsets.all(10),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
      ),
      itemCount: images.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.all(4),
          child: Image.network(images[index].url, fit: BoxFit.cover),
        );
      },
    );
  }
}

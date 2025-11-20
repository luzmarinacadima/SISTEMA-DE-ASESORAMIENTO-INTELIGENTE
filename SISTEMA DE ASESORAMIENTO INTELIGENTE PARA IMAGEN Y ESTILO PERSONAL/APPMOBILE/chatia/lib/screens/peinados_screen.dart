import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/image_provider.dart';
import '../widgets/image_grid.dart';

class PeinadosScreen extends StatelessWidget {
  final int userId;

  PeinadosScreen({required this.userId});

  @override
  Widget build(BuildContext context) {
    final imageProvider = Provider.of<ImageProviderApp>(context);

    return Scaffold(
      appBar: AppBar(title: Text("Peinados")),
      body: ImageGrid(images: imageProvider.images),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add_a_photo),
        onPressed: () {
          // lógica para subir imagen
        },
      ),
    );
  }
}

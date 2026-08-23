import 'package:flutter/material.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(leading: Icon(Icons.favorite, color: Colors.red), title: Text('iPhone 15')),
          ListTile(leading: Icon(Icons.favorite, color: Colors.red), title: Text('Nike Air Max')),
        ],
      ),
    );
  }
}
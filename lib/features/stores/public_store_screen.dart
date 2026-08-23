import 'package:flutter/material.dart';

class PublicStoreScreen extends StatelessWidget {
  final String storeSlug;

  const PublicStoreScreen({super.key, this.storeSlug = 'goodnews-gadgets'});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(storeSlug.replaceAll('-', ' ').toUpperCase())),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 120, color: Colors.purple.shade100),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const CircleAvatar(radius: 30, child: Icon(Icons.store)),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(storeSlug, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Text('⭐ 4.8 (120 reviews)', style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton(onPressed: () {}, child: const Text('Follow')),
                ],
              ),
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text('Store Products', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}
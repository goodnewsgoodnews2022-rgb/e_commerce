import 'package:flutter/material.dart';

class PromotionsScreen extends StatelessWidget {
  const PromotionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Store Promotions')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Card(
            child: ListTile(
              title: Text('Black Friday Deal'),
              subtitle: Text('20% OFF • 50 Products'),
              trailing: Text('Nov 20 - Nov 30'),
            ),
          ),
        ],
      ),
    );
  }
}
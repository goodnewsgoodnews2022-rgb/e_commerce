import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key, required String storeId, required String storeName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const TextField(
            decoration: InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Search Help Topics...',
            ),
          ),
          const SizedBox(height: 16),
          const ListTile(title: Text('Orders & Shipping')),
          const ListTile(title: Text('Payments & Withdrawals')),
          const ListTile(title: Text('Selling on Harvest Market')),
          ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.chat),
            label: const Text('Chat with Support'),
          )
        ],
      ),
    );
  }
}
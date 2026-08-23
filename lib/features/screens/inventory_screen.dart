import 'package:flutter/material.dart';

class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory Management')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            title: Text('iPhone 15'),
            subtitle: Text('Stock: 12 Units'),
            trailing: Icon(Icons.edit),
          ),
          ListTile(
            title: Text('Nike Air Max'),
            subtitle: Text('Stock: 5 Units'),
            trailing: Icon(Icons.edit),
          ),
          ListTile(
            title: Text('Wireless Headset'),
            subtitle: Text('Stock: 2 Units ⚠️ Low Stock', style: TextStyle(color: Colors.red)),
            trailing: Icon(Icons.edit),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}
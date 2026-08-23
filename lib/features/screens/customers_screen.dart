import 'package:flutter/material.dart';

class CustomersScreen extends StatelessWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Customers')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(
            leading: CircleAvatar(child: Text('J')),
            title: Text('John Doe'),
            subtitle: Text('25 Orders Completed'),
            trailing: Icon(Icons.chat_bubble_outline),
          ),
          ListTile(
            leading: CircleAvatar(child: Text('D')),
            title: Text('David Smith'),
            subtitle: Text('12 Orders Completed'),
            trailing: Icon(Icons.chat_bubble_outline),
          ),
        ],
      ),
    );
  }
}
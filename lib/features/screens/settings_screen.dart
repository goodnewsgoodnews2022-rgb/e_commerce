import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: const [
          ListTile(leading: Icon(Icons.security), title: Text('Security')),
          ListTile(leading: Icon(Icons.lock), title: Text('Privacy')),
          ListTile(leading: Icon(Icons.payment), title: Text('Payment Methods')),
          ListTile(leading: Icon(Icons.language), title: Text('Language')),
        ],
      ),
    );
  }
}
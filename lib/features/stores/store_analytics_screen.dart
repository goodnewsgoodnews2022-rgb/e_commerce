// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class StoreAnalyticsScreen extends StatelessWidget {
  const StoreAnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Store Analytics'),
        backgroundColor: const Color(0xFF5E42C2),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Daily Performance Snapshot', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildStatTile('Daily Views', '1,240 impressions', Icons.remove_red_eye, Colors.teal),
            _buildStatTile('Conversion Rate', '3.8%', Icons.trending_up, Colors.green),
            _buildStatTile('Average Order Value', '₦28,500', Icons.payments, Colors.blue),
            _buildStatTile('Repeat Customers', '42%', Icons.repeat, Colors.purple),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(String title, String value, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: color.withOpacity(0.1), child: Icon(icon, color: color)),
        title: Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey)),
        trailing: Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
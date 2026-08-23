import 'package:flutter/material.dart';

class StoreInventoryScreen extends StatelessWidget {
  const StoreInventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final inventory = [
      {'name': 'iPhone 14 Pro Max', 'sku': 'SKU-001', 'stock': 14, 'status': 'In Stock'},
      {'name': 'Wireless Headset', 'sku': 'SKU-002', 'stock': 3, 'status': 'Low Stock'},
      {'name': 'Smart Watch X8', 'sku': 'SKU-003', 'stock': 0, 'status': 'Out of Stock'},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory Control'),
        backgroundColor: const Color(0xFF5E42C2),
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: inventory.length,
        itemBuilder: (context, index) {
          final item = inventory[index];
          final bool isOut = item['stock'] == 0;
          return Card(
            child: ListTile(
              title: Text(item['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('SKU: ${item['sku']} | Remaining: ${item['stock']}'),
              trailing: Text(
                item['status'] as String,
                style: TextStyle(
                  color: isOut ? Colors.red : (item['stock'] as int) < 5 ? Colors.orange : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
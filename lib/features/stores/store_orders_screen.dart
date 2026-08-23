// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class StoreOrdersScreen extends StatelessWidget {
  const StoreOrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final orders = [
      {'id': '#ORD-9921', 'customer': 'John Doe', 'items': '2 Items', 'amount': '₦120,000', 'status': 'Pending', 'color': Colors.orange},
      {'id': '#ORD-9920', 'customer': 'Sarah Smith', 'items': '1 Item', 'amount': '₦45,000', 'status': 'Processing', 'color': Colors.blue},
      {'id': '#ORD-9919', 'customer': 'Alex Johnson', 'items': '3 Items', 'amount': '₦210,000', 'status': 'Shipped', 'color': Colors.purple},
      {'id': '#ORD-9918', 'customer': 'Mary Kingsley', 'items': '1 Item', 'amount': '₦15,000', 'status': 'Delivered', 'color': Colors.green},
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Orders'),
        backgroundColor: const Color(0xFF5E42C2),
        foregroundColor: Colors.white,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: orders.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: (order['color'] as Color).withOpacity(0.15),
                child: Icon(Icons.shopping_bag, color: order['color'] as Color),
              ),
              title: Text('${order['id']} - ${order['customer']}', style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text('${order['items']} • ${order['amount']}'),
              trailing: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (order['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  order['status'] as String,
                  style: TextStyle(color: order['color'] as Color, fontWeight: FontWeight.bold, fontSize: 11),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
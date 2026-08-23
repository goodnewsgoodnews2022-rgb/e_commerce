import 'package:flutter/material.dart';

class SalesProfitScreen extends StatelessWidget {
  const SalesProfitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales & Profit Reports')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          ListTile(title: Text('Today'), trailing: Text('₦85,000', style: TextStyle(fontWeight: FontWeight.bold))),
          ListTile(title: Text('This Week'), trailing: Text('₦420,000', style: TextStyle(fontWeight: FontWeight.bold))),
          ListTile(title: Text('This Month'), trailing: Text('₦1,245,300', style: TextStyle(fontWeight: FontWeight.bold))),
          Divider(),
          ListTile(title: Text('Total Expenses'), trailing: Text('₦400,000', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))),
          ListTile(title: Text('Net Profit'), trailing: Text('₦845,300', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderScreen extends StatefulWidget {
  final String storeId;

  const OrderScreen({super.key, required this.storeId});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchOrders();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await _supabase
          .from('orders')
          .select('''
            id,
            order_number,
            customer_id,
            total_amount,
            status,
            created_at,
            customer:users(first_name, last_name, email)
          ''')
          .eq('store_id', widget.storeId)
          .order('created_at', ascending: false);

      _orders = List<Map<String, dynamic>>.from(response);
    } catch (e) {
      _error = e.toString();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _supabase
          .from('orders')
          .update({'status': newStatus})
          .eq('id', orderId);
      // Refresh list
      await _fetchOrders();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Order status updated')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: $_error'),
                      ElevatedButton(
                        onPressed: _fetchOrders,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : _orders.isEmpty
                  ? const Center(child: Text('No orders yet'))
                  : ListView.builder(
                      itemCount: _orders.length,
                      itemBuilder: (ctx, index) {
                        final order = _orders[index];
                        final customer = order['customer'] as Map?;
                        final name = customer != null
                            ? '${customer['first_name'] ?? ''} ${customer['last_name'] ?? ''}'
                            : 'Unknown';
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(order['order_number']?.substring(0, 2) ?? ''),
                            ),
                            title: Text('Order #${order['order_number']}'),
                            subtitle: Text('$name - ₦${order['total_amount']}'),
                            trailing: DropdownButton<String>(
                              value: order['status'] ?? 'pending',
                              items: const [
                                DropdownMenuItem(value: 'pending', child: Text('Pending')),
                                DropdownMenuItem(value: 'processing', child: Text('Processing')),
                                DropdownMenuItem(value: 'shipped', child: Text('Shipped')),
                                DropdownMenuItem(value: 'delivered', child: Text('Delivered')),
                                DropdownMenuItem(value: 'cancelled', child: Text('Cancelled')),
                              ],
                              onChanged: (newStatus) {
                                if (newStatus != null) {
                                  _updateOrderStatus(order['id'], newStatus);
                                }
                              },
                            ),
                            isThreeLine: false,
                            onTap: () {
                              // Optionally show order details
                            },
                          ),
                        );
                      },
                    ),
    );
  }
}
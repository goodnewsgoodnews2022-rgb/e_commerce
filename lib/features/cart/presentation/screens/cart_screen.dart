// ignore_for_file: deprecated_member_use, unnecessary_underscores

import 'package:flutter/material.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool _buyFromMultipleStores = true;

  final List<Map<String, dynamic>> _cartItems = [
    {'name': 'AirPods Pro 2nd Gen', 'store': 'Tech Hub', 'price': 165000, 'qty': 1, 'icon': Icons.headphones},
    {'name': 'Nike Air Max 270', 'store': 'Footwear Store', 'price': 85000, 'qty': 1, 'icon': Icons.directions_run},
    {'name': 'Wireless Speaker', 'store': 'Gadget World', 'price': 45000, 'qty': 1, 'icon': Icons.speaker},
  ];

  int get _subtotal => _cartItems.fold(0, (sum, item) => sum + ((item['price'] as int) * (item['qty'] as int)));
  int get _shippingFee => 3000;
  int get _total => _subtotal + _shippingFee;

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF5E42C2);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      appBar: AppBar(
        title: Text('My Cart (${_cartItems.length})', style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(onPressed: () {}, child: const Text('Edit', style: TextStyle(color: primaryPurple, fontWeight: FontWeight.bold))),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Cart Items List Card
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: ListView.separated(
                  itemCount: _cartItems.length,
                  separatorBuilder: (_, __) => const Divider(height: 24),
                  itemBuilder: (context, index) {
                    final item = _cartItems[index];
                    return Row(
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                          child: Icon(item['icon'] as IconData, color: Colors.grey),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(item['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                  GestureDetector(
                                    onTap: () => setState(() => _cartItems.removeAt(index)),
                                    child: const Icon(Icons.close, size: 16, color: Colors.grey),
                                  ),
                                ],
                              ),
                              Text(item['store'] as String, style: const TextStyle(color: Colors.grey, fontSize: 11)),
                              const SizedBox(height: 4),
                              Text('₦${item['price']}', style: const TextStyle(fontWeight: FontWeight.bold, color: primaryPurple, fontSize: 13)),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
                                    child: Row(
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            if ((item['qty'] as int) > 1) {
                                              setState(() => item['qty'] = (item['qty'] as int) - 1);
                                            }
                                          },
                                          child: const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2), child: Text('-')),
                                        ),
                                        Text('${item['qty']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                        InkWell(
                                          onTap: () => setState(() => item['qty'] = (item['qty'] as int) + 1),
                                          child: const Padding(padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2), child: Text('+')),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            ],
                          ),
                        )
                      ],
                    );
                  },
                ),
              ),
            ),

            // Price Breakdown & Paystack Payment Trigger Section
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Subtotal', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text('₦$_subtotal', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Shipping Fee', style: TextStyle(color: Colors.grey, fontSize: 13)),
                      Text('₦$_shippingFee', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    ],
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('₦$_total', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: primaryPurple)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Checkout Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryPurple,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: () {
                        // Triggers Paystack / Flutterwave modal flow
                        _processPaymentGateway(context);
                      },
                      child: const Text('Checkout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Multi-Store Toggle Switch
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Buy from multiple stores', style: TextStyle(fontSize: 12, color: Colors.black87)),
                      Switch(
                        value: _buyFromMultipleStores,
                        activeColor: primaryPurple,
                        onChanged: (val) => setState(() => _buyFromMultipleStores = val),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  /// Initializing Payment Gateway Integration Hook (Paystack / Flutterwave)
  void _processPaymentGateway(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Select Payment Gateway', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              ListTile(
                leading: const Icon(Icons.payment, color: Color(0xFF09A5DB)),
                title: const Text('Paystack Gateway'),
                subtitle: const Text('Pay with Card, Bank Transfer, or USSD'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening Paystack Payment Checkout...')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.account_balance_wallet, color: Color(0xFFFB9A00)),
                title: const Text('Flutterwave Gateway'),
                subtitle: const Text('Pay with Mobile Money, Cards & Transfer'),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Opening Flutterwave Gateway...')),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
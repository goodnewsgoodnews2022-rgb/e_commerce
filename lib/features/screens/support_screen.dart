// ignore_for_file: use_build_context_synchronously, deprecated_member_use, depend_on_referenced_packages

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          _buildFaqItem(
            'How do I add a product?',
            'Open the drawer and tap "Post Product". Fill in the product details and upload images.',
          ),
          _buildFaqItem(
            'How do I manage orders?',
            'Go to the "Orders" section from the drawer to see all orders and update their status.',
          ),
          _buildFaqItem(
            'Can I change my store name?',
            'Yes, go to "Edit Store" in the drawer and update the store name field.',
          ),
          _buildFaqItem(
            'How do I contact support?',
            'Use the "Contact Us" button below to send us an email.',
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              final email = 'support@yourapp.com';
              final subject = 'Help Request';
              final body = 'Hello, I need help with...';
              final url = 'mailto:$email?subject=${Uri.encodeComponent(subject)}&body=${Uri.encodeComponent(body)}';
              if (await canLaunch(url)) {
                await launch(url);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Could not open email client')),
                );
              }
            },
            icon: const Icon(Icons.email),
            label: const Text('Contact Support'),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Store Policies',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('• Returns accepted within 14 days'),
                  const Text('• Free shipping on orders over ₦50,000'),
                  const Text('• Secure payments via multiple methods'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return ExpansionTile(
      title: Text(question, style: const TextStyle(fontWeight: FontWeight.w500)),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(answer),
        ),
      ],
    );
  }
}
import 'package:flutter/material.dart';
import 'create_store_payment_screen.dart';

class StoresScreen extends StatelessWidget {
  const StoresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF5E42C2);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      appBar: AppBar(
        title: const Text('All Stores', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // Search & Filter Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search stores or products...',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildFilterChip('All', isSelected: true),
                    _buildFilterChip('Nearby'),
                    _buildFilterChip('Top Rated'),
                    _buildFilterChip('New'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Stores List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildStoreListTile('Tech Hub', 'Gadgets & Electronics', '4.8 (1.2k)', 'Lagos', Colors.black),
                _buildStoreListTile('Zaara Store', 'Fashion & Accessories', '4.7 (890)', 'Abuja', Colors.black87),
                _buildStoreListTile('Glow Beauty', 'Beauty & Skincare', '4.9 (1.5k)', 'Lagos', Colors.pink.shade300),
                _buildStoreListTile('FurniHome', 'Home & Furniture', '4.6 (720)', 'Ibadan', Colors.brown),
                _buildStoreListTile('GameVault', 'Gaming & Accessories', '4.8 (950)', 'PH', Colors.indigo),
              ],
            ),
          ),

          // Bottom Fixed "Create Your Store" Action Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.storefront, color: Colors.white),
                label: const Text('Create Your Store', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateStoreWizardScreen()));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, {bool isSelected = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Chip(
        label: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 12)),
        backgroundColor: isSelected ? const Color(0xFF5E42C2) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildStoreListTile(String name, String category, String rating, String location, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 26,
          backgroundColor: color,
          child: Text(name[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
        title: Row(
          children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(width: 4),
            const Icon(Icons.verified, color: Colors.blue, size: 16),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: const [
              CircleAvatar(radius: 3, backgroundColor: Colors.green),
              SizedBox(width: 4),
              Text('Online', style: TextStyle(color: Colors.green, fontSize: 11)),
            ]),
            Text(category, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            Text('⭐ $rating • $location', style: const TextStyle(fontSize: 11, color: Colors.black87)),
          ],
        ),
      ),
    );
  }
}
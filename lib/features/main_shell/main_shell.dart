// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

// Import Feature Screens
import '../home/presentation/screens/home_screen.dart';
import '../discover/presentation/screens/discover_screen.dart';
import '../chat/presentation/screens/chat_list_screen.dart';
import '../profile/presentation/screens/profile_screen.dart';
import '../products/presentation/screens/add_product_screen.dart';

class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  // The 4 main primary persistent screens
  final List<Widget> _screens = const [
    HomeScreen(),
    DiscoverScreen(),
    ChatListScreen(),
    UserProfileScreen(),
  ];

  /// Handles Bottom Nav Taps & Intercepts the middle "Create" action
  void _onTabTapped(int index) {
    if (index == 2) {
      // Index 2 is the middle "CREATE (+)" action trigger
      _showCreateModalBottomSheet(context);
    } else {
      setState(() {
        // Map 4 screens onto 5 navigation tab slots (skipping the middle slot index)
        _currentIndex = index > 2 ? index - 1 : index;
      });
    }
  }

  /// Displays the interactive creation bottom sheet
  void _showCreateModalBottomSheet(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Create & Share',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              const Text(
                'Select what you would like to publish to the marketplace',
                style: TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 20),

              // Option 1: Add New Product
              _buildCreateOptionTile(
                context,
                icon: Icons.add_shopping_cart,
                color: theme.colorScheme.primary,
                title: 'Add New Product',
                subtitle: 'Physical goods, digital assets, or courses',
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddProductScreen()),
                  );
                },
              ),

              // Option 2: Upload Video Clip / Reel
              _buildCreateOptionTile(
                context,
                icon: Icons.video_call,
                color: Colors.pink,
                title: 'Upload Short Reel Video',
                subtitle: 'Showcase product in action to buyers',
                onTap: () {
                  Navigator.pop(ctx);
                  // Direct to Video Picker / Upload Screen
                },
              ),

              // Option 3: Post Store Announcement
              _buildCreateOptionTile(
                context,
                icon: Icons.campaign_outlined,
                color: Colors.orange,
                title: 'Post Store Announcement',
                subtitle: 'Share flash sales or updates with followers',
                onTap: () {
                  Navigator.pop(ctx);
                  // Direct to Post Screen
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCreateOptionTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 4),
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: color.withOpacity(0.1),
        child: Icon(icon, color: color),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      // IndexedStack preserves screen state across tab changes (no reloading)
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex >= 2 ? _currentIndex + 1 : _currentIndex,
        onTap: _onTabTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: theme.colorScheme.primary,
        unselectedItemColor: Colors.grey.shade600,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Home',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: 'Discover',
          ),
          // Middle Floating/Highlighted Create Action Button
          BottomNavigationBarItem(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
            label: 'Create',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: 'Chats',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
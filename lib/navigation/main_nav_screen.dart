// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

// Feature Screen Imports
import '../features/home/presentation/screens/home_screen.dart';
import '../features/discover/presentation/screens/discover_screen.dart';
import '../features/chat/presentation/screens/chat_list_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/cart/presentation/screens/cart_screen.dart';

// Placeholder/Actual Creation Screens
import '../features/products/presentation/screens/add_product_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const DiscoverScreen(),
    const SizedBox.shrink(), // Placeholder for CREATE
    const ChatListScreen(),
    const UserProfileScreen(),
  ];

  void _onTabTapped(int index) {
    if (index == 2) {
      _showCreateActionModal(context);
    } else {
      setState(() {
        _currentIndex = index;
      });
    }
  }

  /// Interactive Modal Sheet for the central "CREATE" button
  void _showCreateActionModal(BuildContext context) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Enables full height flexibility
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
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
                    'What do you want to create?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Option 1: Create Product (Opens AddProductScreen & routes result)
                  _buildCreateOption(
                    context,
                    icon: Icons.add_shopping_cart_rounded,
                    color: theme.colorScheme.primary,
                    title: 'Create Product',
                    subtitle: 'Add a product to list it for buyers and cart availability',
                    onTap: () async {
                      Navigator.pop(ctx);
                      final createdProduct = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AddProductScreen(),
                        ),
                      );

                      // If a product was created, immediately direct user to CartScreen
                      if (createdProduct != null && context.mounted) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const CartScreen(),
                          ),
                        );
                      }
                    },
                  ),

                  // Option 2: Upload Video
                  _buildCreateOption(
                    context,
                    icon: Icons.video_call_rounded,
                    color: Colors.pink,
                    title: 'Upload Product Video',
                    subtitle: 'Post a dynamic video clip to the home video feed',
                    onTap: () {
                      Navigator.pop(ctx);
                    },
                  ),

                  // Option 3: Create Social Post
                  _buildCreateOption(
                    context,
                    icon: Icons.post_add_rounded,
                    color: Colors.orange,
                    title: 'Create Store Post',
                    subtitle: 'Share updates, announcements, or price drops',
                    onTap: () {
                      Navigator.pop(ctx);
                    },
                  ),

                  // Option 4: Create Store
                  _buildCreateOption(
                    context,
                    icon: Icons.storefront_rounded,
                    color: Colors.teal,
                    title: 'Create New Store',
                    subtitle: 'Set up your business profile and start selling',
                    onTap: () {
                      Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCreateOption(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      color: Colors.grey.shade50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
          selectedItemColor: theme.colorScheme.primary,
          unselectedItemColor: Colors.grey.shade500,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Discover',
            ),
            BottomNavigationBarItem(
              icon: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: theme.colorScheme.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 22),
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
      ),
    );
  }
}
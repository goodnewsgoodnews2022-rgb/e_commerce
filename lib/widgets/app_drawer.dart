// ignore_for_file: deprecated_member_use

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  final String userName;
  final String userEmail;
  final Uint8List? profileImageBytes;
  final String? profileImagePath;
  final bool hasStore;

  static const Color primaryPurple = Color(0xFF5E42C2);

  const AppDrawer({
    super.key,
    this.userName = 'Goodnews Michael',
    this.userEmail = 'goodnews@harveststore.com',
    this.profileImageBytes,
    this.profileImagePath,
    this.hasStore = false,
  });

  ImageProvider? _getProfileImage() {
    if (profileImageBytes != null) {
      return MemoryImage(profileImageBytes!);
    }
    if (!kIsWeb && profileImagePath != null && profileImagePath!.isNotEmpty) {
      return FileImage(File(profileImagePath!));
    }
    return null;
  }

  void _navigateTo(BuildContext context, String routeName) {
    Navigator.pop(context); // Close the drawer first
    Navigator.of(context).pushNamed(routeName);
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = _getProfileImage();

    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20.0),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE))),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: primaryPurple.withOpacity(0.1),
                    backgroundImage: imageProvider,
                    child: imageProvider == null
                        ? const Icon(Icons.person, color: primaryPurple, size: 28)
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        InkWell(
                          onTap: () => _navigateTo(context, '/profile'),
                          child: const Text(
                            'View Profile',
                            style: TextStyle(
                              color: primaryPurple,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Menu Options
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                children: [
                  // --- SECTION 1: ACCOUNT ---
                  _buildSectionHeader('ACCOUNT'),
                  _buildDrawerItem(
                    icon: Icons.person_outline,
                    title: 'Profile',
                    onTap: () => _navigateTo(context, '/profile'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.shopping_bag_outlined,
                    title: 'My Orders',
                    onTap: () => _navigateTo(context, '/my-orders'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.favorite_border,
                    title: 'Favorites',
                    onTap: () => _navigateTo(context, '/favorites'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.notifications_none,
                    title: 'Notifications',
                    onTap: () => _navigateTo(context, '/notifications'),
                  ),

                  const Divider(height: 24, indent: 16, endIndent: 16),

                  // --- SECTION 2: SELL & BUSINESS ---
                  _buildSectionHeader('SELL & BUSINESS'),
                  _buildDrawerItem(
                    icon: Icons.storefront_outlined,
                    title: 'My Store',
                    onTap: () => _navigateTo(context, '/my-store'),
                  ),
                  if (!hasStore)
                    _buildDrawerItem(
                      icon: Icons.add_business_outlined,
                      title: 'Create Store',
                      onTap: () => _navigateTo(context, '/create-store'),
                    ),
                  _buildDrawerItem(
                    icon: Icons.dashboard_outlined,
                    title: 'Business Dashboard',
                    onTap: () => _navigateTo(context, '/business-dashboard'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.account_balance_wallet_outlined,
                    title: 'Wallet',
                    onTap: () => _navigateTo(context, '/wallet'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'Inventory',
                    onTap: () => _navigateTo(context, '/inventory'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.trending_up,
                    title: 'Sales & Profit',
                    onTap: () => _navigateTo(context, '/sales-profit'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.people_outline,
                    title: 'Customers',
                    onTap: () => _navigateTo(context, '/customers'),
                  ),

                  const Divider(height: 24, indent: 16, endIndent: 16),

                  // --- SECTION 3: GROW YOUR BUSINESS ---
                  _buildSectionHeader('GROW YOUR BUSINESS'),
                  _buildDrawerItem(
                    icon: Icons.handshake_outlined,
                    title: 'Affiliate',
                    onTap: () => _navigateTo(context, '/affiliate'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.campaign_outlined,
                    title: 'Advertising',
                    onTap: () => _navigateTo(context, '/advertising'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.local_offer_outlined,
                    title: 'Promotions',
                    onTap: () => _navigateTo(context, '/promotions'),
                  ),

                  const Divider(height: 24, indent: 16, endIndent: 16),

                  // --- SECTION 4: SUPPORT ---
                  _buildSectionHeader('SUPPORT'),
                  _buildDrawerItem(
                    icon: Icons.settings_outlined,
                    title: 'Settings',
                    onTap: () => _navigateTo(context, '/settings'),
                  ),
                  _buildDrawerItem(
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    onTap: () => _navigateTo(context, '/help-support'),
                  ),
                ],
              ),
            ),

            // Logout Action Component
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                'Logout',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).pushReplacementNamed('/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, top: 8.0, bottom: 4.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      dense: true,
      horizontalTitleGap: 0,
      leading: Icon(icon, color: Colors.black87, size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
    );
  }
}
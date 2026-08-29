// app_drawer.dart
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

  @override
  Widget build(BuildContext context) {
    final profileImage = _getProfileImage();

    return Drawer(
      child: Container(
        color: const Color(0xFFF9FAFC),
        child: Column(
          children: [
            // Drawer Header
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: primaryPurple,
              ),
              accountName: Text(
                userName.isNotEmpty ? userName : 'Goodnews Michael',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              accountEmail: Text(
                userEmail.isNotEmpty ? userEmail : 'goodnews@harveststore.com',
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: profileImage,
                child: profileImage == null
                    ? const Icon(
                        Icons.person,
                        size: 40,
                        color: primaryPurple,
                      )
                    : null,
              ),
            ),

            // Navigation Items
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    leading: const Icon(Icons.home_outlined, color: primaryPurple),
                    title: const Text('Home'),
                    onTap: () {
                      Navigator.pop(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.storefront_outlined, color: primaryPurple),
                    title: const Text('Stores'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/all-stores');
                    },
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.settings_outlined, color: Colors.black87),
                    title: const Text('Settings'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/settings');
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.help_outline, color: Colors.black87),
                    title: const Text('Help & Support'),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, '/help');
                    },
                  ),
                ],
              ),
            ),

            // Footer / Logout
            const Divider(),
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text(
                'Logout',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
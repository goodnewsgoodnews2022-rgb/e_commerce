// ignore_for_file: use_null_aware_elements, unused_field, unused_import, use_build_context_synchronously, deprecated_member_use

import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UserProfileScreen extends StatefulWidget {
  final Function(Uint8List? imageBytes, String? imagePath)? onImagePicked;

  const UserProfileScreen({super.key, this.onImagePicked});

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  final ImagePicker _picker = ImagePicker();

  // User profile data
  String _fullName = '';
  String _email = '';
  String _phone = '';
  String _address = '';
  String? _avatarUrl;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _errorMessage;

  // Local image state (for preview)
  Uint8List? _pickedImageBytes;
  XFile? _pickedImageFile;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  /// Load profile from Supabase
  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw Exception('User not logged in');
      }

      final response = await _supabase
          .from('profiles')
          .select('full_name, email, phone_number, address, avatar_url')
          .eq('id', user.id)
          .maybeSingle();

      if (response == null) {
        _fullName = user.email?.split('@').first ?? 'User';
        _email = user.email ?? '';
      } else {
        _fullName = response['full_name'] ?? '';
        _email = response['email'] ?? user.email ?? '';
        _phone = response['phone_number'] ?? '';
        _address = response['address'] ?? '';
        _avatarUrl = response['avatar_url'];
      }

      setState(() {});
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Save profile updates to Supabase
  Future<void> _saveProfile({
    required String fullName,
    required String email,
    required String phone,
    required String address,
    String? avatarUrl,
  }) async {
    setState(() => _isSaving = true);

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) throw Exception('Not logged in');

      final updates = {
        'full_name': fullName,
        'email': email,
        'phone_number': phone,
        'address': address,
        if (avatarUrl != null) 'avatar_url': avatarUrl,
        'updated_at': DateTime.now().toIso8601String(),
      };

      await _supabase.from('profiles').upsert({
        'id': user.id,
        ...updates,
      });

      setState(() {
        _fullName = fullName;
        _email = email;
        _phone = phone;
        _address = address;
        if (avatarUrl != null) _avatarUrl = avatarUrl;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    } catch (e) {
      // Check if it's a RLS error
      String errorMsg = e.toString();
      if (errorMsg.contains('row-level security policy')) {
        errorMsg = 'Permission denied. Please contact support to fix your account permissions.';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to update profile: $errorMsg'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  /// Pick an image from the device gallery, upload it, and save the URL
  Future<void> _pickAndUploadAvatar() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image == null) return;

      final user = _supabase.auth.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please log in again.')),
        );
        return;
      }

      final bytes = await image.readAsBytes();
      setState(() {
        _pickedImageBytes = bytes;
        _pickedImageFile = image;
      });

      // Determine MIME type and extension
      String mimeType = image.mimeType ?? 'image/jpeg';
      if (mimeType.contains('blob') || mimeType.isEmpty) {
        mimeType = 'image/jpeg';
      }
      String fileExt = mimeType.split('/').last;
      if (fileExt == 'jpeg') fileExt = 'jpg';

      final path = 'avatars/${user.id}/${DateTime.now().millisecondsSinceEpoch}.$fileExt';

      await _supabase.storage.from('public-media').uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(
              contentType: mimeType,
              upsert: false,
            ),
          );

      final publicUrl = _supabase.storage.from('public-media').getPublicUrl(path);

      await _saveProfile(
        fullName: _fullName,
        email: _email,
        phone: _phone,
        address: _address,
        avatarUrl: publicUrl,
      );

      if (widget.onImagePicked != null) {
        widget.onImagePicked!(bytes, image.path);
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to upload avatar: $e'), backgroundColor: Colors.red),
      );
    }
  }

  /// Opens the edit profile bottom sheet
  void _openEditProfileSheet() {
    final nameController = TextEditingController(text: _fullName);
    final phoneController = TextEditingController(text: _phone);
    final emailController = TextEditingController(text: _email);
    final addressController = TextEditingController(text: _address);
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Edit Personal Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
                  validator: (val) => val == null || val.isEmpty ? 'Please enter your name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)),
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) => val == null || val.isEmpty ? 'Please enter your email' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone_outlined)),
                  keyboardType: TextInputType.phone,
                  validator: (val) => val == null || val.isEmpty ? 'Please enter your phone number' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addressController,
                  decoration: const InputDecoration(labelText: 'Location / Address', prefixIcon: Icon(Icons.location_on_outlined)),
                  validator: (val) => val == null || val.isEmpty ? 'Please enter your address' : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _isSaving
                        ? null
                        : () {
                            if (formKey.currentState!.validate()) {
                              Navigator.pop(ctx);
                              _saveProfile(
                                fullName: nameController.text,
                                email: emailController.text,
                                phone: phoneController.text,
                                address: addressController.text,
                              );
                            }
                          },
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $_errorMessage'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadProfile,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    ImageProvider? avatarImage;
    if (_pickedImageBytes != null) {
      avatarImage = MemoryImage(_pickedImageBytes!);
    } else if (_avatarUrl != null && _avatarUrl!.isNotEmpty) {
      avatarImage = NetworkImage(_avatarUrl!);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Personal Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _openEditProfileSheet,
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Profile Photo
          Center(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    GestureDetector(
                      onTap: _pickAndUploadAvatar,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                        backgroundImage: avatarImage,
                        child: (avatarImage == null)
                            ? Icon(Icons.person, size: 55, color: theme.colorScheme.primary)
                            : null,
                      ),
                    ),
                    GestureDetector(
                      onTap: _pickAndUploadAvatar,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: theme.colorScheme.primary,
                        child: const Icon(Icons.camera_alt, color: Colors.white, size: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _fullName.isEmpty ? 'No Name' : _fullName,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  _email,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Verified User',
                    style: TextStyle(color: Colors.green, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Personal Information Section
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Personal Information',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.grey),
              ),
              TextButton.icon(
                onPressed: _openEditProfileSheet,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 4),

          _buildDetailTile(
            icon: Icons.person_outline,
            label: 'Full Name',
            value: _fullName.isEmpty ? 'Not set' : _fullName,
          ),
          _buildDetailTile(
            icon: Icons.email_outlined,
            label: 'Email Address',
            value: _email.isEmpty ? 'Not set' : _email,
          ),
          _buildDetailTile(
            icon: Icons.phone_outlined,
            label: 'Phone Number',
            value: _phone.isEmpty ? 'Not set' : _phone,
          ),
          _buildDetailTile(
            icon: Icons.location_on_outlined,
            label: 'Address / Location',
            value: _address.isEmpty ? 'Not set' : _address,
          ),

          const SizedBox(height: 24),

          // Update Button
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: theme.colorScheme.primary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _openEditProfileSheet,
              icon: const Icon(Icons.edit),
              label: const Text('Update Profile Details', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.grey.shade700, size: 22),
        title: Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black87),
        ),
      ),
    );
  }
}
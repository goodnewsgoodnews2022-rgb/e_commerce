import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreSettingScreen extends StatefulWidget {
  final String storeId;

  const StoreSettingScreen({super.key, required this.storeId, required String storeName});

  @override
  State<StoreSettingScreen> createState() => _StoreSettingScreenState();
}

class _StoreSettingScreenState extends State<StoreSettingScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  bool _isActive = true;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final response = await _supabase
          .from('stores')
          .select('is_active')
          .eq('id', widget.storeId)
          .single();
      if (mounted) {
        setState(() {
          _isActive = response['is_active'] ?? true;
        });
      }
    } catch (_) {}
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _toggleActive(bool value) async {
    setState(() => _isSaving = true);
    try {
      await _supabase
          .from('stores')
          .update({'is_active': value})
          .eq('id', widget.storeId);
      setState(() => _isActive = value);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(value ? 'Store is now active' : 'Store is now inactive')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Store Settings')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SwitchListTile(
                  title: const Text('Store Active'),
                  subtitle: const Text('When inactive, your store is hidden from customers'),
                  value: _isActive,
                  onChanged: _isSaving ? null : _toggleActive,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.local_shipping),
                  title: const Text('Shipping Settings'),
                  subtitle: const Text('Configure shipping methods and rates'),
                  onTap: () {
                    // Placeholder – implement shipping settings
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.payment),
                  title: const Text('Payment Methods'),
                  subtitle: const Text('Enable/disable payment options'),
                  onTap: () {
                    // Placeholder
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: const Text('Notification Preferences'),
                  subtitle: const Text('Manage email and push notifications'),
                  onTap: () {
                    // Placeholder
                  },
                ),
              ],
            ),
    );
  }
}
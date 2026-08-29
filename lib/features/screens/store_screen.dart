// ignore_for_file: unnecessary_string_interpolations, use_build_context_synchronously, unnecessary_import, control_flow_in_finally, deprecated_member_use

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:video_player/video_player.dart';

// ================================================================
//  PLACEHOLDER SCREENS (replace with your own implementations)
// ================================================================

class OrderScreen extends StatelessWidget {
  final String storeId;
  const OrderScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: const Center(child: Text('Order list for this store')),
    );
  }
}

class EditStoreScreen extends StatelessWidget {
  final String storeId;
  const EditStoreScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Store Profile')),
      body: const Center(child: Text('Edit store details here')),
    );
  }
}

class StoreSettingsScreen extends StatelessWidget {
  final String storeId;
  const StoreSettingsScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Store Settings')),
      body: const Center(child: Text('Store preferences & settings')),
    );
  }
}

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help & Support')),
      body: const Center(child: Text('FAQ and support contact')),
    );
  }
}

// Owner’s message inbox – lists all conversations and allows replying
class StoreInboxScreen extends StatefulWidget {
  final String storeId;
  final String storeName;
  final String? storeImageUrl;

  const StoreInboxScreen({
    super.key,
    required this.storeId,
    required this.storeName,
    this.storeImageUrl,
  });

  @override
  State<StoreInboxScreen> createState() => _StoreInboxScreenState();
}

class _StoreInboxScreenState extends State<StoreInboxScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _conversations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  Future<void> _loadConversations() async {
    try {
      // Get distinct users who sent messages to this store
      final response = await _supabase
          .from('store_messages')
          .select('sender_id')
          .eq('store_id', widget.storeId)
          .neq('sender_id', _supabase.auth.currentUser!.id); // exclude owner
      final userIds = response.map((e) => e['sender_id'] as String).toSet().toList();

      // For each user, get latest message
      List<Map<String, dynamic>> convos = [];
      for (var uid in userIds) {
        final lastMsg = await _supabase
            .from('store_messages')
            .select('message, created_at')
            .eq('store_id', widget.storeId)
            .eq('sender_id', uid)
            .order('created_at', ascending: false)
            .limit(1)
            .single();
        // Get user profile (name, avatar) – you may have a users table
        // For now, we just use the user ID
        convos.add({
          'user_id': uid,
          'last_message': lastMsg['message'] ?? '',
          'last_time': lastMsg['created_at'],
        });
      }
      setState(() {
        _conversations = convos;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not load messages: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Messages for ${widget.storeName}'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _conversations.isEmpty
              ? const Center(child: Text('No messages yet.'))
              : ListView.builder(
                  itemCount: _conversations.length,
                  itemBuilder: (ctx, index) {
                    final convo = _conversations[index];
                    return ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text('User ${convo['user_id']}'),
                      subtitle: Text(convo['last_message'] ?? ''),
                      trailing: Text(
                        convo['last_time']?.toString().substring(0, 10) ?? '',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onTap: () {
                        // Open individual chat with that user
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StoreMessageScreen(
                              storeId: widget.storeId,
                              storeName: widget.storeName,
                              ownerId: convo['user_id'], // the customer
                              storeImageUrl: widget.storeImageUrl,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}

// ================================================================
//  PRODUCT CLASS
// ================================================================

class Product {
  final String id;
  final String storeId;
  final String title;
  final String slug;
  final double price;
  final double? discountPrice;
  final String category;
  final String productType;
  final int stockQuantity;
  final String description;
  final String? imageUrl;
  final String? videoUrl;
  final String? shareLink;
  final bool isActive;
  final int viewsCount;
  final DateTime? createdAt;

  Product({
    required this.id,
    required this.storeId,
    required this.title,
    required this.slug,
    required this.price,
    this.discountPrice,
    required this.category,
    required this.productType,
    required this.stockQuantity,
    required this.description,
    this.imageUrl,
    this.videoUrl,
    this.shareLink,
    required this.isActive,
    required this.viewsCount,
    this.createdAt,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    String? imageUrl;

    final mediaUrls = map['media_urls'];

    if (mediaUrls is List && mediaUrls.isNotEmpty) {
      final first = mediaUrls.first;

      if (first != null && first.toString().trim().isNotEmpty) {
        imageUrl = first.toString();
      }
    } else if (mediaUrls is String && mediaUrls.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(mediaUrls);

        if (decoded is List && decoded.isNotEmpty) {
          final first = decoded.first;

          if (first != null && first.toString().trim().isNotEmpty) {
            imageUrl = first.toString();
          }
        }
      } catch (_) {}
    }

    bool isActive = true;

    final activeValue = map['is_active'];

    if (activeValue is bool) {
      isActive = activeValue;
    } else if (activeValue is String) {
      isActive = activeValue.toLowerCase() == 'true';
    }

    return Product(
      id: map['id']?.toString() ?? '',
      storeId: map['store_id']?.toString() ?? '',
      title: map['title']?.toString() ?? '',
      slug: map['slug']?.toString() ?? '',
      price: double.tryParse(
            map['price']?.toString() ?? '0',
          ) ??
          0,
      discountPrice: map['discount_price'] == null
          ? null
          : double.tryParse(
              map['discount_price'].toString(),
            ),
      category: map['category']?.toString() ?? 'General',
      productType:
          map['product_type']?.toString().toLowerCase() ?? 'physical',
      stockQuantity: int.tryParse(
            map['stock_quantity']?.toString() ?? '0',
          ) ??
          0,
      description: map['description']?.toString() ?? '',
      imageUrl: imageUrl,
      videoUrl: map['video_url']?.toString(),
      shareLink: map['share_link']?.toString(),
      isActive: isActive,
      viewsCount: int.tryParse(
            map['views_count']?.toString() ?? '0',
          ) ??
          0,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.tryParse(
              map['created_at'].toString(),
            ),
    );
  }
}

// ================================================================
//  MAIN STORE SCREEN
// ================================================================

class StoreScreen extends StatefulWidget {
  final bool isOwner;

  const StoreScreen({
    super.key,
    this.isOwner = true,
  });

  @override
  State<StoreScreen> createState() => _StoreScreenState();
}

class _StoreScreenState extends State<StoreScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  final ImagePicker _picker = ImagePicker();

  final List<Product> _products = [];

  String _selectedCategoryFilter = 'All Products';

  bool _isLoading = true;
  bool _isPublishing = false;
  bool _isUploadingStoreImage = false;
  bool _isUploadingCoverImage = false;
  bool _isFollowing = false;
  bool _isFollowLoading = false;

  String? _errorMessage;
  String? _storeId;
  String? _storeOwnerId;

  String _storeName = 'My Store';

  String? _storeImageUrl;
  String? _coverImageUrl;

  int _followersCount = 0;

  final List<String> _categories = [
    'All Products',
    'Phones & Tablets',
    'Laptops',
    'Accessories',
    'Fashion',
    'Beauty',
    'Home & Living',
    'Electronics',
    'Services',
    'General',
  ];

  @override
  void initState() {
    super.initState();
    _loadStoreAndProducts();
  }

  // ============================================================
  // LOAD STORE
  // ============================================================

  Future<void> _loadStoreAndProducts() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        throw Exception(
          'You must be logged in to view your store.',
        );
      }

      final storeResponse = await _supabase
          .from('stores')
          .select('''
            id,
            store_name,
            owner_id,
            store_image_url,
            cover_image_url,
            followers_count
          ''')
          .eq('owner_id', user.id)
          .order('id', ascending: false)
          .limit(1);

      if (storeResponse.isEmpty) {
        throw Exception(
          'You have not created a store yet. Create your store first.',
        );
      }

      final store =
          Map<String, dynamic>.from(storeResponse.first);

      _storeId = store['id']?.toString();

      _storeOwnerId =
          store['owner_id']?.toString();

      _storeName =
          store['store_name']?.toString() ?? 'My Store';

      _storeImageUrl =
          store['store_image_url']?.toString();

      _coverImageUrl =
          store['cover_image_url']?.toString();

      _followersCount =
          int.tryParse(
                store['followers_count']?.toString() ?? '0',
              ) ??
              0;

      await _loadProducts();

      if (!widget.isOwner) {
        await _checkFollowing();
      }

      if (!mounted) return;

      setState(() {
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    } finally {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  // ============================================================
  // LOAD PRODUCTS
  // ============================================================

  Future<void> _loadProducts() async {
    if (_storeId == null) return;

    final response = await _supabase
        .from('products')
        .select('''
          id,
          store_id,
          title,
          slug,
          price,
          discount_price,
          category,
          product_type,
          stock_quantity,
          description,
          media_urls,
          video_url,
          is_active,
          views_count,
          created_at,
          share_link
        ''')
        .eq('store_id', _storeId!)
        .order(
          'created_at',
          ascending: false,
        );

    final rows = response as List<dynamic>;

    final loadedProducts = rows
        .map(
          (item) => Product.fromMap(
            Map<String, dynamic>.from(item),
          ),
        )
        .where((product) => product.isActive)
        .toList();

    if (!mounted) return;

    setState(() {
      _products
        ..clear()
        ..addAll(loadedProducts);
    });
  }

  // ============================================================
  // UPLOAD IMAGE
  // ============================================================

  Future<String> _uploadImage(XFile file) async {
    if (_storeId == null) {
      throw Exception('Store ID is missing.');
    }

    final bytes = await file.readAsBytes();

    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'jpg';

    final path =
        'products/$_storeId/images/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await _supabase.storage
        .from('public-media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: _getImageContentType(extension),
            upsert: false,
          ),
        );

    return _supabase.storage
        .from('public-media')
        .getPublicUrl(path);
  }

  // ============================================================
  // UPLOAD STORE IMAGE
  // ============================================================

  Future<String> _uploadStoreImage(XFile file) async {
    if (_storeId == null) {
      throw Exception('Store ID is missing.');
    }

    final bytes = await file.readAsBytes();

    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'jpg';

    final path =
        'stores/$_storeId/profile/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await _supabase.storage
        .from('public-media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: _getImageContentType(extension),
            upsert: false,
          ),
        );

    return _supabase.storage
        .from('public-media')
        .getPublicUrl(path);
  }

  // ============================================================
  // UPLOAD COVER IMAGE
  // ============================================================

  Future<String> _uploadCoverImage(XFile file) async {
    if (_storeId == null) {
      throw Exception('Store ID is missing.');
    }

    final bytes = await file.readAsBytes();

    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'jpg';

    final path =
        'stores/$_storeId/cover/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await _supabase.storage
        .from('public-media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: _getImageContentType(extension),
            upsert: false,
          ),
        );

    return _supabase.storage
        .from('public-media')
        .getPublicUrl(path);
  }

  // ============================================================
  // PICK STORE IMAGE
  // ============================================================

  Future<void> _pickStoreImage() async {
    if (_storeId == null) return;

    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      if (mounted) {
        setState(() {
          _isUploadingStoreImage = true;
        });
      }

      final url = await _uploadStoreImage(image);

      await _supabase
          .from('stores')
          .update({
            'store_image_url': url,
          })
          .eq('id', _storeId!);

      if (!mounted) return;

      setState(() {
        _storeImageUrl = url;
      });

      _showMessage(
        'Store image updated successfully.',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Could not update store image: $e',
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isUploadingStoreImage = false;
      });
    }
  }

  // ============================================================
  // PICK COVER IMAGE
  // ============================================================

  Future<void> _pickCoverImage() async {
    if (_storeId == null) return;

    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image == null) return;

      if (mounted) {
        setState(() {
          _isUploadingCoverImage = true;
        });
      }

      final url = await _uploadCoverImage(image);

      await _supabase
          .from('stores')
          .update({
            'cover_image_url': url,
          })
          .eq('id', _storeId!);

      if (!mounted) return;

      setState(() {
        _coverImageUrl = url;
      });

      _showMessage(
        'Store cover image updated successfully.',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Could not update cover image: $e',
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isUploadingCoverImage = false;
      });
    }
  }

  String _getImageContentType(String extension) {
    switch (extension) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }

  // ============================================================
  // UPLOAD VIDEO
  // ============================================================

  Future<String> _uploadVideo(XFile file) async {
    if (_storeId == null) {
      throw Exception('Store ID is missing.');
    }

    final bytes = await file.readAsBytes();

    final extension = file.name.contains('.')
        ? file.name.split('.').last.toLowerCase()
        : 'mp4';

    final path =
        'products/$_storeId/videos/${DateTime.now().microsecondsSinceEpoch}.$extension';

    await _supabase.storage
        .from('public-media')
        .uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(
            contentType: _getVideoContentType(extension),
            upsert: false,
          ),
        );

    return _supabase.storage
        .from('public-media')
        .getPublicUrl(path);
  }

  String _getVideoContentType(String extension) {
    switch (extension) {
      case 'mov':
        return 'video/quicktime';
      case 'webm':
        return 'video/webm';
      case 'mkv':
        return 'video/x-matroska';
      case 'avi':
        return 'video/x-msvideo';
      default:
        return 'video/mp4';
    }
  }

  // ============================================================
  // CHECK FOLLOWING
  // ============================================================

  Future<void> _checkFollowing() async {
    final user = _supabase.auth.currentUser;

    if (user == null ||
        _storeId == null ||
        _storeOwnerId == null) {
      return;
    }

    if (user.id == _storeOwnerId) {
      return;
    }

    try {
      final response = await _supabase
          .from('store_followers')
          .select('id')
          .eq('store_id', _storeId!)
          .eq('user_id', user.id)
          .limit(1);

      if (!mounted) return;

      setState(() {
        _isFollowing = response.isNotEmpty;
      });
    } catch (_) {}
  }

  // ============================================================
  // FOLLOW / UNFOLLOW
  // ============================================================

  Future<void> _toggleFollow() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _showMessage(
        'Please log in to follow this store.',
      );
      return;
    }

    if (_storeId == null) return;

    if (_storeOwnerId == user.id) {
      _showMessage(
        'You cannot follow your own store.',
      );
      return;
    }

    if (_isFollowLoading) return;

    setState(() {
      _isFollowLoading = true;
    });

    try {
      if (_isFollowing) {
        await _supabase
            .from('store_followers')
            .delete()
            .eq('store_id', _storeId!)
            .eq('user_id', user.id);

        await _supabase
            .from('stores')
            .update({
              'followers_count':
                  _followersCount > 0
                      ? _followersCount - 1
                      : 0,
            })
            .eq('id', _storeId!);

        if (!mounted) return;

        setState(() {
          _isFollowing = false;

          if (_followersCount > 0) {
            _followersCount--;
          }
        });
      } else {
        await _supabase
            .from('store_followers')
            .insert({
              'store_id': _storeId,
              'user_id': user.id,
            });

        await _supabase
            .from('stores')
            .update({
              'followers_count':
                  _followersCount + 1,
            })
            .eq('id', _storeId!);

        if (!mounted) return;

        setState(() {
          _isFollowing = true;
          _followersCount++;
        });
      }
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Could not update follow status: $e',
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isFollowLoading = false;
      });
    }
  }

  // ============================================================
  // MESSAGE STORE (for customers)
  // ============================================================

  Future<void> _messageStore() async {
    final user = _supabase.auth.currentUser;

    if (user == null) {
      _showMessage(
        'Please log in to message this store.',
      );
      return;
    }

    if (_storeId == null ||
        _storeOwnerId == null) {
      _showMessage(
        'Store information is unavailable.',
      );
      return;
    }

    if (user.id == _storeOwnerId) {
      _showMessage(
        'You are the owner of this store.',
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StoreMessageScreen(
          storeId: _storeId!,
          storeName: _storeName,
          ownerId: _storeOwnerId!,
          storeImageUrl: _storeImageUrl,
        ),
      ),
    );
  }

  // ============================================================
  // SLUG
  // ============================================================

  String _createSlug(String title) {
    String slug = title
        .toLowerCase()
        .trim()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');

    if (slug.isEmpty) {
      slug = 'product';
    }

    return '$slug-${DateTime.now().microsecondsSinceEpoch}';
  }

  // ============================================================
  // DRAWER
  // ============================================================

  Widget _buildDrawer() {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            _buildDrawerHeader(),

            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  const SizedBox(height: 8),

                  // Dashboard (renamed from "My Store")
                  _drawerItem(
                    icon: Icons.dashboard_outlined,
                    title: 'Dashboard',
                    subtitle: 'Store overview',
                    onTap: () {
                      Navigator.pop(context);
                      // Already on the dashboard; just close drawer
                    },
                  ),

                  _drawerItem(
                    icon: Icons.inventory_2_outlined,
                    title: 'Products',
                    subtitle:
                        '${_products.length} products',
                    onTap: () {
                      Navigator.pop(context);

                      setState(() {
                        _selectedCategoryFilter =
                            'All Products';
                      });
                    },
                  ),

                  // Messages (for owner to see inbox)
                  if (widget.isOwner)
                    _drawerItem(
                      icon: Icons.chat_bubble_outline,
                      title: 'Messages',
                      subtitle: 'Customer conversations',
                      onTap: () {
                        Navigator.pop(context);
                        if (_storeId != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => StoreInboxScreen(
                                storeId: _storeId!,
                                storeName: _storeName,
                                storeImageUrl: _storeImageUrl,
                              ),
                            ),
                          );
                        }
                      },
                    ),

                  // ORDERS → OrderScreen
                  _drawerItem(
                    icon: Icons.receipt_long_outlined,
                    title: 'Orders',
                    subtitle: 'Manage store orders',
                    onTap: () {
                      Navigator.pop(context);
                      if (_storeId != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => OrderScreen(storeId: _storeId!),
                          ),
                        );
                      }
                    },
                  ),

                  // NEW: Analytics
                  _drawerItem(
                    icon: Icons.analytics_outlined,
                    title: 'Analytics',
                    subtitle: 'Store performance',
                    onTap: () {
                      Navigator.pop(context);
                      if (_storeId != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StoreAnalyticsScreen(storeId: _storeId!),
                          ),
                        );
                      }
                    },
                  ),

                  const Divider(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 6,
                    ),
                    child: Text(
                      'STORE MANAGEMENT',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context)
                            .colorScheme
                            .primary,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),

                  _drawerItem(
                    icon: Icons.add_box_outlined,
                    title: 'Post Product',
                    subtitle: 'Add a new product',
                    onTap: () {
                      Navigator.pop(context);
                      _showAddProductDialog();
                    },
                  ),

                  _drawerItem(
                    icon: Icons.category_outlined,
                    title: 'Categories',
                    subtitle: 'Browse product categories',
                    onTap: () {
                      Navigator.pop(context);

                      _showCategoriesDialog();
                    },
                  ),

                  // EDIT STORE → EditStoreScreen (store profile)
                  if (widget.isOwner)
                    _drawerItem(
                      icon: Icons.edit_outlined,
                      title: 'Edit Store',
                      subtitle: 'Update store information',
                      onTap: () {
                        Navigator.pop(context);
                        if (_storeId != null) {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => EditStoreScreen(storeId: _storeId!),
                            ),
                          );
                        }
                      },
                    ),

                  const Divider(height: 24),

                  // STORE SETTINGS → StoreSettingsScreen
                  _drawerItem(
                    icon: Icons.settings_outlined,
                    title: 'Store Settings',
                    subtitle: 'Manage store preferences',
                    onTap: () {
                      Navigator.pop(context);
                      if (_storeId != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => StoreSettingsScreen(storeId: _storeId!),
                          ),
                        );
                      }
                    },
                  ),

                  // HELP & SUPPORT → HelpSupportScreen
                  _drawerItem(
                    icon: Icons.help_outline,
                    title: 'Help & Support',
                    subtitle: 'Get help with your store',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const HelpSupportScreen(),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerHeader() {
    final name = _storeName.trim();

    final initials = name.isEmpty
        ? 'S'
        : name.substring(0, 1).toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        12,
        18,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primaryContainer,
      ),
      child: Column(
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: widget.isOwner
                    ? _pickStoreImage
                    : null,
                child: Stack(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor:
                          Theme.of(context)
                              .colorScheme
                              .primary,
                      backgroundImage:
                          _storeImageUrl != null &&
                                  _storeImageUrl!
                                      .isNotEmpty
                              ? NetworkImage(
                                  _storeImageUrl!,
                                )
                              : null,
                      child:
                          _storeImageUrl == null ||
                                  _storeImageUrl!
                                      .isEmpty
                              ? Text(
                                  initials,
                                  style:
                                      const TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight:
                                        FontWeight.bold,
                                  ),
                                )
                              : null,
                    ),
                    if (widget.isOwner)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 23,
                          height: 23,
                          decoration:
                              BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color:
                                  Theme.of(context)
                                      .colorScheme
                                      .primaryContainer,
                              width: 2,
                            ),
                          ),
                          child:
                              const Icon(
                            Icons.camera_alt,
                            color: Colors.white,
                            size: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty
                          ? 'My Store'
                          : name,
                      maxLines: 1,
                      overflow:
                          TextOverflow.ellipsis,
                      style:
                          const TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Row(
                      children: [
                        Icon(
                          Icons.verified,
                          size: 15,
                          color: Colors.blue,
                        ),
                        SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            'Verified Store',
                            overflow:
                                TextOverflow.ellipsis,
                            style:
                                TextStyle(
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '$_followersCount followers',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

              IconButton(
                tooltip: 'Close',
                onPressed: () {
                  Navigator.pop(context);
                },
                icon:
                    const Icon(Icons.close),
              ),
            ],
          ),

          if (widget.isOwner) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _pickStoreImage,
                icon:
                    const Icon(Icons.photo_camera_outlined),
                label: Text(
                  _isUploadingStoreImage
                      ? 'Uploading...'
                      : 'Change Store Image',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _drawerItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 2,
      ),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: Theme.of(context)
              .colorScheme
              .primary
              .withOpacity(.08),
          borderRadius:
              BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: Theme.of(context)
              .colorScheme
              .primary,
        ),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        maxLines: 1,
        overflow:
            TextOverflow.ellipsis,
      ),
      trailing: const Icon(
        Icons.chevron_right,
        size: 20,
      ),
      onTap: onTap,
    );
  }

  // ============================================================
  // CATEGORY DIALOG
  // ============================================================

  void _showCategoriesDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Categories'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: _categories.length - 1,
              itemBuilder: (_, index) {
                final category =
                    _categories[index + 1];

                return ListTile(
                  leading: const Icon(
                    Icons.category_outlined,
                  ),
                  title: Text(category),
                  onTap: () {
                    Navigator.pop(
                      dialogContext,
                    );

                    setState(() {
                      _selectedCategoryFilter =
                          category;
                    });
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // ADD PRODUCT
  // ============================================================

  void _showAddProductDialog() {
    if (_storeId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Store information is not available yet.',
          ),
        ),
      );
      return;
    }

    final titleController =
        TextEditingController();
    final priceController =
        TextEditingController();
    final discountController =
        TextEditingController();
    final stockController =
        TextEditingController(text: '1');
    final descriptionController =
        TextEditingController();

    String selectedCategory =
        'Phones & Tablets';
    String selectedType = 'physical';

    XFile? selectedImage;
    XFile? selectedVideo;
    Uint8List? imagePreview;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor:
          Theme.of(context).colorScheme.surface,
      shape:
          const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder:
              (context, setModalState) {
            final mediaQuery =
                MediaQuery.of(context);

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom:
                    mediaQuery.viewInsets.bottom +
                        20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Post New Product',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              Navigator.pop(
                            sheetContext,
                          ),
                          icon:
                              const Icon(
                            Icons.close,
                          ),
                        ),
                      ],
                    ),

                    const Text(
                      'Add your product photo, video, price and details.',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    Container(
                      width:
                          double.infinity,
                      height: 210,
                      decoration:
                          BoxDecoration(
                        color: Theme.of(
                          context,
                        )
                            .colorScheme
                            .surfaceContainerHighest,
                        borderRadius:
                            BorderRadius
                                .circular(18),
                      ),
                      clipBehavior:
                          Clip.antiAlias,
                      child: imagePreview != null
                          ? Image.memory(
                              imagePreview!,
                              fit: BoxFit.cover,
                            )
                          : const Column(
                              mainAxisAlignment:
                                  MainAxisAlignment
                                      .center,
                              children: [
                                Icon(
                                  Icons
                                      .add_photo_alternate_outlined,
                                  size: 55,
                                  color:
                                      Colors.grey,
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                Text(
                                  'Product photo',
                                  style:
                                      TextStyle(
                                    color:
                                        Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                    ),

                    const SizedBox(
                      height: 12,
                    ),

                    SizedBox(
                      width:
                          double.infinity,
                      child:
                          OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            final image =
                                await _picker
                                    .pickImage(
                              source:
                                  ImageSource.gallery,
                              imageQuality: 85,
                            );

                            if (image == null) {
                              return;
                            }

                            final bytes =
                                await image
                                    .readAsBytes();

                            setModalState(() {
                              selectedImage =
                                  image;
                              imagePreview =
                                  bytes;
                            });
                          } catch (e) {
                            if (!mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(
                              this.context,
                            ).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Could not select image: $e',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(
                          Icons
                              .photo_library_outlined,
                        ),
                        label: Text(
                          selectedImage == null
                              ? 'Choose Product Photo'
                              : 'Change Product Photo',
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    SizedBox(
                      width:
                          double.infinity,
                      child:
                          OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            final video =
                                await _picker
                                    .pickVideo(
                              source:
                                  ImageSource.gallery,
                            );

                            if (video == null) {
                              return;
                            }

                            setModalState(() {
                              selectedVideo =
                                  video;
                            });
                          } catch (e) {
                            if (!mounted) {
                              return;
                            }

                            ScaffoldMessenger.of(
                              this.context,
                            ).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Could not select video: $e',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(
                          Icons
                              .video_library_outlined,
                        ),
                        label: Text(
                          selectedVideo == null
                              ? 'Add Product Video (Optional)'
                              : 'Video Selected ✓',
                        ),
                      ),
                    ),

                    const SizedBox(
                      height: 20,
                    ),

                    TextField(
                      controller:
                          titleController,
                      textCapitalization:
                          TextCapitalization.words,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Product Name *',
                        hintText:
                            'e.g. iPhone 15 Pro Max',
                        prefixIcon:
                            Icon(
                          Icons
                              .shopping_bag_outlined,
                        ),
                        border:
                            OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    const Text(
                      'Product Type',
                      style: TextStyle(
                        fontWeight:
                            FontWeight.w600,
                      ),
                    ),

                    const SizedBox(
                      height: 8,
                    ),

                    Wrap(
                      spacing: 8,
                      children: [
                        _buildTypeChip(
                          value:
                              'physical',
                          label:
                              'Physical',
                          selectedType:
                              selectedType,
                          onSelected: () {
                            setModalState(() {
                              selectedType =
                                  'physical';
                            });
                          },
                        ),
                        _buildTypeChip(
                          value:
                              'digital',
                          label:
                              'Digital',
                          selectedType:
                              selectedType,
                          onSelected: () {
                            setModalState(() {
                              selectedType =
                                  'digital';
                            });
                          },
                        ),
                        _buildTypeChip(
                          value:
                              'service',
                          label:
                              'Service',
                          selectedType:
                              selectedType,
                          onSelected: () {
                            setModalState(() {
                              selectedType =
                                  'service';
                            });
                          },
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    DropdownButtonFormField<
                        String>(
                      value:
                          selectedCategory,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Category',
                        prefixIcon:
                            Icon(
                          Icons
                              .category_outlined,
                        ),
                        border:
                            OutlineInputBorder(),
                      ),
                      items: _categories
                          .where(
                            (c) =>
                                c !=
                                'All Products',
                          )
                          .map(
                            (category) =>
                                DropdownMenuItem(
                              value:
                                  category,
                              child:
                                  Text(
                                category,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged:
                          (value) {
                        if (value ==
                            null) {
                          return;
                        }

                        setModalState(() {
                          selectedCategory =
                              value;
                        });
                      },
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child:
                              TextField(
                            controller:
                                priceController,
                            keyboardType:
                                const TextInputType
                                    .numberWithOptions(
                              decimal:
                                  true,
                            ),
                            decoration:
                                const InputDecoration(
                              labelText:
                                  'Price ₦ *',
                              prefixText:
                                  '₦ ',
                              border:
                                  OutlineInputBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(
                            width: 10),
                        Expanded(
                          child:
                              TextField(
                            controller:
                                discountController,
                            keyboardType:
                                const TextInputType
                                    .numberWithOptions(
                              decimal:
                                  true,
                            ),
                            decoration:
                                const InputDecoration(
                              labelText:
                                  'Discount Price',
                              prefixText:
                                  '₦ ',
                              border:
                                  OutlineInputBorder(),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    TextField(
                      controller:
                          stockController,
                      keyboardType:
                          TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter
                            .digitsOnly,
                      ],
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Stock Quantity',
                        prefixIcon:
                            Icon(
                          Icons
                              .inventory_2_outlined,
                        ),
                        border:
                            OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(
                      height: 14,
                    ),

                    TextField(
                      controller:
                          descriptionController,
                      maxLines: 5,
                      decoration:
                          const InputDecoration(
                        labelText:
                            'Product Description',
                        hintText:
                            'Describe the product, features and specifications...',
                        prefixIcon:
                            Icon(
                          Icons
                              .description_outlined,
                        ),
                        border:
                            OutlineInputBorder(),
                      ),
                    ),

                    const SizedBox(
                      height: 24,
                    ),

                    SizedBox(
                      width:
                          double.infinity,
                      height: 52,
                      child:
                          ElevatedButton.icon(
                        onPressed:
                            _isPublishing
                                ? null
                                : () async {
                                    final title =
                                        titleController
                                            .text
                                            .trim();

                                    final price =
                                        double.tryParse(
                                      priceController
                                          .text
                                          .trim(),
                                    );

                                    final discountText =
                                        discountController
                                            .text
                                            .trim();

                                    final discount =
                                        discountText
                                                .isEmpty
                                            ? null
                                            : double.tryParse(
                                                discountText,
                                              );

                                    final stock =
                                        int.tryParse(
                                          stockController
                                              .text
                                              .trim(),
                                        ) ??
                                        0;

                                    if (title
                                        .isEmpty) {
                                      _showMessage(
                                        'Enter a product name.',
                                      );
                                      return;
                                    }

                                    if (price ==
                                            null ||
                                        price <=
                                            0) {
                                      _showMessage(
                                        'Enter a valid product price.',
                                      );
                                      return;
                                    }

                                    if (discount !=
                                            null &&
                                        (discount <
                                                0 ||
                                            discount >=
                                                price)) {
                                      _showMessage(
                                        'Discount price must be less than the original price.',
                                      );
                                      return;
                                    }

                                    if (stock <
                                        0) {
                                      _showMessage(
                                        'Stock quantity cannot be negative.',
                                      );
                                      return;
                                    }

                                    if (selectedImage ==
                                        null) {
                                      _showMessage(
                                        'Please select a product photo.',
                                      );
                                      return;
                                    }

                                    Navigator.pop(
                                      sheetContext,
                                    );

                                    await _publishProduct(
                                      title:
                                          title,
                                      price:
                                          price,
                                      discountPrice:
                                          discount,
                                      stock:
                                          stock,
                                      category:
                                          selectedCategory,
                                      productType:
                                          selectedType,
                                      description:
                                          descriptionController
                                              .text
                                              .trim(),
                                      image:
                                          selectedImage,
                                      video:
                                          selectedVideo,
                                    );
                                  },
                        icon: _isPublishing
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth:
                                      2,
                                  color:
                                      Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons.publish,
                              ),
                        label: Text(
                          _isPublishing
                              ? 'Publishing...'
                              : 'Publish Product',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      titleController.dispose();
      priceController.dispose();
      discountController.dispose();
      stockController.dispose();
      descriptionController.dispose();
    });
  }

  Widget _buildTypeChip({
    required String value,
    required String label,
    required String selectedType,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selectedType == value,
      onSelected: (_) => onSelected(),
    );
  }

  // ============================================================
  // PUBLISH
  // ============================================================

  Future<void> _publishProduct({
    required String title,
    required double price,
    required double? discountPrice,
    required int stock,
    required String category,
    required String productType,
    required String description,
    required XFile? image,
    required XFile? video,
  }) async {
    if (_storeId == null) return;

    try {
      if (mounted) {
        setState(() {
          _isPublishing = true;
        });
      }

      String? imageUrl;
      String? videoUrl;

      if (image != null) {
        imageUrl = await _uploadImage(image);
      }

      if (video != null) {
        videoUrl = await _uploadVideo(video);
      }

      final slug = _createSlug(title);

      final shareLink =
          'https://harvestmarket.app/product/$slug';

      final insertData = <String, dynamic>{
        'store_id': _storeId,
        'title': title,
        'slug': slug,
        'price': price,
        'discount_price': discountPrice,
        'category': category,
        'product_type':
            productType.toLowerCase(),
        'stock_quantity': stock,
        'description': description,
        'media_urls': imageUrl == null
            ? <String>[]
            : <String>[imageUrl],
        'video_url': videoUrl,
        'is_active': true,
        'views_count': 0,
        'share_link': shareLink,
      };

      final response = await _supabase
          .from('products')
          .insert(insertData)
          .select()
          .single();

      final product = Product.fromMap(
        Map<String, dynamic>.from(response),
      );

      if (!mounted) return;

      setState(() {
        _products.insert(0, product);
      });

      _showMessage(
        'Product published successfully.',
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration:
              const Duration(seconds: 6),
          content: Text(
            'Could not publish product:\n$e',
          ),
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _isPublishing = false;
      });
    }
  }

  // ============================================================
  // DELETE
  // ============================================================

  Future<void> _deleteProduct(
    Product product,
  ) async {
    final confirm =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title:
              const Text('Delete Product?'),
          content: Text(
            'Are you sure you want to delete "${product.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                context,
                false,
              ),
              child:
                  const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(
                context,
                true,
              ),
              child:
                  const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await _supabase
          .from('products')
          .delete()
          .eq('id', product.id);

      if (!mounted) return;

      setState(() {
        _products.removeWhere(
          (item) =>
              item.id == product.id,
        );
      });

      _showMessage(
        'Product deleted.',
      );
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        'Could not delete product: $e',
      );
    }
  }

  // ============================================================
  // COPY LINK
  // ============================================================

  void _copyLink(Product product) {
    final link = product.shareLink ??
        'https://harvestmarket.app/product/${product.slug}';

    Clipboard.setData(
      ClipboardData(text: link),
    );

    _showMessage(
      'Unique product link copied.',
    );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // ============================================================
  // FILTER
  // ============================================================

  List<Product> get _filteredProducts {
    if (_selectedCategoryFilter ==
        'All Products') {
      return _products;
    }

    return _products
        .where(
          (product) =>
              product.category ==
              _selectedCategoryFilter,
        )
        .toList();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(),

      appBar: AppBar(
        title: Text(
          widget.isOwner
              ? 'Dashboard'
              : 'Store',
        ),
        actions: [
          IconButton(
            onPressed:
                _loadStoreAndProducts,
            icon:
                const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),

      body: _isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : _errorMessage != null
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh:
                      _loadStoreAndProducts,
                  child:
                      SingleChildScrollView(
                    physics:
                        const AlwaysScrollableScrollPhysics(),
                    child:
                        Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        _buildStoreHeader(),
                        _buildCategoryFilters(),
                        _buildProductSection(),
                      ],
                    ),
                  ),
                ),

      floatingActionButton:
          widget.isOwner
              ? FloatingActionButton.extended(
                  onPressed:
                      _showAddProductDialog,
                  icon:
                      const Icon(Icons.add),
                  label:
                      const Text(
                    'Post Product',
                  ),
                )
              : null,
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.redAccent,
            ),
            const SizedBox(
                height: 16),
            Text(
              _errorMessage ??
                  'Something went wrong.',
              textAlign:
                  TextAlign.center,
            ),
            const SizedBox(
                height: 20),
            FilledButton.icon(
              onPressed:
                  _loadStoreAndProducts,
              icon:
                  const Icon(Icons.refresh),
              label:
                  const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // STORE HEADER
  // ============================================================

  Widget _buildStoreHeader() {
    final trimmed =
        _storeName.trim();

    final initials = trimmed.isEmpty
        ? 'S'
        : trimmed
            .substring(0, 1)
            .toUpperCase();

    return Column(
      children: [
        // --------------------------------------------------------
        // COVER
        // --------------------------------------------------------

        SizedBox(
          width: double.infinity,
          height: 190,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (_coverImageUrl != null &&
                  _coverImageUrl!.isNotEmpty)
                Image.network(
                  _coverImageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder:
                      (
                    context,
                    error,
                    stackTrace,
                  ) {
                    return Container(
                      decoration:
                          BoxDecoration(
                        gradient:
                            LinearGradient(
                          colors: [
                            Theme.of(context)
                                .colorScheme
                                .primary,
                            Theme.of(context)
                                .colorScheme
                                .primaryContainer,
                          ],
                          begin:
                              Alignment.topLeft,
                          end:
                              Alignment.bottomRight,
                        ),
                      ),
                    );
                  },
                )
              else
                Container(
                  decoration:
                      BoxDecoration(
                    gradient:
                        LinearGradient(
                      colors: [
                        Theme.of(context)
                            .colorScheme
                            .primary,
                        Theme.of(context)
                            .colorScheme
                            .primaryContainer,
                      ],
                      begin:
                          Alignment.topLeft,
                      end:
                          Alignment.bottomRight,
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.storefront,
                      size: 65,
                      color: Colors.white24,
                    ),
                  ),
                ),

              Container(
                decoration:
                    const BoxDecoration(
                  gradient:
                      LinearGradient(
                    colors: [
                      Colors.black54,
                      Colors.transparent,
                      Colors.black54,
                    ],
                    begin:
                        Alignment.topCenter,
                    end:
                        Alignment.bottomCenter,
                  ),
                ),
              ),

              if (widget.isOwner)
                Positioned(
                  right: 14,
                  top: 14,
                  child: FilledButton.icon(
                    style:
                        FilledButton.styleFrom(
                      backgroundColor:
                          Colors.black54,
                      foregroundColor:
                          Colors.white,
                    ),
                    onPressed:
                        _isUploadingCoverImage
                            ? null
                            : _pickCoverImage,
                    icon:
                        _isUploadingCoverImage
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color:
                                      Colors.white,
                                ),
                              )
                            : const Icon(
                                Icons
                                    .camera_alt_outlined,
                                size: 17,
                              ),
                    label: Text(
                      _isUploadingCoverImage
                          ? 'Uploading...'
                          : 'Change Cover',
                    ),
                  ),
                ),
            ],
          ),
        ),

        // --------------------------------------------------------
        // STORE INFORMATION
        // --------------------------------------------------------

        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.fromLTRB(
            18,
            0,
            18,
            18,
          ),
          color:
              Theme.of(context)
                  .colorScheme
                  .surface,
          child: Column(
            children: [
              Transform.translate(
                offset:
                    const Offset(0, -42),
                child: Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.end,
                  children: [
                    GestureDetector(
                      onTap: widget.isOwner
                          ? _pickStoreImage
                          : null,
                      child: Stack(
                        children: [
                          Container(
                            padding:
                                const EdgeInsets.all(
                              4,
                            ),
                            decoration:
                                BoxDecoration(
                              color:
                                  Theme.of(context)
                                      .colorScheme
                                      .surface,
                              shape:
                                  BoxShape.circle,
                            ),
                            child:
                                CircleAvatar(
                              radius: 45,
                              backgroundColor:
                                  Theme.of(context)
                                      .colorScheme
                                      .primary,
                              backgroundImage:
                                  _storeImageUrl !=
                                              null &&
                                          _storeImageUrl!
                                              .isNotEmpty
                                      ? NetworkImage(
                                          _storeImageUrl!,
                                        )
                                      : null,
                              child: _storeImageUrl ==
                                          null ||
                                      _storeImageUrl!
                                          .isEmpty
                                  ? Text(
                                      initials,
                                      style:
                                          const TextStyle(
                                        color:
                                            Colors.white,
                                        fontSize:
                                            30,
                                        fontWeight:
                                            FontWeight.bold,
                                      ),
                                    )
                                  : null,
                            ),
                          ),

                          if (widget.isOwner)
                            Positioned(
                              right: 2,
                              bottom: 4,
                              child:
                                  Container(
                                width: 29,
                                height: 29,
                                decoration:
                                    BoxDecoration(
                                  color:
                                      Theme.of(
                                    context,
                                  )
                                          .colorScheme
                                          .primary,
                                  shape:
                                      BoxShape.circle,
                                  border:
                                      Border.all(
                                    color:
                                        Theme.of(
                                      context,
                                    )
                                            .colorScheme
                                            .surface,
                                    width: 2,
                                  ),
                                ),
                                child:
                                    const Icon(
                                  Icons.camera_alt,
                                  color:
                                      Colors.white,
                                  size: 14,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(
                        width: 14),

                    Expanded(
                      child: Padding(
                        padding:
                            const EdgeInsets
                                .only(
                          bottom: 5,
                        ),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                          children: [
                            Text(
                              _storeName,
                              maxLines: 1,
                              overflow:
                                  TextOverflow
                                      .ellipsis,
                              style:
                                  const TextStyle(
                                fontSize: 19,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),

                            const SizedBox(
                                height: 5),

                            Row(
                              children: [
                                const Icon(
                                  Icons.verified,
                                  size: 15,
                                  color:
                                      Colors.blue,
                                ),
                                const SizedBox(
                                    width: 4),
                                const Text(
                                  'Verified Store',
                                  style:
                                      TextStyle(
                                    fontSize:
                                        12,
                                  ),
                                ),
                                const SizedBox(
                                    width: 8),
                                const Icon(
                                  Icons.star,
                                  size: 15,
                                  color:
                                      Colors.amber,
                                ),
                                const SizedBox(
                                    width: 3),
                                const Text(
                                  '4.8',
                                  style:
                                      TextStyle(
                                    fontSize:
                                        12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Transform.translate(
                offset:
                    const Offset(0, -30),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                      children: [
                        _buildStoreStat(
                          value:
                              '${_products.length}',
                          label:
                              'Products',
                        ),
                        _buildStatDivider(),
                        _buildStoreStat(
                          value:
                              '$_followersCount',
                          label:
                              'Followers',
                        ),
                        _buildStatDivider(),
                        _buildStoreStat(
                          value:
                              '${_products.fold<int>(0, (sum, p) => sum + p.viewsCount)}',
                          label:
                              'Views',
                        ),
                      ],
                    ),

                    const SizedBox(
                        height: 16),

                    if (!widget.isOwner)
                      Row(
                        children: [
                          Expanded(
                            child:
                                FilledButton.icon(
                              onPressed:
                                  _isFollowLoading
                                      ? null
                                      : _toggleFollow,
                              icon:
                                  _isFollowLoading
                                      ? const SizedBox(
                                          width:
                                              17,
                                          height:
                                              17,
                                          child:
                                              CircularProgressIndicator(
                                            strokeWidth:
                                                2,
                                          ),
                                        )
                                      : Icon(
                                          _isFollowing
                                              ? Icons
                                                  .check
                                              : Icons
                                                  .person_add_outlined,
                                        ),
                              label:
                                  Text(
                                _isFollowing
                                    ? 'Following'
                                    : 'Follow Store',
                              ),
                            ),
                          ),

                          const SizedBox(
                              width: 10),

                          Expanded(
                            child:
                                OutlinedButton.icon(
                              onPressed:
                                  _messageStore,
                              icon:
                                  const Icon(
                                Icons
                                    .chat_bubble_outline,
                              ),
                              label:
                                  const Text(
                                'Message Store',
                              ),
                            ),
                          ),
                        ],
                      ),

                    if (widget.isOwner)
                      Row(
                        children: [
                          Expanded(
                            child:
                                OutlinedButton.icon(
                              onPressed:
                                  _pickStoreImage,
                              icon:
                                  const Icon(
                                Icons
                                    .camera_alt_outlined,
                              ),
                              label:
                                  const Text(
                                'Store Image',
                              ),
                            ),
                          ),

                          const SizedBox(
                              width: 10),

                          Expanded(
                            child:
                                OutlinedButton.icon(
                              onPressed:
                                  _pickCoverImage,
                              icon:
                                  const Icon(
                                Icons
                                    .panorama_outlined,
                              ),
                              label:
                                  const Text(
                                'Cover Image',
                              ),
                            ),
                          ),
                        ],
                      ),

                    if (widget.isOwner)
                      Padding(
                        padding:
                            const EdgeInsets
                                .only(
                          top: 10,
                        ),
                        child:
                            SizedBox(
                          width:
                              double.infinity,
                          child:
                              OutlinedButton.icon(
                            onPressed: () {
                              if (_storeId != null) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditStoreScreen(storeId: _storeId!),
                                  ),
                                );
                              }
                            },
                            icon:
                                const Icon(
                              Icons
                                  .edit_outlined,
                            ),
                            label:
                                const Text(
                              'Edit Store',
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStoreStat({
    required String value,
    required String label,
  }) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 17,
              fontWeight:
                  FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 32,
      color: Colors.grey.withOpacity(.25),
    );
  }

  // ============================================================
  // FILTERS
  // ============================================================

  Widget _buildCategoryFilters() {
    return Padding(
      padding:
          const EdgeInsets.symmetric(
        vertical: 12,
        horizontal: 16,
      ),
      child:
          SingleChildScrollView(
        scrollDirection:
            Axis.horizontal,
        child: Row(
          children:
              _categories.map(
            (category) {
              final selected =
                  _selectedCategoryFilter ==
                      category;

              return Padding(
                padding:
                    const EdgeInsets.only(
                  right: 8,
                ),
                child: FilterChip(
                  selected: selected,
                  label:
                      Text(category),
                  onSelected: (_) {
                    setState(() {
                      _selectedCategoryFilter =
                          category;
                    });
                  },
                ),
              );
            },
          ).toList(),
        ),
      ),
    );
  }

  // ============================================================
  // PRODUCT SECTION
  // ============================================================

  Widget _buildProductSection() {
    final products =
        _filteredProducts;

    if (products.isEmpty) {
      return Center(
        child: Padding(
          padding:
              const EdgeInsets.all(50),
          child: Column(
            children: [
              const Icon(
                Icons
                    .inventory_2_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(
                  height: 12),
              const Text(
                'No products available.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 15,
                ),
              ),
              if (widget.isOwner) ...[
                const SizedBox(
                    height: 8),
                const Text(
                  'Tap "Post Product" to add your first product.',
                  textAlign:
                      TextAlign.center,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      padding:
          const EdgeInsets.all(16),
      gridDelegate:
          const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 230,
        childAspectRatio: 0.58,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: products.length,
      itemBuilder:
          (context, index) {
        return _buildProductCard(
          products[index],
        );
      },
    );
  }

  // ============================================================
  // PRODUCT CARD
  // ============================================================

  Widget _buildProductCard(
    Product product,
  ) {
    final hasImage =
        product.imageUrl != null &&
            product.imageUrl!.isNotEmpty;

    final hasVideo =
        product.videoUrl != null &&
            product.videoUrl!.isNotEmpty;

    return Card(
      clipBehavior:
          Clip.antiAlias,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape:
          RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(16),
      ),
      child:
          Column(
        mainAxisSize:
            MainAxisSize.min,
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 155,
            width:
                double.infinity,
            child:
                GestureDetector(
              onTap: () {
                _openProduct(
                  product,
                );
              },
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: Theme.of(
                      context,
                    )
                        .colorScheme
                        .surfaceContainerHighest,
                    child: hasImage
                        ? Image.network(
                            product
                                .imageUrl!,
                            fit:
                                BoxFit.cover,
                            errorBuilder:
                                (
                              context,
                              error,
                              stackTrace,
                            ) {
                              return const Center(
                                child:
                                    Icon(
                                  Icons
                                      .broken_image_outlined,
                                  size: 45,
                                  color:
                                      Colors.grey,
                                ),
                              );
                            },
                          )
                        : const Center(
                            child: Icon(
                              Icons
                                  .image_outlined,
                              size: 45,
                              color:
                                  Colors.grey,
                            ),
                          ),
                  ),

                  if (hasVideo)
                    Positioned(
                      top: 8,
                      right: 8,
                      child:
                          Container(
                        padding:
                            const EdgeInsets
                                .all(6),
                        decoration:
                            const BoxDecoration(
                          color:
                              Colors.black54,
                          shape:
                              BoxShape
                                  .circle,
                        ),
                        child:
                            const Icon(
                          Icons.play_arrow,
                          color:
                              Colors.white,
                          size: 18,
                        ),
                      ),
                    ),

                  Positioned(
                    left: 8,
                    bottom: 8,
                    child:
                        Container(
                      padding:
                          const EdgeInsets
                              .symmetric(
                        horizontal: 8,
                        vertical: 5,
                      ),
                      decoration:
                          BoxDecoration(
                        color: product
                                    .stockQuantity >
                                0
                            ? Colors
                                .green
                                .withOpacity(
                                    .85)
                            : Colors
                                .red
                                .withOpacity(
                                    .85),
                        borderRadius:
                            BorderRadius
                                .circular(
                          20,
                        ),
                      ),
                      child:
                          Text(
                        product.stockQuantity >
                                0
                            ? 'In Stock'
                            : 'Out of Stock',
                        style:
                            const TextStyle(
                          color:
                              Colors.white,
                          fontSize:
                              10,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding:
                const EdgeInsets
                    .all(9),
            child:
                Column(
              mainAxisSize:
                  MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight
                            .bold,
                    fontSize: 13,
                  ),
                ),

                const SizedBox(
                    height: 4),

                Text(
                  '₦${product.price.toStringAsFixed(2)}',
                  maxLines: 1,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      TextStyle(
                    color: Theme.of(
                      context,
                    )
                        .colorScheme
                        .primary,
                    fontWeight:
                        FontWeight
                            .bold,
                    fontSize: 14,
                  ),
                ),

                if (product
                        .discountPrice !=
                    null)
                  Padding(
                    padding:
                        const EdgeInsets
                            .only(
                      top: 2,
                    ),
                    child:
                        Text(
                      '₦${product.discountPrice!.toStringAsFixed(2)}',
                      maxLines:
                          1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      style:
                          const TextStyle(
                        fontSize:
                            11,
                        color:
                            Colors.green,
                      ),
                    ),
                  ),

                const SizedBox(
                    height: 4),

                Text(
                  '${product.stockQuantity} available',
                  maxLines: 1,
                  overflow:
                      TextOverflow
                          .ellipsis,
                  style:
                      const TextStyle(
                    fontSize: 10,
                    color:
                        Colors.grey,
                  ),
                ),

                const SizedBox(
                    height: 6),

                if (widget.isOwner)
                  SizedBox(
                    width:
                        double.infinity,
                    height: 34,
                    child:
                        OutlinedButton.icon(
                      style:
                          OutlinedButton
                              .styleFrom(
                        padding:
                            EdgeInsets
                                .zero,
                        minimumSize:
                            const Size(
                          0,
                          34,
                        ),
                      ),
                      onPressed: () =>
                          _copyLink(
                        product,
                      ),
                      icon:
                          const Icon(
                        Icons.link,
                        size: 14,
                      ),
                      label:
                          const Text(
                        'Share Link',
                        style:
                            TextStyle(
                          fontSize:
                              10,
                        ),
                      ),
                    ),
                  ),

                if (widget.isOwner)
                  SizedBox(
                    height: 34,
                    child:
                        Align(
                      alignment:
                          Alignment
                              .centerRight,
                      child:
                          IconButton(
                        padding:
                            EdgeInsets
                                .zero,
                        constraints:
                            const BoxConstraints(),
                        tooltip:
                            'Delete Product',
                        icon:
                            const Icon(
                          Icons
                              .delete_outline,
                          color:
                              Colors.red,
                          size: 20,
                        ),
                        onPressed: () =>
                            _deleteProduct(
                          product,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // OPEN PRODUCT
  // ============================================================

  void _openProduct(
    Product product,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            ProductDetailsScreen(
          product: product,
        ),
      ),
    );
  }
}

// ================================================================
// STORE MESSAGE SCREEN (individual chat)
// ================================================================

class StoreMessageScreen
    extends StatefulWidget {
  final String storeId;
  final String storeName;
  final String ownerId;
  final String? storeImageUrl;

  const StoreMessageScreen({
    super.key,
    required this.storeId,
    required this.storeName,
    required this.ownerId,
    this.storeImageUrl,
  });

  @override
  State<StoreMessageScreen>
      createState() =>
          _StoreMessageScreenState();
}

class _StoreMessageScreenState
    extends State<StoreMessageScreen> {
  final SupabaseClient _supabase =
      Supabase.instance.client;

  final TextEditingController
      _messageController =
      TextEditingController();

  final ScrollController
      _scrollController =
      ScrollController();

  List<Map<String, dynamic>>
      _messages = [];

  bool _loading = true;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages() async {
    final user =
        _supabase.auth.currentUser;

    if (user == null) return;

    try {
      final response =
          await _supabase
              .from('store_messages')
              .select('''
                id,
                store_id,
                sender_id,
                receiver_id,
                message,
                created_at
              ''')
              .eq(
                'store_id',
                widget.storeId,
              )
              .or(
                'and(sender_id.eq.${user.id},receiver_id.eq.${widget.ownerId}),and(sender_id.eq.${widget.ownerId},receiver_id.eq.${user.id})',
              )
              .order(
                'created_at',
                ascending: true,
              );

      if (!mounted) return;

      setState(() {
        _messages =
            List<Map<String, dynamic>>.from(
          response,
        );
        _loading = false;
      });

      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Could not load messages: $e',
          ),
        ),
      );
    }
  }

  Future<void> _sendMessage() async {
    final user =
        _supabase.auth.currentUser;

    if (user == null) {
      return;
    }

    final text =
        _messageController.text.trim();

    if (text.isEmpty) return;

    setState(() {
      _sending = true;
    });

    try {
      final response =
          await _supabase
              .from('store_messages')
              .insert({
        'store_id': widget.storeId,
        'sender_id': user.id,
        'receiver_id': widget.ownerId,
        'message': text,
      })
              .select()
              .single();

      _messageController.clear();

      if (!mounted) return;

      setState(() {
        _messages.add(
          Map<String, dynamic>.from(
            response,
          ),
        );
      });

      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Could not send message: $e',
          ),
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        _sending = false;
      });
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController
            .position.maxScrollExtent,
        duration:
            const Duration(
          milliseconds: 250,
        ),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final user =
        _supabase.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 19,
              backgroundImage:
                  widget.storeImageUrl !=
                              null &&
                          widget.storeImageUrl!
                              .isNotEmpty
                      ? NetworkImage(
                          widget
                              .storeImageUrl!,
                        )
                      : null,
              child:
                  widget.storeImageUrl ==
                              null ||
                          widget.storeImageUrl!
                              .isEmpty
                      ? Text(
                          widget.storeName
                              .substring(
                            0,
                            1,
                          )
                              .toUpperCase(),
                        )
                      : null,
            ),
            const SizedBox(
                width: 10),
            Expanded(
              child: Text(
                widget.storeName,
                overflow:
                    TextOverflow.ellipsis,
                style:
                    const TextStyle(
                  fontSize: 17,
                  fontWeight:
                      FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(
                    child:
                        CircularProgressIndicator(),
                  )
                : _messages.isEmpty
                    ? _buildEmptyChat()
                    : ListView.builder(
                        controller:
                            _scrollController,
                        padding:
                            const EdgeInsets
                                .all(16),
                        itemCount:
                            _messages.length,
                        itemBuilder:
                            (context, index) {
                          final message =
                              _messages[
                                  index];

                          final isMe =
                              message[
                                      'sender_id'] ==
                                  user?.id;

                          return _buildMessageBubble(
                            message,
                            isMe,
                          );
                        },
                      ),
          ),

          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildEmptyChat() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration:
                  BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withOpacity(.1),
                shape:
                    BoxShape.circle,
              ),
              child: Icon(
                Icons
                    .chat_bubble_outline,
                size: 38,
                color: Theme.of(
                  context,
                )
                    .colorScheme
                    .primary,
              ),
            ),
            const SizedBox(
                height: 16),
            Text(
              'Message ${widget.storeName}',
              textAlign:
                  TextAlign.center,
              style:
                  const TextStyle(
                fontSize: 19,
                fontWeight:
                    FontWeight.bold,
              ),
            ),
            const SizedBox(
                height: 8),
            const Text(
              'Ask about this store, products, prices or availability.',
              textAlign:
                  TextAlign.center,
              style:
                  TextStyle(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageBubble(
    Map<String, dynamic> message,
    bool isMe,
  ) {
    return Align(
      alignment: isMe
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(
          maxWidth:
              MediaQuery.of(context)
                      .size
                      .width *
                  .78,
        ),
        margin:
            const EdgeInsets.only(
          bottom: 10,
        ),
        padding:
            const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 11,
        ),
        decoration:
            BoxDecoration(
          color: isMe
              ? Theme.of(context)
                  .colorScheme
                  .primary
              : Theme.of(context)
                  .colorScheme
                  .surfaceContainerHighest,
          borderRadius:
              BorderRadius.circular(
            18,
          ),
        ),
        child: Text(
          message['message']
                  ?.toString() ??
              '',
          style: TextStyle(
            color: isMe
                ? Colors.white
                : null,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return SafeArea(
      top: false,
      child: Padding(
        padding:
            const EdgeInsets.fromLTRB(
          12,
          8,
          12,
          10,
        ),
        child: Row(
          crossAxisAlignment:
              CrossAxisAlignment.end,
          children: [
            Expanded(
              child:
                  TextField(
                controller:
                    _messageController,
                minLines: 1,
                maxLines: 5,
                textCapitalization:
                    TextCapitalization.sentences,
                decoration:
                    InputDecoration(
                  hintText:
                      'Message store...',
                  filled: true,
                  fillColor:
                      Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                  border:
                      OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(
                      24,
                    ),
                    borderSide:
                        BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets
                          .symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
                onSubmitted:
                    (_) => _sendMessage(),
              ),
            ),
            const SizedBox(
                width: 8),
            Container(
              decoration:
                  BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary,
                shape:
                    BoxShape.circle,
              ),
              child: IconButton(
                onPressed:
                    _sending
                        ? null
                        : _sendMessage,
                icon: _sending
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(
                          strokeWidth:
                              2,
                          color:
                              Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.send,
                        color:
                            Colors.white,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// PRODUCT DETAILS
// ================================================================

class ProductDetailsScreen
    extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailsScreen>
      createState() =>
          _ProductDetailsScreenState();
}

class _ProductDetailsScreenState
    extends State<ProductDetailsScreen> {
  int quantity = 1;

  VideoPlayerController?
      _videoController;

  bool _videoError = false;

  @override
  void initState() {
    super.initState();

    if (widget.product.videoUrl != null &&
        widget.product.videoUrl!.isNotEmpty) {
      _initializeVideo();
    }
  }

  Future<void> _initializeVideo() async {
    final url =
        widget.product.videoUrl;

    if (url == null || url.isEmpty) {
      return;
    }

    try {
      final controller =
          VideoPlayerController.networkUrl(
        Uri.parse(url),
      );

      _videoController =
          controller;

      await controller.initialize();
      await controller.setLooping(true);

      if (!mounted) return;

      setState(() {});
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _videoError = true;
      });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _increaseQuantity() {
    if (widget.product.stockQuantity <=
        0) {
      return;
    }

    if (quantity <
        widget.product.stockQuantity) {
      setState(() {
        quantity++;
      });
    }
  }

  void _decreaseQuantity() {
    if (quantity > 1) {
      setState(() {
        quantity--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final product =
        widget.product;

    final isInStock =
        product.stockQuantity > 0;

    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Product'),
      ),
      body:
          SingleChildScrollView(
        child:
            Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            if (product.imageUrl !=
                    null &&
                product.imageUrl!
                    .isNotEmpty)
              SizedBox(
                width:
                    double.infinity,
                height: 350,
                child:
                    Image.network(
                  product.imageUrl!,
                  fit:
                      BoxFit.cover,
                  errorBuilder:
                      (
                    context,
                    error,
                    stackTrace,
                  ) {
                    return const Center(
                      child:
                          Icon(
                        Icons
                            .broken_image_outlined,
                        size: 70,
                        color:
                            Colors.grey,
                      ),
                    );
                  },
                ),
              ),

            if (_videoController !=
                    null &&
                _videoController!
                    .value
                    .isInitialized &&
                !_videoError)
              Padding(
                padding:
                    const EdgeInsets
                        .all(16),
                child:
                    ClipRRect(
                  borderRadius:
                      BorderRadius.circular(
                    18,
                  ),
                  child:
                      AspectRatio(
                    aspectRatio:
                        _videoController!
                            .value
                            .aspectRatio,
                    child:
                        Stack(
                      alignment:
                          Alignment
                              .center,
                      children: [
                        VideoPlayer(
                          _videoController!,
                        ),
                        IconButton(
                          iconSize: 64,
                          icon:
                              Icon(
                            _videoController!
                                    .value
                                    .isPlaying
                                ? Icons
                                    .pause_circle
                                : Icons
                                    .play_circle,
                            color:
                                Colors.white,
                          ),
                          onPressed: () {
                            setState(() {
                              if (_videoController!
                                  .value
                                  .isPlaying) {
                                _videoController!
                                    .pause();
                              } else {
                                _videoController!
                                    .play();
                              }
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),

            Padding(
              padding:
                  const EdgeInsets
                      .all(20),
              child:
                  Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Text(
                    product.title,
                    style:
                        const TextStyle(
                      fontSize: 25,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                      height: 10),

                  Text(
                    '₦${product.price.toStringAsFixed(2)}',
                    style:
                        TextStyle(
                      fontSize: 24,
                      fontWeight:
                          FontWeight
                              .bold,
                      color: Theme.of(
                        context,
                      )
                          .colorScheme
                          .primary,
                    ),
                  ),

                  if (product
                          .discountPrice !=
                      null)
                    Padding(
                      padding:
                          const EdgeInsets
                              .only(
                        top: 5,
                      ),
                      child:
                          Text(
                        'Discount price: ₦${product.discountPrice!.toStringAsFixed(2)}',
                        style:
                            const TextStyle(
                          color:
                              Colors.green,
                          fontWeight:
                              FontWeight
                                  .w600,
                        ),
                      ),
                    ),

                  const SizedBox(
                      height: 16),

                  Row(
                    children: [
                      const Icon(
                        Icons
                            .inventory_2_outlined,
                        size: 20,
                      ),
                      const SizedBox(
                          width: 8),
                      Text(
                        isInStock
                            ? '${product.stockQuantity} items available'
                            : 'Out of stock',
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 20),

                  const Text(
                    'Description',
                    style:
                        TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  const SizedBox(
                      height: 8),

                  Text(
                    product.description
                            .isEmpty
                        ? 'No description provided.'
                        : product
                            .description,
                    style:
                        const TextStyle(
                      height: 1.5,
                      color:
                          Colors.grey,
                    ),
                  ),

                  const SizedBox(
                      height: 25),

                  Row(
                    children: [
                      const Text(
                        'Quantity',
                        style:
                            TextStyle(
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),

                      const SizedBox(
                          width: 20),

                      Container(
                        decoration:
                            BoxDecoration(
                          border:
                              Border.all(
                            color: Colors
                                .grey
                                .withOpacity(
                                    .3),
                          ),
                          borderRadius:
                              BorderRadius
                                  .circular(
                            10,
                          ),
                        ),
                        child:
                            Row(
                          children: [
                            IconButton(
                              onPressed:
                                  isInStock
                                      ? _decreaseQuantity
                                      : null,
                              icon:
                                  const Icon(
                                Icons
                                    .remove,
                              ),
                            ),
                            Text(
                              '$quantity',
                              style:
                                  const TextStyle(
                                fontWeight:
                                    FontWeight
                                        .bold,
                                fontSize:
                                    16,
                              ),
                            ),
                            IconButton(
                              onPressed:
                                  isInStock
                                      ? _increaseQuantity
                                      : null,
                              icon:
                                  const Icon(
                                Icons.add,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                      height: 25),

                  SizedBox(
                    width:
                        double.infinity,
                    height: 54,
                    child:
                        FilledButton.icon(
                      onPressed:
                          isInStock
                              ? () {
                                  _showCartConfirmation(
                                    context,
                                    product,
                                  );
                                }
                              : null,
                      icon:
                          const Icon(
                        Icons
                            .shopping_cart_outlined,
                      ),
                      label:
                          Text(
                        isInStock
                            ? 'Add to Cart'
                            : 'Out of Stock',
                        style:
                            const TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(
                      height: 12),

                  SizedBox(
                    width:
                        double.infinity,
                    height: 54,
                    child:
                        OutlinedButton.icon(
                      onPressed:
                          isInStock
                              ? () {
                                  _showCartConfirmation(
                                    context,
                                    product,
                                  );
                                }
                              : null,
                      icon:
                          const Icon(
                        Icons
                            .shopping_bag_outlined,
                      ),
                      label:
                          const Text(
                        'Buy Now',
                        style:
                            TextStyle(
                          fontSize: 16,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // CART
  // ============================================================

  void _showCartConfirmation(
    BuildContext context,
    Product product,
  ) {
    final total =
        product.price * quantity;

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child:
              Padding(
            padding:
                const EdgeInsets
                    .all(20),
            child:
                Column(
              mainAxisSize:
                  MainAxisSize.min,
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                const Text(
                  'Cart',
                  style:
                      TextStyle(
                    fontSize: 24,
                    fontWeight:
                        FontWeight
                            .bold,
                  ),
                ),

                const SizedBox(
                    height: 18),

                Row(
                  children: [
                    if (product
                                .imageUrl !=
                            null &&
                        product
                            .imageUrl!
                            .isNotEmpty)
                      ClipRRect(
                        borderRadius:
                            BorderRadius
                                .circular(
                          10,
                        ),
                        child:
                            Image.network(
                          product
                              .imageUrl!,
                          width: 70,
                          height: 70,
                          fit:
                              BoxFit.cover,
                        ),
                      ),

                    const SizedBox(
                        width: 12),

                    Expanded(
                      child:
                          Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        children: [
                          Text(
                            product
                                .title,
                            maxLines:
                                2,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),
                          const SizedBox(
                              height: 5),
                          Text(
                            '$quantity × ₦${product.price.toStringAsFixed(2)}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                    height: 18),

                Row(
                  mainAxisAlignment:
                      MainAxisAlignment
                          .spaceBetween,
                  children: [
                    const Text(
                      'Total',
                      style:
                          TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight
                                .bold,
                      ),
                    ),
                    Text(
                      '₦${total.toStringAsFixed(2)}',
                      style:
                          TextStyle(
                        fontSize: 20,
                        fontWeight:
                            FontWeight
                                .bold,
                        color:
                            Theme.of(
                          context,
                        )
                                .colorScheme
                                .primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(
                    height: 20),

                SizedBox(
                  width:
                      double.infinity,
                  height: 52,
                  child:
                      FilledButton(
                    onPressed: () {
                      Navigator.pop(
                        sheetContext,
                      );

                      ScaffoldMessenger
                              .of(
                            this.context,
                          )
                          .showSnackBar(
                        const SnackBar(
                          content:
                              Text(
                            'Product added to cart.',
                          ),
                        ),
                      );
                    },
                    child:
                        const Text(
                      'Continue to Cart',
                    ),
                  ),
                ),

                const SizedBox(
                    height: 10),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ================================================================
// STORE ANALYTICS SCREEN – CORRECTED
// ================================================================

class StoreAnalyticsScreen extends StatefulWidget {
  final String storeId;

  const StoreAnalyticsScreen({super.key, required this.storeId});

  @override
  State<StoreAnalyticsScreen> createState() => _StoreAnalyticsScreenState();
}

class _StoreAnalyticsScreenState extends State<StoreAnalyticsScreen> {
  final SupabaseClient _supabase = Supabase.instance.client;

  bool _isLoading = true;
  String? _errorMessage;

  // Metrics
  double _totalBalance = 0.0;
  double _availableBalance = 0.0;
  double _todaySales = 0.0;
  int _todayOrders = 0;
  int _todayVisitors = 0;
  double _conversionRate = 0.0;
  double _salesGrowth = 0.0;
  double _ordersGrowth = 0.0;
  double _visitorsGrowth = 0.0;
  double _conversionGrowth = 0.0;
  List<Map<String, dynamic>> _recentOrders = [];
  Map<String, double> _weeklySales = {};

  // The order status that represents a successful sale.
  // Change this to match your actual ENUM value (e.g., 'paid', 'completed', 'fulfilled')
  static const String _successStatus = 'paid';  // <-- adjust to your status

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => _isLoading = true);
    try {
      // 1. Total sales: only include successful orders
      final totalSalesRes = await _supabase
          .from('orders')
          .select('total_amount')
          .eq('store_id', widget.storeId)
          .eq('status', _successStatus);  // <-- filter by your success status

      _totalBalance = totalSalesRes.fold<double>(
        0,
        (sum, item) => sum + (item['total_amount'] ?? 0.0),
      );
      _availableBalance = _totalBalance * 0.8; // 80% withdrawable

      // 2. Today's sales & orders (only successful)
      final today = DateTime.now().toIso8601String().substring(0, 10);
      final todayRes = await _supabase
          .from('orders')
          .select('total_amount, id')
          .eq('store_id', widget.storeId)
          .gte('created_at', '$today 00:00:00')
          .lte('created_at', '$today 23:59:59')
          .eq('status', _successStatus);

      _todaySales = todayRes.fold<double>(
        0,
        (sum, item) => sum + (item['total_amount'] ?? 0.0),
      );
      _todayOrders = todayRes.length;

      // 3. Visitors (sum of product views – no status dependency)
      final viewsRes = await _supabase
          .from('products')
          .select('views_count')
          .eq('store_id', widget.storeId);
      _todayVisitors = viewsRes.fold<int>(
        0,
        (sum, item) => sum + ((item['views_count'] ?? 0) as num).toInt(),
      );

      // 4. Conversion rate
      _conversionRate = _todayVisitors > 0 ? (_todayOrders / _todayVisitors) * 100 : 0;

      // 5. Growth vs yesterday (only successful orders)
      final yesterday = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().substring(0, 10);
      final yesterdaySalesRes = await _supabase
          .from('orders')
          .select('total_amount')
          .eq('store_id', widget.storeId)
          .gte('created_at', '$yesterday 00:00:00')
          .lte('created_at', '$yesterday 23:59:59')
          .eq('status', _successStatus);
      final yesterdaySales = yesterdaySalesRes.fold<double>(
        0,
        (sum, item) => sum + (item['total_amount'] ?? 0.0),
      );
      final yesterdayOrdersRes = await _supabase
          .from('orders')
          .select('id')
          .eq('store_id', widget.storeId)
          .gte('created_at', '$yesterday 00:00:00')
          .lte('created_at', '$yesterday 23:59:59')
          .eq('status', _successStatus);
      final yesterdayOrders = yesterdayOrdersRes.length;

      _salesGrowth = yesterdaySales > 0 ? ((_todaySales - yesterdaySales) / yesterdaySales) * 100 : 0;
      _ordersGrowth = yesterdayOrders > 0 ? ((_todayOrders - yesterdayOrders) / yesterdayOrders) * 100 : 0;
      // Placeholder for visitors and conversion growth (you can compute from historical data)
      _visitorsGrowth = 15.3;
      _conversionGrowth = 2.1;

      // 6. Weekly sales (only successful orders)
      final weekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String().substring(0, 10);
      final weekRes = await _supabase
          .from('orders')
          .select('created_at, total_amount')
          .eq('store_id', widget.storeId)
          .gte('created_at', weekAgo)
          .eq('status', _successStatus);
      final Map<String, double> dailySales = {};
      for (var item in weekRes) {
        final day = (item['created_at'] as String).substring(0, 10);
        dailySales[day] = (dailySales[day] ?? 0) + (item['total_amount'] ?? 0.0);
      }
      final now = DateTime.now();
      for (int i = 6; i >= 0; i--) {
        final date = now.subtract(Duration(days: i));
        final key = date.toIso8601String().substring(0, 10);
        dailySales.putIfAbsent(key, () => 0.0);
      }
      final sortedKeys = dailySales.keys.toList()..sort();
      _weeklySales = {};
      for (var key in sortedKeys) {
        _weeklySales[key] = dailySales[key]!;
      }

      // 7. Recent orders (last 5 – no filter, to show all orders regardless of status)
      final recentRes = await _supabase
          .from('orders')
          .select('id, order_number, total_amount, status, created_at')
          .eq('store_id', widget.storeId)
          .order('created_at', ascending: false)
          .limit(5);
      _recentOrders = List<Map<String, dynamic>>.from(recentRes);

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // ... (the rest of the UI stays identical to your original code)
  // I'll include it below to keep the file complete, but it's unchanged.

  @override
  Widget build(BuildContext context) {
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
                onPressed: _loadAnalytics,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final now = DateTime.now();
    final todayStr = '${now.day}/${now.month}/${now.year}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Store Analytics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAnalytics,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Balance Cards
            Row(
              children: [
                Expanded(
                  child: _buildBalanceCard(
                    'Total Balance',
                    '₦${_totalBalance.toStringAsFixed(2)}',
                    Colors.purple.shade700,
                    Icons.account_balance_wallet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildBalanceCard(
                    'Available to withdraw',
                    '₦${_availableBalance.toStringAsFixed(2)}',
                    Colors.green.shade700,
                    Icons.money_off,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Withdraw button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.arrow_downward),
                label: const Text('Withdraw'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.purple.shade700,
                  side: BorderSide(color: Colors.purple.shade700),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Today's Summary
            Text(
              "Today's Summary",
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              todayStr,
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                _buildMetricCard(
                  'Sales',
                  '₦${_todaySales.toStringAsFixed(2)}',
                  '${_salesGrowth > 0 ? '+' : ''}${_salesGrowth.toStringAsFixed(1)}% from yesterday',
                  _salesGrowth >= 0 ? Colors.green : Colors.red,
                  Icons.trending_up,
                ),
                const SizedBox(width: 12),
                _buildMetricCard(
                  'Orders',
                  '$_todayOrders',
                  '${_ordersGrowth > 0 ? '+' : ''}${_ordersGrowth.toStringAsFixed(1)}% from yesterday',
                  _ordersGrowth >= 0 ? Colors.green : Colors.red,
                  Icons.shopping_cart,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildMetricCard(
                  'Visitors',
                  '$_todayVisitors',
                  '${_visitorsGrowth > 0 ? '+' : ''}${_visitorsGrowth.toStringAsFixed(1)}% from yesterday',
                  _visitorsGrowth >= 0 ? Colors.green : Colors.red,
                  Icons.people,
                ),
                const SizedBox(width: 12),
                _buildMetricCard(
                  'Conversion',
                  '${_conversionRate.toStringAsFixed(1)}%',
                  '${_conversionGrowth > 0 ? '+' : ''}${_conversionGrowth.toStringAsFixed(1)}% from yesterday',
                  _conversionGrowth >= 0 ? Colors.green : Colors.red,
                  Icons.percent,
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Sales Overview (chart)
            Text(
              'Sales Overview',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'This Week',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            _buildWeeklySalesChart(),

            const SizedBox(height: 24),

            // Recent Orders
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recent Orders',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderScreen(storeId: widget.storeId),
                      ),
                    );
                  },
                  child: const Text('See all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_recentOrders.isEmpty)
              const Center(child: Text('No orders yet.'))
            else
              ..._recentOrders.map((order) => _buildOrderTile(order)),
          ],
        ),
      ),
    );
  }

  // ---- UI Helpers (unchanged) ----

  Widget _buildBalanceCard(String title, String amount, Color color, IconData icon) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              amount,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard(String label, String value, String change, Color changeColor, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: Colors.grey.shade700, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                change,
                style: TextStyle(
                  fontSize: 10,
                  color: changeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWeeklySalesChart() {
    if (_weeklySales.isEmpty) {
      return const Center(child: Text('No sales data for this week.'));
    }
    final days = _weeklySales.keys.toList();
    final values = _weeklySales.values.toList();
    final maxVal = values.reduce((a, b) => a > b ? a : b);

    return Container(
      height: 150,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(days.length, (index) {
          final day = days[index];
          final value = values[index];
          final height = maxVal > 0 ? ((value / maxVal) * 120).toDouble() : 0.0;
          final dayStr = DateTime.tryParse(day)?.weekday;
          final label = dayStr != null ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][dayStr - 1] : day.substring(5);
          return Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  height: height,
                  width: 20,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: const TextStyle(fontSize: 10),
                ),
                Text(
                  '₦${value.toInt()}',
                  style: const TextStyle(fontSize: 8, color: Colors.grey),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildOrderTile(Map<String, dynamic> order) {
    final status = order['status'] ?? 'pending';
    Color statusColor;
    switch (status.toLowerCase()) {
      case 'delivered':
      case 'paid':
      case 'completed':
      case 'fulfilled':
        statusColor = Colors.green;
        break;
      case 'processing':
        statusColor = Colors.orange;
        break;
      default:
        statusColor = Colors.grey;
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: const Icon(Icons.receipt, color: Colors.purple),
        title: Text(order['order_number'] ?? 'Order #${order['id']}'),
        subtitle: Text(
          '${order['created_at']?.toString().substring(0, 10) ?? ''}',
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '₦${(order['total_amount'] ?? 0.0).toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                status,
                style: TextStyle(
                  fontSize: 10,
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
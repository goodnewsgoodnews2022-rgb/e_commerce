// store_profile_screen.dart
// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:letshop/features/screens/store_message_screen.dart';
import 'package:letshop/features/screens/store_screen.dart' hide StoreMessageScreen; // Import Product, ProductDetailsScreen
import 'package:supabase_flutter/supabase_flutter.dart';

class StoreProfileScreen extends StatefulWidget {
  final String storeId;

  const StoreProfileScreen({super.key, required this.storeId});

  @override
  State<StoreProfileScreen> createState() => _StoreProfileScreenState();
}

class _StoreProfileScreenState extends State<StoreProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final SupabaseClient _supabase = Supabase.instance.client;

  Map<String, dynamic>? _store;
  List<Product> _products = [];
  bool _isLoading = true;
  bool _isFollowing = false;
  bool _isFollowLoading = false;
  int _followersCount = 0;
  String? _errorMessage;
  String? _currentUserId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _currentUserId = _supabase.auth.currentUser?.id;
    _loadStoreData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStoreData() async {
    setState(() => _isLoading = true);
    try {
      final storeResponse = await _supabase
          .from('stores')
          .select('''
            id, store_name, location, rating, store_image_url, cover_image_url,
            followers_count, description, phone, email, owner_id
          ''')
          .eq('id', widget.storeId)
          .single();

      _store = storeResponse;
      _followersCount = storeResponse['followers_count'] ?? 0;

      // Fetch products using the shared Product.fromMap
      final productResponse = await _supabase
          .from('products')
          .select()
          .eq('store_id', widget.storeId)
          .eq('is_active', true)
          .order('created_at', ascending: false);

      final products = List<Map<String, dynamic>>.from(productResponse)
          .map((item) => Product.fromMap(item))
          .toList();

      setState(() {
        _products = products;
        _isLoading = false;
      });

      // Check follow status
      if (_currentUserId != null && _currentUserId != _store?['owner_id']) {
        final followCheck = await _supabase
            .from('store_followers')
            .select('id')
            .eq('store_id', widget.storeId)
            .eq('user_id', _currentUserId!)
            .maybeSingle();

        if (followCheck != null) {
          setState(() => _isFollowing = true);
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // ---- Follow / Unfollow ----
  Future<void> _toggleFollow() async {
    if (_currentUserId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in to follow this store.')),
      );
      return;
    }
    if (_store == null) return;
    if (_currentUserId == _store!['owner_id']) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You cannot follow your own store.')),
      );
      return;
    }
    if (_isFollowLoading) return;

    setState(() => _isFollowLoading = true);

    try {
      if (_isFollowing) {
        await _supabase
            .from('store_followers')
            .delete()
            .eq('store_id', widget.storeId)
            .eq('user_id', _currentUserId!);
        await _supabase
            .from('stores')
            .update({'followers_count': _followersCount - 1})
            .eq('id', widget.storeId);
        setState(() {
          _isFollowing = false;
          _followersCount--;
        });
      } else {
        await _supabase.from('store_followers').insert({
          'store_id': widget.storeId,
          'user_id': _currentUserId!,
        });
        await _supabase
            .from('stores')
            .update({'followers_count': _followersCount + 1})
            .eq('id', widget.storeId);
        setState(() {
          _isFollowing = true;
          _followersCount++;
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update follow: $e')),
      );
    } finally {
      setState(() => _isFollowLoading = false);
    }
  }

  // ---- Chat ----
  void _openChat() {
    if (_store == null) return;
    final ownerId = _store!['owner_id']?.toString() ?? '';
    final storeName = _store!['store_name'] ?? 'Store';
    final storeImage = _store!['store_image_url'];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StoreMessageScreen(
          storeId: widget.storeId,
          storeName: storeName,
          ownerId: ownerId,
          storeImageUrl: storeImage,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryPurple = Color(0xFF5E42C2);

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null || _store == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: ${_errorMessage ?? 'Store not found'}'),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadStoreData,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    final store = _store!;
    final storeName = store['store_name'] ?? 'Unnamed Store';
    final location = store['location'] ?? 'Location not available';
    final description = store['description'] ?? 'No store description provided.';
    final bannerUrl = store['cover_image_url'];
    final logoUrl = store['store_image_url'];
    final phone = store['phone'] ?? 'Not provided';
    final email = store['email'] ?? 'Not provided';
    final rating = (store['rating'] ?? 0.0).toDouble();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // ---- Banner App Bar ----
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF1E0B36),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(icon: const Icon(Icons.bookmark_border, color: Colors.white), onPressed: () {}),
              IconButton(icon: const Icon(Icons.more_vert, color: Colors.white), onPressed: () {}),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: bannerUrl != null && bannerUrl.isNotEmpty
                  ? Image.network(bannerUrl, fit: BoxFit.cover)
                  : Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF1E0B36), Color(0xFF5E42C2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          storeName.toUpperCase(),
                          style: const TextStyle(
                            color: Colors.white24,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 4,
                          ),
                        ),
                      ),
                    ),
            ),
          ),

          // ---- Main Profile Body ----
          SliverToBoxAdapter(
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Background Card
                Container(
                  margin: const EdgeInsets.only(top: 45),
                  padding: const EdgeInsets.fromLTRB(16, 55, 16, 24),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Store Name & Verification
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              storeName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                                color: Colors.black,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.verified, color: primaryPurple, size: 20),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        location,
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                      ),
                      const SizedBox(height: 8),

                      // Rating & Followers
                      Row(
                        children: [
                          const Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            rating.toStringAsFixed(1),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(1.2k reviews)  •  $_followersCount Followers',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Follow & Chat Buttons
                      Row(
                        children: [
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: ElevatedButton.icon(
                                onPressed: _isFollowLoading ? null : _toggleFollow,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _isFollowing ? Colors.grey.shade200 : primaryPurple,
                                  foregroundColor: _isFollowing ? Colors.black : Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: _isFollowLoading
                                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                                    : Icon(_isFollowing ? Icons.check : Icons.person_add_outlined, size: 18),
                                label: Text(_isFollowing ? 'Following' : 'Follow', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SizedBox(
                              height: 44,
                              child: OutlinedButton.icon(
                                onPressed: _openChat,
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.grey.shade300),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                icon: const Icon(Icons.chat_bubble_outline, size: 18, color: Colors.black87),
                                label: const Text('Chat', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // TabBar
                      Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: Theme.of(context).colorScheme.copyWith(surface: Colors.transparent),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          labelColor: primaryPurple,
                          unselectedLabelColor: Colors.grey.shade600,
                          indicatorColor: primaryPurple,
                          indicatorWeight: 2.5,
                          indicatorSize: TabBarIndicatorSize.tab,
                          overlayColor: MaterialStateProperty.all(Colors.transparent),
                          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 14),
                          tabs: const [
                            Tab(text: 'Store'),
                            Tab(text: 'Products'),
                            Tab(text: 'Posts'),
                            Tab(text: 'Reviews'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),

                      // ---- TabBarView ----
                      SizedBox(
                        height: 400, // adjust as needed
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            // Store tab
                            _buildStoreTab(description, phone, email),
                            // Products tab
                            _buildProductsTab(),
                            // Posts tab (placeholder)
                            const Center(child: Text('Posts coming soon')),
                            // Reviews tab (placeholder)
                            const Center(child: Text('Reviews coming soon')),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ---- View Products Button (switches to Products tab) ----
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryPurple,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 0,
                          ),
                          onPressed: () {
                            _tabController.animateTo(1); // switch to Products tab
                          },
                          child: const Text(
                            'View Products',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ---- Profile Avatar Overlap ----
                Positioned(
                  top: 0,
                  left: 16,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.black,
                      backgroundImage: logoUrl != null && logoUrl.isNotEmpty ? NetworkImage(logoUrl) : null,
                      child: logoUrl == null || logoUrl.isEmpty
                          ? Text(
                              storeName.length >= 2 ? storeName.substring(0, 2).toUpperCase() : storeName.toUpperCase(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                            )
                          : null,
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

  // ---- Store Tab Content ----
  Widget _buildStoreTab(String description, String phone, String email) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('About Store', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 24),
          const Text('Shop Info', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 12),
          _buildInfoRow(Icons.access_time_outlined, 'Open', '9:00 AM – 8:00 PM'),
          _buildInfoRow(Icons.chat_outlined, 'Response time', 'Typically replies in 5 mins'),
          _buildInfoRow(Icons.phone_outlined, 'Phone', phone),
          _buildInfoRow(Icons.email_outlined, 'Email', email),
        ],
      ),
    );
  }

  // ---- Products Tab (now with onTap to ProductDetailsScreen) ----
  Widget _buildProductsTab() {
    if (_products.isEmpty) {
      return const Center(
        child: Text('No products available in this store.'),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 180,
        childAspectRatio: 0.65,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: _products.length,
      itemBuilder: (context, index) {
        final product = _products[index];
        return GestureDetector(
          onTap: () {
            // Navigate to ProductDetailsScreen (shared from store_screen.dart)
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailsScreen(product: product),
              ),
            );
          },
          child: Card(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                      ? Image.network(product.imageUrl!, fit: BoxFit.cover, width: double.infinity)
                      : Container(color: Colors.grey.shade200, child: const Icon(Icons.image, color: Colors.grey)),
                ),
                Padding(
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '₦${product.price.toStringAsFixed(2)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF5E42C2)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: Colors.grey.shade600),
              const SizedBox(width: 10),
              Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            ],
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.black87)),
        ],
      ),
    );
  }
}
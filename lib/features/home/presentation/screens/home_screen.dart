// home_screen.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:letshop/widgets/app_drawer.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ============================================================
// MODELS
// ============================================================

class AdvertisementModel {
  final String id;
  final String title;
  final String subtitle;
  final String tag;
  final String buttonText;
  final String imageUrl;
  final VoidCallback onTap;

  AdvertisementModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.tag = 'Sponsored',
    required this.buttonText,
    required this.imageUrl,
    required this.onTap,
  });
}

class StoreModel {
  final String id;
  final String name;
  final String location;
  final double rating;
  final String logoUrl;
  final VoidCallback? onTap;

  StoreModel({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.logoUrl,
    this.onTap,
  });
}

class ProductModel {
  final String id;
  final String title;
  final String storeName;
  final String storeId;          // Added: to navigate to the store
  final String price;
  final double rating;
  final String imageUrl;
  final VoidCallback? onTap;

  ProductModel({
    required this.id,
    required this.title,
    required this.storeName,
    required this.storeId,
    required this.price,
    required this.rating,
    required this.imageUrl,
    this.onTap,
  });
}

class QuickAccessItem {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  QuickAccessItem({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
}

class CategoryItem {
  final String id;
  final String title;
  final IconData icon;
  final VoidCallback? onTap;

  CategoryItem({
    required this.id,
    required this.title,
    required this.icon,
    this.onTap,
  });
}

// ============================================================
// MAIN HOME SCREEN
// ============================================================

class HomeScreen extends StatefulWidget {
  final Uint8List? profileImageBytes;
  final String? profileImagePath;
  final String userName;
  final String userEmail;
  final int notificationCount;
  final int cartCount;
  final bool hasStore;
  final Function(String query)? onSearchSubmitted;
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onCartTap;
  final VoidCallback? onMyStoreTap;

  const HomeScreen({
    super.key,
    this.profileImageBytes,
    this.profileImagePath,
    this.userName = '',
    this.userEmail = '',
    this.notificationCount = 0,
    this.cartCount = 0,
    this.hasStore = false,
    this.onSearchSubmitted,
    this.onOpenDrawer,
    this.onNotificationTap,
    this.onCartTap,
    this.onMyStoreTap,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color primaryPurple = Color(0xFF5E42C2);

  late final PageController _adPageController;
  Timer? _adTimer;
  int _currentAdIndex = 0;

  List<AdvertisementModel> _advertisements = [];
  List<StoreModel> _trendingStores = [];
  List<ProductModel> _trendingProducts = [];
  List<CategoryItem> _popularCategories = [];

  bool _isLoading = true;
  String? _errorMessage;

  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _adPageController = PageController();
    _loadAllData();
  }

  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await Future.wait([
        _loadAdvertisements(),
        _loadTrendingStores(),
        _loadTrendingProducts(),
        _loadPopularCategories(),
      ]);

      if (_advertisements.length > 1) {
        _startAdAutoScroll();
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ---------- DATA FETCHING ----------

  Future<void> _loadAdvertisements() async {
    try {
      final response = await _supabase
          .from('advertisements')
          .select('*')
          .eq('is_active', true)
          .order('created_at', ascending: false);

      final ads = <AdvertisementModel>[];
      for (var item in response) {
        ads.add(AdvertisementModel(
          id: item['id'].toString(),
          title: item['title'] ?? '',
          subtitle: item['subtitle'] ?? '',
          tag: item['tag'] ?? 'Sponsored',
          buttonText: item['button_text'] ?? 'Learn More',
          imageUrl: item['image_url'] ?? '',
          onTap: () {
            final link = item['link']?.toString();
            if (link != null && link.isNotEmpty) {
              // Launch URL or navigate (you can implement)
            } else {
              _showMessage('Ad: ${item['title']}');
            }
          },
        ));
      }
      setState(() {
        _advertisements = ads;
      });
    } catch (e) {
      _advertisements = _getSampleAdvertisements();
    }
  }

  Future<void> _loadTrendingStores() async {
    try {
      final response = await _supabase
          .from('stores')
          .select('id, store_name, location, rating, store_image_url, followers_count')
          .order('followers_count', ascending: false)
          .limit(10);

      final stores = <StoreModel>[];
      for (var item in response) {
        stores.add(StoreModel(
          id: item['id'].toString(),
          name: item['store_name'] ?? 'Unknown Store',
          location: item['location'] ?? 'Location not set',
          rating: (item['rating'] ?? 0.0).toDouble(),
          logoUrl: item['store_image_url'] ?? '',
          onTap: () => Navigator.pushNamed(context, '/store-detail', arguments: item['id']),
        ));
      }
      setState(() {
        _trendingStores = stores;
      });
    } catch (e) {
      _trendingStores = _getSampleStores();
    }
  }

  Future<void> _loadTrendingProducts() async {
    try {
      // Now we also fetch the store id from the joined 'stores' table
      final response = await _supabase
          .from('products')
          .select('''
            id, title, price, rating, media_urls, views_count,
            stores ( store_name, id )
          ''')
          .eq('is_active', true)
          .order('views_count', ascending: false)
          .limit(10);

      final products = <ProductModel>[];
      for (var item in response) {
        final storeData = item['stores'] as Map<String, dynamic>?;
        final storeName = storeData?['store_name'] ?? 'Unknown Store';
        final storeId = storeData?['id']?.toString() ?? '';

        String imageUrl = '';
        final mediaUrls = item['media_urls'];
        if (mediaUrls is List && mediaUrls.isNotEmpty) {
          imageUrl = mediaUrls.first?.toString() ?? '';
        }

        products.add(ProductModel(
          id: item['id'].toString(),
          title: item['title'] ?? 'Product',
          storeName: storeName,
          storeId: storeId,
          price: '₦${(item['price'] ?? 0.0).toStringAsFixed(2)}',
          rating: (item['rating'] ?? 0.0).toDouble(),
          imageUrl: imageUrl,
          onTap: () {
            // Navigate to the store that posted this product
            if (storeId.isNotEmpty) {
              Navigator.pushNamed(context, '/store-detail', arguments: storeId);
            } else {
              _showMessage('Store not found');
            }
          },
        ));
      }
      setState(() {
        _trendingProducts = products;
      });
    } catch (e) {
      _trendingProducts = _getSampleProducts();
    }
  }

  Future<void> _loadPopularCategories() async {
    final categories = [
      CategoryItem(id: '1', title: 'Phones', icon: Icons.phone_android, onTap: () => _navigateToCategory('Phones')),
      CategoryItem(id: '2', title: 'Laptops', icon: Icons.laptop, onTap: () => _navigateToCategory('Laptops')),
      CategoryItem(id: '3', title: 'Accessories', icon: Icons.headphones, onTap: () => _navigateToCategory('Accessories')),
      CategoryItem(id: '4', title: 'Fashion', icon: Icons.checkroom, onTap: () => _navigateToCategory('Fashion')),
      CategoryItem(id: '5', title: 'Beauty', icon: Icons.spa, onTap: () => _navigateToCategory('Beauty')),
      CategoryItem(id: '6', title: 'Home', icon: Icons.home, onTap: () => _navigateToCategory('Home')),
      CategoryItem(id: '7', title: 'Electronics', icon: Icons.electric_bolt, onTap: () => _navigateToCategory('Electronics')),
      CategoryItem(id: '8', title: 'Services', icon: Icons.handyman, onTap: () => _navigateToCategory('Services')),
    ];
    setState(() {
      _popularCategories = categories;
    });
  }

  void _navigateToCategory(String category) {
    Navigator.pushNamed(context, '/category-products', arguments: category);
  }

  // ---------- AUTO-SCROLL ADS ----------

  void _startAdAutoScroll() {
    _adTimer?.cancel();
    _adTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_adPageController.hasClients && _advertisements.isNotEmpty) {
        _currentAdIndex = (_currentAdIndex + 1) % _advertisements.length;
        _adPageController.animateToPage(
          _currentAdIndex,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _adTimer?.cancel();
    _adPageController.dispose();
    super.dispose();
  }

  // ---------- SAMPLE DATA (fallback) ----------

  List<AdvertisementModel> _getSampleAdvertisements() => [
    AdvertisementModel(
      id: '1',
      title: 'Summer Sale',
      subtitle: 'Up to 50% off on fashion',
      tag: 'Sponsored',
      buttonText: 'Shop Now',
      imageUrl: '',
      onTap: () => _showMessage('Summer Sale'),
    ),
    AdvertisementModel(
      id: '2',
      title: 'New Arrivals',
      subtitle: 'Latest electronics in stock',
      tag: 'Sponsored',
      buttonText: 'Explore',
      imageUrl: '',
      onTap: () => _showMessage('New Arrivals'),
    ),
  ];

  List<StoreModel> _getSampleStores() => [
    StoreModel(id: '1', name: 'Tech Hub', location: 'Lagos', rating: 4.8, logoUrl: ''),
    StoreModel(id: '2', name: 'Fashion Zone', location: 'Abuja', rating: 4.5, logoUrl: ''),
    StoreModel(id: '3', name: 'Gadget World', location: 'Port Harcourt', rating: 4.7, logoUrl: ''),
  ];

  List<ProductModel> _getSampleProducts() => [
    ProductModel(
      id: '1',
      title: 'iPhone 15',
      storeName: 'Tech Hub',
      storeId: 'store_1',
      price: '₦1,200,000',
      rating: 4.9,
      imageUrl: '',
      onTap: () => Navigator.pushNamed(context, '/store-detail', arguments: 'store_1'),
    ),
    ProductModel(
      id: '2',
      title: 'Samsung S24',
      storeName: 'Gadget World',
      storeId: 'store_2',
      price: '₦980,000',
      rating: 4.7,
      imageUrl: '',
      onTap: () => Navigator.pushNamed(context, '/store-detail', arguments: 'store_2'),
    ),
  ];

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------- UI HELPERS ----------

  ImageProvider? _getProfileImage() {
    if (widget.profileImageBytes != null) {
      return MemoryImage(widget.profileImageBytes!);
    }
    if (!kIsWeb && widget.profileImagePath != null && widget.profileImagePath!.isNotEmpty) {
      return FileImage(File(widget.profileImagePath!));
    }
    return null;
  }

  // ---------- BUILD ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFC),
      drawer: AppDrawer(
        userName: widget.userName.isNotEmpty ? widget.userName : 'Goodnews Michael',
        userEmail: widget.userEmail.isNotEmpty ? widget.userEmail : 'goodnews@harveststore.com',
        profileImageBytes: widget.profileImageBytes,
        profileImagePath: widget.profileImagePath,
        hasStore: widget.hasStore,
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorState()
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTopAppBar(context),
                        const SizedBox(height: 16),
                        _buildSearchBar(),
                        const SizedBox(height: 16),
                        if (_advertisements.isNotEmpty) _buildAdCarousel(),
                        const SizedBox(height: 20),
                        _buildQuickAccessGrid(context),
                        const SizedBox(height: 24),
                        _buildSectionHeader('Trending Stores', onTap: () {
                          Navigator.pushNamed(context, '/all-stores');
                        }),
                        const SizedBox(height: 12),
                        _buildTrendingStoresList(),
                        const SizedBox(height: 24),
                        _buildSectionHeader('Trending Products', onTap: () {}),
                        const SizedBox(height: 12),
                        _buildTrendingProductsList(),
                        const SizedBox(height: 20),
                        _buildStoreActionBanner(),
                        const SizedBox(height: 24),
                        _buildSectionHeader('Popular Categories', onTap: () {}),
                        const SizedBox(height: 12),
                        _buildPopularCategoriesGrid(),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 60, color: Colors.red),
          const SizedBox(height: 16),
          Text('Error: $_errorMessage'),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loadAllData,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // ------------------- UI COMPONENTS -------------------

  Widget _buildTopAppBar(BuildContext context) {
    final profileImage = _getProfileImage();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Builder(
              builder: (innerContext) {
                return IconButton(
                  icon: const Icon(Icons.menu, color: Colors.black87),
                  onPressed: widget.onOpenDrawer ??
                      () => Scaffold.of(innerContext).openDrawer(),
                );
              },
            ),
            const SizedBox(width: 4),
            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Harvest ',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.black),
                  ),
                  TextSpan(
                    text: 'Market',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: primaryPurple),
                  ),
                ],
              ),
            ),
          ],
        ),
        Row(
          children: [
            // Notification icon
            _buildBadgeIconButton(
              icon: Icons.notifications_none,
              count: widget.notificationCount,
              onTap: widget.onNotificationTap,
            ),
            // Cart icon
            _buildBadgeIconButton(
              icon: Icons.shopping_cart_outlined,
              count: widget.cartCount,
              onTap: widget.onCartTap,
            ),
            // NEW: Message icon
            IconButton(
              icon: const Icon(Icons.message_outlined, color: Colors.black87),
              onPressed: () {
                Navigator.pushNamed(context, '/messages');
              },
            ),
            const SizedBox(width: 4),
            // Profile avatar – now tappable
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(context, '/profile');
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor: primaryPurple.withValues(alpha: 0.1),
                backgroundImage: profileImage,
                child: profileImage == null
                    ? const Icon(Icons.person, color: primaryPurple, size: 20)
                    : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBadgeIconButton({required IconData icon, required int count, VoidCallback? onTap}) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(icon, color: Colors.black87),
          onPressed: onTap,
        ),
        if (count > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.search, color: Colors.grey),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              onSubmitted: widget.onSearchSubmitted,
              decoration: const InputDecoration(
                hintText: 'Search for products, stores...',
                hintStyle: TextStyle(color: Colors.grey, fontSize: 13),
                border: InputBorder.none,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: primaryPurple,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.tune, color: Colors.white, size: 18),
          ),
        ],
      ),
    );
  }

  Widget _buildAdCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _adPageController,
            onPageChanged: (index) => setState(() => _currentAdIndex = index),
            itemCount: _advertisements.length,
            itemBuilder: (context, index) {
              final ad = _advertisements[index];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1E1035), primaryPurple],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              ad.tag,
                              style: const TextStyle(color: Colors.amber, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            ad.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            ad.subtitle,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: ad.onTap,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text(ad.buttonText, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.shopping_bag, size: 70, color: Colors.white38),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _advertisements.length,
            (index) => Container(
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: _currentAdIndex == index ? 16 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: _currentAdIndex == index ? primaryPurple : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAccessGrid(BuildContext context) {
    final items = [
      QuickAccessItem(
        label: 'Create Store',
        icon: Icons.store_mall_directory_rounded,
        color: primaryPurple,
        onTap: () {
          if (widget.onMyStoreTap != null) {
            widget.onMyStoreTap!();
          } else {
            Navigator.pushNamed(context, '/CreateStoreWizardScreen');
          }
        },
      ),
      QuickAccessItem(
        label: 'Top Stores',
        icon: Icons.storefront_rounded,
        color: Colors.orange,
        onTap: () => Navigator.pushNamed(context, '/all-stores'),
      ),
      QuickAccessItem(
        label: 'Digital Deals',
        icon: Icons.account_balance_wallet_rounded,
        color: Colors.blue,
        onTap: () {},
      ),
      QuickAccessItem(
        label: 'Flash Sales',
        icon: Icons.bolt_rounded,
        color: Colors.red,
        onTap: () {},
      ),
      QuickAccessItem(
        label: 'Near Me',
        icon: Icons.location_on_rounded,
        color: Colors.teal,
        onTap: () {},
      ),
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: items.map((item) {
        return InkWell(
          onTap: item.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(item.icon, color: item.color, size: 22),
              ),
              const SizedBox(height: 6),
              Text(
                item.label,
                style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.black87),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTrendingStoresList() {
    if (_trendingStores.isEmpty) {
      return const SizedBox(height: 80, child: Center(child: Text('No stores available')));
    }
    return SizedBox(
      height: 95,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _trendingStores.length,
        itemBuilder: (context, index) {
          final store = _trendingStores[index];
          return GestureDetector(
            onTap: store.onTap,
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: store.logoUrl.isNotEmpty ? NetworkImage(store.logoUrl) : null,
                    child: store.logoUrl.isEmpty
                        ? Text(
                            store.name.isNotEmpty ? store.name[0] : '',
                            style: const TextStyle(color: primaryPurple, fontWeight: FontWeight.bold),
                          )
                        : null,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    store.name,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 10),
                      Text(
                        ' ${store.rating.toStringAsFixed(1)}',
                        style: const TextStyle(fontSize: 9, color: Colors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTrendingProductsList() {
    if (_trendingProducts.isEmpty) {
      return const SizedBox(height: 200, child: Center(child: Text('No products available')));
    }
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _trendingProducts.length,
        itemBuilder: (context, index) {
          final product = _trendingProducts[index];
          return GestureDetector(
            onTap: product.onTap,
            child: Container(
              width: 140,
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 85,
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: product.imageUrl.isNotEmpty
                        ? Image.network(
                            product.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.image, color: Colors.grey),
                          )
                        : const Icon(Icons.image, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                  Text(
                    product.storeName,
                    style: const TextStyle(color: Colors.grey, fontSize: 10),
                    maxLines: 1,
                  ),
                  const Spacer(),
                  Text(
                    product.price,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: primaryPurple),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStoreActionBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Manage Your Store',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                const Text(
                  'View all posted products, track orders, and edit store details.',
                  style: TextStyle(color: Colors.grey, fontSize: 11),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (widget.onMyStoreTap != null) {
                      widget.onMyStoreTap!();
                    } else {
                      Navigator.pushNamed(context, '/StoreScreen');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue.shade700,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'My Store',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.storefront,
            size: 50,
            color: Colors.blue.shade700,
          ),
        ],
      ),
    );
  }

  Widget _buildPopularCategoriesGrid() {
    if (_popularCategories.isEmpty) {
      return const Center(child: Text('No categories available'));
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemCount: _popularCategories.length,
      itemBuilder: (context, index) {
        final category = _popularCategories[index];
        return InkWell(
          onTap: category.onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(category.icon, color: primaryPurple, size: 24),
                const SizedBox(height: 6),
                Text(
                  category.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title, {required VoidCallback onTap}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        InkWell(
          onTap: onTap,
          child: const Text(
            'See all',
            style: TextStyle(color: primaryPurple, fontSize: 13, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
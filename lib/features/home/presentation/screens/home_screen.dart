import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';


// --- Expanded Custom Navigation Drawer ---

class AppDrawer extends StatelessWidget {
  final String userName;
  final String userEmail;
  final Uint8List? profileImageBytes;
  final String? profileImagePath;
  final bool hasStore;

  const AppDrawer({
    super.key,
    required this.userName,
    required this.userEmail,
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
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          // 1. Drawer Header
          UserAccountsDrawerHeader(
            accountName: Text(userName),
            accountEmail: Text(userEmail),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              backgroundImage: profileImage,
              child: profileImage == null
                  ? const Icon(Icons.person, size: 32, color: Color(0xFF5E42C2))
                  : null,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF5E42C2),
            ),
          ),

          // 2. Main Navigation
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Home'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/main');
            },
          ),
          ListTile(
            leading: const Icon(Icons.storefront_outlined),
            title: const Text('All Stores'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/all-stores');
            },
          ),

          // 3. User Account Section
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              'MY ACCOUNT',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.shopping_bag_outlined),
            title: const Text('My Orders'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/my-orders');
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_border),
            title: const Text('Favorites'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/favorites');
            },
          ),
          ListTile(
            leading: const Icon(Icons.notifications_outlined),
            title: const Text('Notifications'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/notifications');
            },
          ),

          // 4. Seller & Business Section
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              'SELL & BUSINESS',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.store),
            title: const Text('My Store'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/mystoreScreen');
            },
          ),
          ListTile(
            leading: const Icon(Icons.dashboard_outlined),
            title: const Text('Business Dashboard'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/business-dashboard');
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet_outlined),
            title: const Text('Wallet'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/wallet');
            },
          ),
          ListTile(
            leading: const Icon(Icons.inventory_2_outlined),
            title: const Text('Inventory & Products'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/inventory');
            },
          ),

          // 5. Business Growth Tools
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Text(
              'GROW YOUR BUSINESS',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.campaign_outlined),
            title: const Text('Advertising'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/advertising');
            },
          ),
          ListTile(
            leading: const Icon(Icons.card_giftcard_outlined),
            title: const Text('Promotions'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/promotions');
            },
          ),

          // 6. Settings & Support
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('Settings'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/settings');
            },
          ),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help & Support'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/help-support');
            },
          ),
        ],
      ),
    );
  }
}

// --- Data Models ---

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
  final String price;
  final double rating;
  final String imageUrl;
  final VoidCallback? onTap;

  ProductModel({
    required this.id,
    required this.title,
    required this.storeName,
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

// --- Home Screen Component ---

class HomeScreen extends StatefulWidget {
  final Uint8List? profileImageBytes;
  final String? profileImagePath;
  final String userName;
  final String userEmail;
  final int notificationCount;
  final int cartCount;
  final bool hasStore;
  final List<AdvertisementModel> advertisements;
  final List<StoreModel> trendingStores;
  final List<ProductModel> trendingProducts;
  final List<CategoryItem> popularCategories;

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
    this.advertisements = const [],
    this.trendingStores = const [],
    this.trendingProducts = const [],
    this.popularCategories = const [],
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

  @override
  void initState() {
    super.initState();
    _adPageController = PageController();
    if (widget.advertisements.length > 1) {
      _startAdAutoScroll();
    }
  }

  void _startAdAutoScroll() {
    _adTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_adPageController.hasClients) {
        _currentAdIndex = (_currentAdIndex + 1) % widget.advertisements.length;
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

  ImageProvider? _getProfileImage() {
    if (widget.profileImageBytes != null) {
      return MemoryImage(widget.profileImageBytes!);
    }
    if (!kIsWeb && widget.profileImagePath != null && widget.profileImagePath!.isNotEmpty) {
      return FileImage(File(widget.profileImagePath!));
    }
    return null;
  }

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTopAppBar(context),
              const SizedBox(height: 16),
              _buildSearchBar(),
              const SizedBox(height: 16),
              if (widget.advertisements.isNotEmpty) _buildAdCarousel(),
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

  // 1. Top App Bar Component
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
            _buildBadgeIconButton(
              icon: Icons.notifications_none,
              count: widget.notificationCount,
              onTap: widget.onNotificationTap,
            ),
            _buildBadgeIconButton(
              icon: Icons.shopping_cart_outlined,
              count: widget.cartCount,
              onTap: widget.onCartTap,
            ),
            const SizedBox(width: 4),
            CircleAvatar(
              radius: 18,
              backgroundColor: primaryPurple.withValues(alpha: 0.1),
              backgroundImage: profileImage,
              child: profileImage == null
                  ? const Icon(Icons.person, color: primaryPurple, size: 20)
                  : null,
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

  // 2. Search Bar Component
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

  // 3. Paid Sponsored Advertisement Carousel
  Widget _buildAdCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _adPageController,
            onPageChanged: (index) => setState(() => _currentAdIndex = index),
            itemCount: widget.advertisements.length,
            itemBuilder: (context, index) {
              final ad = widget.advertisements[index];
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
            widget.advertisements.length,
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

  // 4. Quick Access Grid
  Widget _buildQuickAccessGrid(BuildContext context) {
    final items = [
      QuickAccessItem(
        label: 'create Store',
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

  // 5. Trending Stores Section
  Widget _buildTrendingStoresList() {
    return SizedBox(
      height: 95,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.trendingStores.length,
        itemBuilder: (context, index) {
          final store = widget.trendingStores[index];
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
                        ' ${store.rating}',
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

  // 6. Trending Products Section
  Widget _buildTrendingProductsList() {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: widget.trendingProducts.length,
        itemBuilder: (context, index) {
          final product = widget.trendingProducts[index];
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

  // 7. Dynamic Store Action Banner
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

  // 8. Popular Categories Grid
  Widget _buildPopularCategoriesGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemCount: widget.popularCategories.length,
      itemBuilder: (context, index) {
        final category = widget.popularCategories[index];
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

  // Helper Header Component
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
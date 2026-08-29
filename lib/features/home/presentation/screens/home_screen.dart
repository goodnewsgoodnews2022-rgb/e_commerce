// home_screen.dart

// ignore_for_file: unused_import

import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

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

// ============================================================
// STORE MODEL
// ============================================================

class StoreModel {
  final String id;
  final String name;
  final String location;
  final double rating;
  final String logoUrl;
  final int followersCount;

  StoreModel({
    required this.id,
    required this.name,
    required this.location,
    required this.rating,
    required this.logoUrl,
    this.followersCount = 0,
  });
}

// ============================================================
// PRODUCT MODEL
// ============================================================

class ProductModel {
  final String id;
  final String title;
  final String storeName;
  final String storeId;
  final String price;
  final double rating;
  final String imageUrl;

  ProductModel({
    required this.id,
    required this.title,
    required this.storeName,
    required this.storeId,
    required this.price,
    required this.rating,
    required this.imageUrl,
  });
}

// ============================================================
// QUICK ACCESS
// ============================================================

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

// ============================================================
// CATEGORY MODEL
// ============================================================

class CategoryItem {
  final String id;
  final String title;
  final IconData icon;
  final String? storeId;
  final String? storeName;

  CategoryItem({
    required this.id,
    required this.title,
    required this.icon,
    this.storeId,
    this.storeName,
  });
}

// ============================================================
// HOME SCREEN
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

// ============================================================
// HOME STATE
// ============================================================

class _HomeScreenState extends State<HomeScreen> {
  static const Color primaryPurple = Color(0xFF5E42C2);

  final SupabaseClient _supabase =
      Supabase.instance.client;

  late final PageController _adPageController;

  Timer? _adTimer;

  int _currentAdIndex = 0;

  bool _isLoading = true;

  String? _errorMessage;

  List<AdvertisementModel> _advertisements = [];

  List<StoreModel> _trendingStores = [];

  List<ProductModel> _trendingProducts = [];

  List<CategoryItem> _popularCategories = [];

  // ============================================================
  // PROFILE IMAGE STATE (loaded from Supabase)
  // ============================================================

  ImageProvider? _avatarImageProvider;

  bool _avatarLoading = false;

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _adPageController = PageController();

    _loadAllData();

    // Load the user's profile avatar from Supabase
    _loadProfileAvatar();
  }

  // ============================================================
  // LOAD PROFILE AVATAR FROM SUPABASE
  // ============================================================

  Future<void> _loadProfileAvatar() async {
    if (_avatarLoading) return;

    setState(() => _avatarLoading = true);

    try {
      final user = _supabase.auth.currentUser;

      if (user == null) {
        _avatarLoading = false;
        return;
      }

      final response = await _supabase
          .from('profiles')
          .select('avatar_url')
          .eq('id', user.id)
          .maybeSingle();

      if (response != null) {
        final avatarUrl =
            response['avatar_url']?.toString();

        if (avatarUrl != null && avatarUrl.isNotEmpty) {
          // Use NetworkImage with caching
          setState(() {
            _avatarImageProvider = NetworkImage(avatarUrl);
          });
        }
      }
    } catch (e) {
      // ignore: avoid_print
      print('Failed to load avatar: $e');
    } finally {
      if (mounted) {
        setState(() => _avatarLoading = false);
      }
    }
  }

  // ============================================================
  // LOAD ALL DATA
  // ============================================================

  Future<void> _loadAllData() async {
    if (!mounted) return;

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
      debugPrint(
        'Home screen error: $e',
      );

      if (mounted) {
        setState(() {
          _errorMessage = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ============================================================
  // OPEN SPECIFIC STORE PROFILE
  // ============================================================

  void _openStoreProfile(String storeId) {
    if (!mounted) return;

    final id = storeId.trim();

    if (id.isEmpty) {
      _showMessage(
        'This store could not be found.',
      );
      return;
    }

    Navigator.pushNamed(
      context,
      '/store-detail',
      arguments: id,
    );
  }

  // ============================================================
  // ADVERTISEMENTS
  // ============================================================

  Future<void> _loadAdvertisements() async {
    try {
      final response = await _supabase
          .from('advertisements')
          .select('*')
          .eq('is_active', true)
          .order(
            'created_at',
            ascending: false,
          );

      final List<AdvertisementModel> ads = [];

      for (final item in response) {
        ads.add(
          AdvertisementModel(
            id: item['id'].toString(),
            title:
                item['title']?.toString() ?? '',
            subtitle:
                item['subtitle']?.toString() ?? '',
            tag:
                item['tag']?.toString() ??
                    'Sponsored',
            buttonText:
                item['button_text']
                        ?.toString() ??
                    'Learn More',
            imageUrl:
                item['image_url']?.toString() ??
                    '',
            onTap: () {
              final link =
                  item['link']?.toString();

              if (link != null &&
                  link.isNotEmpty) {
                _showMessage(
                  'Opening advertisement',
                );
              } else {
                _showMessage(
                  item['title']
                          ?.toString() ??
                      'Advertisement',
                );
              }
            },
          ),
        );
      }

      if (mounted) {
        setState(() {
          _advertisements = ads;
        });
      }
    } catch (e) {
      debugPrint(
        'Advertisement error: $e',
      );

      _advertisements =
          _getSampleAdvertisements();
    }
  }

  // ============================================================
  // TRENDING STORES
  // ============================================================

  Future<void> _loadTrendingStores() async {
    try {
      final response = await _supabase
          .from('stores')
          .select(
            '''
            id,
            store_name,
            location,
            rating,
            store_image_url,
            followers_count
            ''',
          )
          .order(
            'followers_count',
            ascending: false,
          )
          .limit(10);

      final List<StoreModel> stores = [];

      for (final item in response) {
        final String storeId =
            item['id']?.toString() ?? '';

        if (storeId.isEmpty) {
          continue;
        }

        stores.add(
          StoreModel(
            id: storeId,
            name:
                item['store_name']
                        ?.toString() ??
                    'Unknown Store',
            location:
                item['location']
                        ?.toString() ??
                    'Location not set',
            rating:
                _toDouble(item['rating']),
            logoUrl:
                item['store_image_url']
                        ?.toString() ??
                    '',
            followersCount:
                _toInt(
              item['followers_count'],
            ),
          ),
        );
      }

      if (mounted) {
        setState(() {
          _trendingStores = stores;
        });
      }
    } catch (e) {
      debugPrint(
        'Trending stores error: $e',
      );

      if (mounted) {
        setState(() {
          _trendingStores =
              _getSampleStores();
        });
      }
    }
  }

  // ============================================================
  // TRENDING PRODUCTS
  // ============================================================

  Future<void> _loadTrendingProducts() async {
    try {
      final response = await _supabase
          .from('products')
          .select(
            '''
            id,
            title,
            price,
            rating,
            media_urls,
            views_count,
            store_id,
            stores (
              id,
              store_name
            )
            ''',
          )
          .eq(
            'is_active',
            true,
          )
          .order(
            'views_count',
            ascending: false,
          )
          .limit(10);

      final List<ProductModel> products =
          [];

      for (final item in response) {
        Map<String, dynamic>? storeData;

        final dynamic store =
            item['stores'];

        if (store is Map) {
          storeData =
              Map<String, dynamic>.from(
            store,
          );
        }

        String storeId =
            storeData?['id']?.toString() ??
                item['store_id']
                    ?.toString() ??
                '';

        final String storeName =
            storeData?['store_name']
                    ?.toString() ??
                'Unknown Store';

        String imageUrl = '';

        final dynamic mediaUrls =
            item['media_urls'];

        if (mediaUrls is List &&
            mediaUrls.isNotEmpty) {
          imageUrl =
              mediaUrls.first?.toString() ??
                  '';
        } else if (mediaUrls is String &&
            mediaUrls.isNotEmpty) {
          imageUrl = mediaUrls;
        }

        products.add(
          ProductModel(
            id: item['id'].toString(),
            title:
                item['title']?.toString() ??
                    'Product',
            storeName: storeName,
            storeId: storeId,
            price:
                _formatPrice(item['price']),
            rating:
                _toDouble(item['rating']),
            imageUrl: imageUrl,
          ),
        );
      }

      if (mounted) {
        setState(() {
          _trendingProducts = products;
        });
      }
    } catch (e) {
      debugPrint(
        'Trending products error: $e',
      );

      if (mounted) {
        setState(() {
          _trendingProducts =
              _getSampleProducts();
        });
      }
    }
  }

  // ============================================================
  // POPULAR CATEGORIES
  // ============================================================

  Future<void> _loadPopularCategories() async {
    final definitions = [
      {
        'id': 'phones',
        'title': 'Phones',
        'icon': Icons.phone_android,
      },
      {
        'id': 'laptops',
        'title': 'Laptops',
        'icon': Icons.laptop,
      },
      {
        'id': 'accessories',
        'title': 'Accessories',
        'icon': Icons.headphones,
      },
      {
        'id': 'fashion',
        'title': 'Fashion',
        'icon': Icons.checkroom,
      },
      {
        'id': 'beauty',
        'title': 'Beauty',
        'icon': Icons.spa,
      },
      {
        'id': 'home',
        'title': 'Home',
        'icon': Icons.home,
      },
      {
        'id': 'electronics',
        'title': 'Electronics',
        'icon': Icons.electric_bolt,
      },
      {
        'id': 'services',
        'title': 'Services',
        'icon': Icons.handyman,
      },
    ];

    try {
      final response = await _supabase
          .from('products')
          .select(
            '''
            id,
            title,
            category,
            views_count,
            store_id,
            stores (
              id,
              store_name
            )
            ''',
          )
          .eq(
            'is_active',
            true,
          )
          .order(
            'views_count',
            ascending: false,
          )
          .limit(200);

      final Map<String, Map<String, String>>
          categoryStores = {};

      for (final item in response) {
        final category =
            item['category']
                ?.toString()
                .trim()
                .toLowerCase();

        if (category == null ||
            category.isEmpty) {
          continue;
        }

        Map<String, dynamic>? storeData;

        final dynamic store =
            item['stores'];

        if (store is Map) {
          storeData =
              Map<String, dynamic>.from(
            store,
          );
        }

        final String storeId =
            storeData?['id']?.toString() ??
                item['store_id']
                    ?.toString() ??
                '';

        final String storeName =
            storeData?['store_name']
                    ?.toString() ??
                '';

        if (storeId.isEmpty) {
          continue;
        }

        if (!categoryStores.containsKey(
          category,
        )) {
          categoryStores[category] = {
            'id': storeId,
            'name': storeName,
          };
        }
      }

      final List<CategoryItem> categories =
          [];

      for (final definition
          in definitions) {
        final String title =
            definition['title']!.toString();

        final String key =
            title.toLowerCase();

        final storeInfo =
            categoryStores[key];

        categories.add(
          CategoryItem(
            id: definition['id']!.toString(),
            title: title,
            icon:
                definition['icon']
                    as IconData,
            storeId: storeInfo?['id'],
            storeName:
                storeInfo?['name'],
          ),
        );
      }

      if (mounted) {
        setState(() {
          _popularCategories =
              categories;
        });
      }
    } catch (e) {
      debugPrint(
        'Categories error: $e',
      );

      if (mounted) {
        setState(() {
          _popularCategories =
              _getSampleCategories();
        });
      }
    }
  }

  // ============================================================
  // AUTO SCROLL
  // ============================================================

  void _startAdAutoScroll() {
    _adTimer?.cancel();

    _adTimer = Timer.periodic(
      const Duration(seconds: 4),
      (timer) {
        if (!_adPageController
                .hasClients ||
            _advertisements.isEmpty) {
          return;
        }

        _currentAdIndex =
            (_currentAdIndex + 1) %
                _advertisements.length;

        _adPageController.animateToPage(
          _currentAdIndex,
          duration:
              const Duration(
            milliseconds: 350,
          ),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  // ============================================================
  // NUMBER HELPERS
  // ============================================================

  double _toDouble(dynamic value) {
    if (value == null) {
      return 0.0;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
          value.toString(),
        ) ??
        0.0;
  }

  int _toInt(dynamic value) {
    if (value == null) {
      return 0;
    }

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(
          value.toString(),
        ) ??
        0;
  }

  String _formatPrice(dynamic value) {
    final amount = _toDouble(value);

    return '₦${amount.toStringAsFixed(2)}';
  }

  // ============================================================
  // SAMPLE DATA
  // ============================================================

  List<AdvertisementModel>
      _getSampleAdvertisements() {
    return [
      AdvertisementModel(
        id: '1',
        title: 'Summer Sale',
        subtitle:
            'Up to 50% off on fashion',
        buttonText: 'Shop Now',
        imageUrl: '',
        onTap: () {
          _showMessage(
            'Summer Sale',
          );
        },
      ),
      AdvertisementModel(
        id: '2',
        title: 'New Arrivals',
        subtitle:
            'Latest electronics in stock',
        buttonText: 'Explore',
        imageUrl: '',
        onTap: () {
          _showMessage(
            'New Arrivals',
          );
        },
      ),
    ];
  }

  List<StoreModel> _getSampleStores() {
    return [
      StoreModel(
        id: 'store_1',
        name: 'Tech Hub',
        location: 'Lagos',
        rating: 4.8,
        logoUrl: '',
      ),
      StoreModel(
        id: 'store_2',
        name: 'Goody Store',
        location: 'Abuja',
        rating: 4.5,
        logoUrl: '',
      ),
      StoreModel(
        id: 'store_3',
        name: 'Tech Communications',
        location: 'Lagos',
        rating: 4.7,
        logoUrl: '',
      ),
    ];
  }

  List<ProductModel> _getSampleProducts() {
    return [
      ProductModel(
        id: 'product_1',
        title: 'iPhone 15',
        storeName: 'Tech Hub',
        storeId: 'store_1',
        price: '₦1,200,000.00',
        rating: 4.9,
        imageUrl: '',
      ),
      ProductModel(
        id: 'product_2',
        title: 'Samsung S24',
        storeName: 'Tech Communications',
        storeId: 'store_3',
        price: '₦980,000.00',
        rating: 4.7,
        imageUrl: '',
      ),
    ];
  }

  List<CategoryItem>
      _getSampleCategories() {
    return [
      CategoryItem(
        id: 'phones',
        title: 'Phones',
        icon: Icons.phone_android,
        storeId: 'store_1',
        storeName: 'Tech Hub',
      ),
      CategoryItem(
        id: 'laptops',
        title: 'Laptops',
        icon: Icons.laptop,
        storeId: 'store_1',
        storeName: 'Tech Hub',
      ),
      CategoryItem(
        id: 'accessories',
        title: 'Accessories',
        icon: Icons.headphones,
        storeId: 'store_3',
        storeName:
            'Tech Communications',
      ),
      CategoryItem(
        id: 'fashion',
        title: 'Fashion',
        icon: Icons.checkroom,
        storeId: 'store_2',
        storeName: 'Goody Store',
      ),
      CategoryItem(
        id: 'beauty',
        title: 'Beauty',
        icon: Icons.spa,
        storeId: 'store_2',
        storeName: 'Goody Store',
      ),
      CategoryItem(
        id: 'home',
        title: 'Home',
        icon: Icons.home,
        storeId: 'store_2',
        storeName: 'Goody Store',
      ),
      CategoryItem(
        id: 'electronics',
        title: 'Electronics',
        icon: Icons.electric_bolt,
        storeId: 'store_1',
        storeName: 'Tech Hub',
      ),
      CategoryItem(
        id: 'services',
        title: 'Services',
        icon: Icons.handyman,
        storeId: 'store_3',
        storeName:
            'Tech Communications',
      ),
    ];
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .hideCurrentSnackBar();

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
        behavior:
            SnackBarBehavior.floating,
      ),
    );
  }

  // ============================================================
  // PROFILE IMAGE (combines passed and loaded)
  // ============================================================

  ImageProvider? _getProfileImage() {
    // 1. Use passed bytes/path if available (from parent)
    if (widget.profileImageBytes != null) {
      return MemoryImage(
        widget.profileImageBytes!,
      );
    }

    if (!kIsWeb &&
        widget.profileImagePath != null &&
        widget.profileImagePath!
            .isNotEmpty) {
      return FileImage(
        File(
          widget.profileImagePath!,
        ),
      );
    }

    // 2. Use the avatar loaded from Supabase
    if (_avatarImageProvider != null) {
      return _avatarImageProvider;
    }

    return null;
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _adTimer?.cancel();

    _adPageController.dispose();

    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          const Color(0xFFF9FAFC),

      drawer: AppDrawer(
        userName:
            widget.userName.isNotEmpty
                ? widget.userName
                : 'Goodnews Michael',
        userEmail:
            widget.userEmail.isNotEmpty
                ? widget.userEmail
                : 'goodnews@harveststore.com',
        profileImageBytes:
            widget.profileImageBytes,
        profileImagePath:
            widget.profileImagePath,
        hasStore:
            widget.hasStore,
      ),

      body: SafeArea(
        child: _isLoading
            ? const Center(
                child:
                    CircularProgressIndicator(),
              )
            : _errorMessage != null
                ? _buildErrorState()
                : SingleChildScrollView(
                    padding:
                        const EdgeInsets
                            .symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment
                              .start,
                      children: [
                        _buildTopAppBar(
                          context,
                        ),

                        const SizedBox(
                          height: 16,
                        ),

                        _buildSearchBar(),

                        const SizedBox(
                          height: 16,
                        ),

                        if (_advertisements
                            .isNotEmpty)
                          _buildAdCarousel(),

                        const SizedBox(
                          height: 20,
                        ),

                        _buildQuickAccessGrid(
                          context,
                        ),

                        const SizedBox(
                          height: 24,
                        ),

                        _buildSectionHeader(
                          'Trending Stores',
                          onTap: () {
                            Navigator
                                .pushNamed(
                              context,
                              '/all-stores',
                            );
                          },
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        _buildTrendingStoresList(),

                        const SizedBox(
                          height: 24,
                        ),

                        _buildSectionHeader(
                          'Trending Products',
                          onTap: () {},
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        _buildTrendingProductsList(),

                        const SizedBox(
                          height: 20,
                        ),

                        _buildStoreActionBanner(),

                        const SizedBox(
                          height: 24,
                        ),

                        _buildSectionHeader(
                          'Popular Categories',
                          onTap: () {},
                        ),

                        const SizedBox(
                          height: 12,
                        ),

                        _buildPopularCategoriesGrid(),

                        const SizedBox(
                          height: 30,
                        ),
                      ],
                    ),
                  ),
      ),
    );
  }

  // ============================================================
  // ERROR STATE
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
              color: Colors.red,
            ),

            const SizedBox(
              height: 16,
            ),

            const Text(
              'Something went wrong',
              style: TextStyle(
                fontWeight:
                    FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              _errorMessage ??
                  'Unknown error',
              textAlign:
                  TextAlign.center,
            ),

            const SizedBox(
              height: 20,
            ),

            ElevatedButton(
              onPressed:
                  _loadAllData,
              child:
                  const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // TOP APP BAR
  // ============================================================

  Widget _buildTopAppBar(
    BuildContext context,
  ) {
    final profileImage =
        _getProfileImage();

    return Row(
      mainAxisAlignment:
          MainAxisAlignment
              .spaceBetween,
      children: [
        Row(
          children: [
            Builder(
              builder:
                  (innerContext) {
                return IconButton(
                  icon: const Icon(
                    Icons.menu,
                    color:
                        Colors.black87,
                  ),
                  onPressed:
                      widget.onOpenDrawer ??
                          () {
                            Scaffold.of(
                              innerContext,
                            ).openDrawer();
                          },
                );
              },
            ),

            const SizedBox(
              width: 4,
            ),

            const Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Harvest ',
                    style:
                        TextStyle(
                      fontWeight:
                          FontWeight
                              .bold,
                      fontSize: 18,
                      color:
                          Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: 'Market',
                    style:
                        TextStyle(
                      fontWeight:
                          FontWeight
                              .bold,
                      fontSize: 18,
                      color:
                          primaryPurple,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        Row(
          children: [
            _buildBadgeIconButton(
              icon:
                  Icons.notifications_none,
              count:
                  widget.notificationCount,
              onTap:
                  widget
                      .onNotificationTap,
            ),

         

            // MESSAGE ICON
            IconButton(
              icon: const Icon(
                Icons.message_outlined,
                color:
                    Colors.black87,
              ),
              onPressed: () {
                Navigator
                    .pushNamed(
                  context,
                  '/messages',
                );
              },
            ),

            const SizedBox(
              width: 4,
            ),

            // Profile avatar with user image
            GestureDetector(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/profile',
                );
              },
              child: CircleAvatar(
                radius: 18,
                backgroundColor:
                    primaryPurple
                        .withValues(
                  alpha: 0.1,
                ),
                backgroundImage:
                    profileImage,
                child:
                    profileImage ==
                            null
                        ? const Icon(
                            Icons.person,
                            color:
                                primaryPurple,
                            size: 20,
                          )
                        : null,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // BADGE BUTTON
  // ============================================================

  Widget _buildBadgeIconButton({
    required IconData icon,
    required int count,
    VoidCallback? onTap,
  }) {
    return Stack(
      children: [
        IconButton(
          icon: Icon(
            icon,
            color:
                Colors.black87,
          ),
          onPressed: onTap,
        ),

        if (count > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding:
                  const EdgeInsets.all(
                4,
              ),
              decoration:
                  const BoxDecoration(
                color: Colors.red,
                shape:
                    BoxShape.circle,
              ),
              constraints:
                  const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                count > 99
                    ? '99+'
                    : '$count',
                style:
                    const TextStyle(
                  color:
                      Colors.white,
                  fontSize: 9,
                  fontWeight:
                      FontWeight.bold,
                ),
                textAlign:
                    TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  Widget _buildSearchBar() {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 14,
      ),
      decoration:
          BoxDecoration(
        color: Colors.white,
        borderRadius:
            BorderRadius.circular(
          16,
        ),
        boxShadow: [
          BoxShadow(
            color:
                Colors.black.withValues(
              alpha: 0.03,
            ),
            blurRadius: 10,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(
            Icons.search,
            color: Colors.grey,
          ),

          const SizedBox(
            width: 10,
          ),

          Expanded(
            child: TextField(
              onSubmitted:
                  widget
                      .onSearchSubmitted,
              decoration:
                  const InputDecoration(
                hintText:
                    'Search for products, stores...',
                hintStyle:
                    TextStyle(
                  color:
                      Colors.grey,
                  fontSize: 13,
                ),
                border:
                    InputBorder.none,
              ),
            ),
          ),

          Container(
            padding:
                const EdgeInsets.all(
              8,
            ),
            decoration:
                BoxDecoration(
              color:
                  primaryPurple,
              borderRadius:
                  BorderRadius.circular(
                10,
              ),
            ),
            child: const Icon(
              Icons.tune,
              color:
                  Colors.white,
              size: 18,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // AD CAROUSEL
  // ============================================================

  Widget _buildAdCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller:
                _adPageController,
            itemCount:
                _advertisements.length,
            onPageChanged:
                (index) {
              if (!mounted) return;

              setState(() {
                _currentAdIndex =
                    index;
              });
            },
            itemBuilder:
                (context, index) {
              final ad =
                  _advertisements[
                      index];

              return Container(
                margin:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 2,
                ),
                padding:
                    const EdgeInsets
                        .all(
                  16,
                ),
                decoration:
                    BoxDecoration(
                  gradient:
                      const LinearGradient(
                    colors: [
                      Color(
                        0xFF1E1035,
                      ),
                      primaryPurple,
                    ],
                  ),
                  borderRadius:
                      BorderRadius
                          .circular(
                    20,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                        mainAxisAlignment:
                            MainAxisAlignment
                                .center,
                        children: [
                          Container(
                            padding:
                                const EdgeInsets
                                    .symmetric(
                              horizontal:
                                  8,
                              vertical:
                                  2,
                            ),
                            decoration:
                                BoxDecoration(
                              color: Colors
                                  .white
                                  .withValues(
                                alpha:
                                    0.2,
                              ),
                              borderRadius:
                                  BorderRadius
                                      .circular(
                                6,
                              ),
                            ),
                            child: Text(
                              ad.tag,
                              style:
                                  const TextStyle(
                                color:
                                    Colors.amber,
                                fontSize:
                                    10,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: 6,
                          ),

                          Text(
                            ad.title,
                            maxLines: 1,
                            overflow:
                                TextOverflow
                                    .ellipsis,
                            style:
                                const TextStyle(
                              color:
                                  Colors.white,
                              fontWeight:
                                  FontWeight
                                      .bold,
                              fontSize:
                                  16,
                            ),
                          ),

                          Text(
                            ad.subtitle,
                            style:
                                const TextStyle(
                              color:
                                  Colors.white70,
                              fontSize:
                                  12,
                            ),
                          ),

                          const SizedBox(
                            height: 10,
                          ),

                          ElevatedButton(
                            onPressed:
                                ad.onTap,
                            style:
                                ElevatedButton
                                    .styleFrom(
                              backgroundColor:
                                  Colors
                                      .white,
                              foregroundColor:
                                  Colors
                                      .black,
                              padding:
                                  const EdgeInsets
                                      .symmetric(
                                horizontal:
                                    14,
                                vertical:
                                    0,
                              ),
                              shape:
                                  RoundedRectangleBorder(
                                borderRadius:
                                    BorderRadius
                                        .circular(
                                  8,
                                ),
                              ),
                            ),
                            child:
                                Text(
                              ad.buttonText,
                              style:
                                  const TextStyle(
                                fontSize:
                                    11,
                                fontWeight:
                                    FontWeight
                                        .bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons
                          .shopping_bag,
                      size: 70,
                      color:
                          Colors.white38,
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        const SizedBox(
          height: 8,
        ),

        Row(
          mainAxisAlignment:
              MainAxisAlignment
                  .center,
          children:
              List.generate(
            _advertisements.length,
            (index) {
              return Container(
                margin:
                    const EdgeInsets
                        .symmetric(
                  horizontal: 3,
                ),
                width:
                    _currentAdIndex ==
                            index
                        ? 16
                        : 6,
                height: 6,
                decoration:
                    BoxDecoration(
                  color:
                      _currentAdIndex ==
                              index
                          ? primaryPurple
                          : Colors
                              .grey
                              .shade300,
                  borderRadius:
                      BorderRadius
                          .circular(
                    3,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ============================================================
  // QUICK ACCESS
  // ============================================================

  Widget _buildQuickAccessGrid(
    BuildContext context,
  ) {
    final items = [
      QuickAccessItem(
        label: 'Create Store',
        icon: Icons
            .store_mall_directory_rounded,
        color:
            primaryPurple,
        onTap: () {
          if (widget
                  .onMyStoreTap !=
              null) {
            widget
                .onMyStoreTap!();
          } else {
            Navigator
                .pushNamed(
              context,
              '/CreateStoreWizardScreen',
            );
          }
        },
      ),

      QuickAccessItem(
        label: 'Top Stores',
        icon:
            Icons.storefront_rounded,
        color:
            Colors.orange,
        onTap: () {
          Navigator.pushNamed(
            context,
            '/all-stores',
          );
        },
      ),

      QuickAccessItem(
        label: 'Digital Deals',
        icon: Icons
            .account_balance_wallet_rounded,
        color:
            Colors.blue,
        onTap: () {},
      ),

      QuickAccessItem(
        label: 'Flash Sales',
        icon:
            Icons.bolt_rounded,
        color: Colors.red,
        onTap: () {},
      ),

      QuickAccessItem(
        label: 'Near Me',
        icon: Icons
            .location_on_rounded,
        color:
            Colors.teal,
        onTap: () {},
      ),
    ];

    return Row(
      mainAxisAlignment:
          MainAxisAlignment
              .spaceBetween,
      children:
          items.map(
        (item) {
          return InkWell(
            onTap:
                item.onTap,
            borderRadius:
                BorderRadius
                    .circular(
              12,
            ),
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets
                          .all(
                    12,
                  ),
                  decoration:
                      BoxDecoration(
                    color: item
                        .color
                        .withValues(
                      alpha:
                          0.1,
                    ),
                    shape:
                        BoxShape
                            .circle,
                  ),
                  child:
                      Icon(
                    item.icon,
                    color:
                        item.color,
                    size: 22,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                Text(
                  item.label,
                  style:
                      const TextStyle(
                    fontSize: 10,
                    fontWeight:
                        FontWeight
                            .w600,
                    color:
                        Colors.black87,
                  ),
                ),
              ],
            ),
          );
        },
      ).toList(),
    );
  }

  // ============================================================
  // TRENDING STORES
  // ============================================================

  Widget _buildTrendingStoresList() {
    if (_trendingStores.isEmpty) {
      return const SizedBox(
        height: 80,
        child: Center(
          child: Text(
            'No stores available',
          ),
        ),
      );
    }

    return SizedBox(
      height: 105,
      child: ListView.builder(
        scrollDirection:
            Axis.horizontal,
        itemCount:
            _trendingStores.length,
        itemBuilder:
            (context, index) {
          final store =
              _trendingStores[
                  index];

          return GestureDetector(
            onTap: () {
              _openStoreProfile(
                store.id,
              );
            },

            child: Container(
              width: 82,
              margin:
                  const EdgeInsets
                      .only(
                right: 14,
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor:
                        primaryPurple
                            .withValues(
                      alpha:
                          0.08,
                    ),
                    backgroundImage:
                        store.logoUrl
                                .isNotEmpty
                            ? NetworkImage(
                                store.logoUrl,
                              )
                            : null,
                    child:
                        store.logoUrl
                                .isEmpty
                            ? Text(
                                store.name
                                        .isNotEmpty
                                    ? store
                                        .name[
                                            0]
                                        .toUpperCase()
                                    : 'S',
                                style:
                                    const TextStyle(
                                  color:
                                      primaryPurple,
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                  fontSize:
                                      18,
                                ),
                              )
                            : null,
                  ),

                  const SizedBox(
                    height: 6,
                  ),

                  Text(
                    store.name,
                    textAlign:
                        TextAlign.center,
                    maxLines: 1,
                    overflow:
                        TextOverflow
                            .ellipsis,
                    style:
                        const TextStyle(
                      fontSize: 10,
                      fontWeight:
                          FontWeight
                              .bold,
                    ),
                  ),

                  Row(
                    mainAxisSize:
                        MainAxisSize
                            .min,
                    children: [
                      const Icon(
                        Icons.star,
                        color:
                            Colors.amber,
                        size: 10,
                      ),
                      Text(
                        ' ${store.rating.toStringAsFixed(1)}',
                        style:
                            const TextStyle(
                          fontSize:
                              9,
                          color:
                              Colors.grey,
                        ),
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

  // ============================================================
  // TRENDING PRODUCTS
  // ============================================================

  Widget _buildTrendingProductsList() {
    if (_trendingProducts
        .isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(
          child: Text(
            'No products available',
          ),
        ),
      );
    }

    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection:
            Axis.horizontal,
        itemCount:
            _trendingProducts.length,
        itemBuilder:
            (context, index) {
          final product =
              _trendingProducts[
                  index];

          return GestureDetector(
            onTap: () {
              _openStoreProfile(
                product.storeId,
              );
            },

            child: Container(
              width: 140,
              margin:
                  const EdgeInsets
                      .only(
                right: 12,
              ),
              padding:
                  const EdgeInsets
                      .all(
                10,
              ),
              decoration:
                  BoxDecoration(
                color:
                    Colors.white,
                borderRadius:
                    BorderRadius
                        .circular(
                  16,
                ),
                border:
                    Border.all(
                  color: Colors
                      .grey
                      .shade200,
                ),
              ),
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment
                        .start,
                children: [
                  Container(
                    height: 85,
                    width:
                        double.infinity,
                    clipBehavior:
                        Clip.antiAlias,
                    decoration:
                        BoxDecoration(
                      color: Colors
                          .grey
                          .shade100,
                      borderRadius:
                          BorderRadius
                              .circular(
                        12,
                      ),
                    ),
                    child: product
                            .imageUrl
                            .isNotEmpty
                        ? Image.network(
                            product
                                .imageUrl,
                            fit: BoxFit
                                .cover,
                            errorBuilder:
                                (
                              context,
                              error,
                              stackTrace,
                            ) {
                              return const Icon(
                                Icons
                                    .image,
                                color:
                                    Colors.grey,
                              );
                            },
                          )
                        : const Icon(
                            Icons.image,
                            color:
                                Colors.grey,
                          ),
                  ),

                  const SizedBox(
                    height: 8,
                  ),

                  Text(
                    product.title,
                    maxLines: 1,
                    overflow:
                        TextOverflow
                            .ellipsis,
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight
                              .bold,
                      fontSize: 12,
                    ),
                  ),

                  Text(
                    product.storeName,
                    maxLines: 1,
                    overflow:
                        TextOverflow
                            .ellipsis,
                    style:
                        const TextStyle(
                      color:
                          Colors.grey,
                      fontSize: 10,
                    ),
                  ),

                  const Spacer(),

                  Text(
                    product.price,
                    style:
                        const TextStyle(
                      fontWeight:
                          FontWeight
                              .bold,
                      fontSize: 12,
                      color:
                          primaryPurple,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // STORE BANNER
  // ============================================================

  Widget _buildStoreActionBanner() {
    return Container(
      padding:
          const EdgeInsets.all(
        16,
      ),
      decoration:
          BoxDecoration(
        color:
            const Color(
          0xFFEFF4FF,
        ),
        borderRadius:
            BorderRadius.circular(
          20,
        ),
        border:
            Border.all(
          color:
              Colors.blue.shade100,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                const Text(
                  'Manage Your Store',
                  style:
                      TextStyle(
                    fontWeight:
                        FontWeight
                            .bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(
                  height: 4,
                ),

                const Text(
                  'View all posted products, track orders, and edit store details.',
                  style:
                      TextStyle(
                    color:
                        Colors.grey,
                    fontSize: 11,
                  ),
                ),

                const SizedBox(
                  height: 12,
                ),

                ElevatedButton(
                  onPressed: () {
                    if (widget
                            .onMyStoreTap !=
                        null) {
                      widget
                          .onMyStoreTap!();
                    } else {
                      Navigator
                          .pushNamed(
                        context,
                        '/StoreScreen',
                      );
                    }
                  },
                  style:
                      ElevatedButton
                          .styleFrom(
                    backgroundColor:
                        Colors
                            .blue
                            .shade700,
                    foregroundColor:
                        Colors.white,
                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius
                              .circular(
                        10,
                      ),
                    ),
                  ),
                  child:
                      const Text(
                    'My Store',
                    style:
                        TextStyle(
                      fontSize:
                          12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Icon(
            Icons.storefront,
            size: 50,
            color:
                Colors.blue.shade700,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // POPULAR CATEGORIES
  // ============================================================

  Widget _buildPopularCategoriesGrid() {
    if (_popularCategories
        .isEmpty) {
      return const Center(
        child: Text(
          'No categories available',
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(),
      gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.9,
      ),
      itemCount:
          _popularCategories.length,
      itemBuilder:
          (context, index) {
        final category =
            _popularCategories[
                index];

        return InkWell(
          onTap: () {
            if (category.storeId !=
                    null &&
                category.storeId!
                    .isNotEmpty) {
              _openStoreProfile(
                category.storeId!,
              );
            } else {
              _showMessage(
                'No store is currently available for ${category.title}.',
              );
            }
          },
          borderRadius:
              BorderRadius.circular(
            12,
          ),
          child: Container(
            decoration:
                BoxDecoration(
              color:
                  Colors.white,
              borderRadius:
                  BorderRadius
                      .circular(
                12,
              ),
              border:
                  Border.all(
                color: Colors
                    .grey
                    .shade200,
              ),
            ),
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment
                      .center,
              children: [
                Container(
                  padding:
                      const EdgeInsets
                          .all(
                    8,
                  ),
                  decoration:
                      BoxDecoration(
                    color:
                        primaryPurple
                            .withValues(
                      alpha:
                          0.08,
                    ),
                    shape:
                        BoxShape
                            .circle,
                  ),
                  child:
                      Icon(
                    category.icon,
                    color:
                        primaryPurple,
                    size: 24,
                  ),
                ),

                const SizedBox(
                  height: 6,
                ),

                Text(
                  category.title,
                  textAlign:
                      TextAlign.center,
                  style:
                      const TextStyle(
                    fontSize: 10,
                    fontWeight:
                        FontWeight
                            .w500,
                  ),
                ),

                if (category
                            .storeName !=
                        null &&
                    category.storeName!
                        .isNotEmpty)
                  Padding(
                    padding:
                        const EdgeInsets
                            .only(
                      top: 2,
                    ),
                    child:
                        Text(
                      category
                          .storeName!,
                      maxLines: 1,
                      overflow:
                          TextOverflow
                              .ellipsis,
                      textAlign:
                          TextAlign.center,
                      style:
                          const TextStyle(
                        color:
                            Colors.grey,
                        fontSize: 7,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // SECTION HEADER
  // ============================================================

  Widget _buildSectionHeader(
    String title, {
    required VoidCallback onTap,
  }) {
    return Row(
      mainAxisAlignment:
          MainAxisAlignment
              .spaceBetween,
      children: [
        Text(
          title,
          style:
              const TextStyle(
            fontWeight:
                FontWeight.bold,
            fontSize: 16,
          ),
        ),

        InkWell(
          onTap: onTap,
          child:
              const Text(
            'See all',
            style:
                TextStyle(
              color:
                  primaryPurple,
              fontSize:
                  13,
              fontWeight:
                  FontWeight
                      .bold,
            ),
          ),
        ),
      ],
    );
  }
}
// ignore_for_file: equal_keys_in_map, unused_import

import 'package:flutter/material.dart';
import 'package:letshop/features/profile/presentation/screens/profile_screen.dart';
import 'package:letshop/features/screens/profile_screen.dart';

// Store screens
import 'package:letshop/features/screens/store_screen.dart';
import 'package:letshop/features/stores/all_stores_screen.dart';
import 'package:letshop/features/stores/presentation/screens/create_store_payment_screen.dart';
import 'package:letshop/features/stores/public_store_screen.dart';
import 'package:letshop/features/stores/store_profile_screen.dart';
import 'package:letshop/features/stores/store_analytics_screen.dart' hide StoreAnalyticsScreen, OrderScreen;
import 'package:letshop/features/stores/store_inventory_screen.dart';
import 'package:letshop/features/stores/store_orders_screen.dart';


// Seller dashboard
import 'package:letshop/features/seller_dashboard/presentation/screens/dashboard_screen.dart';

// Auth
import 'package:letshop/features/auth/presentation/screens/login_screen.dart';
import 'package:letshop/features/auth/presentation/screens/register_screen.dart';

// Main
import 'package:letshop/features/main_shell/main_shell.dart';

// Products
import 'package:letshop/features/products/presentation/screens/add_product_screen.dart';

// Chat
import 'package:letshop/features/chat/presentation/screens/chat_list_screen.dart';

// Discover
import 'package:letshop/features/discover/presentation/screens/discover_screen.dart';

// Account
import 'package:letshop/features/screens/my_orders_screen.dart' hide OrderScreen;
import 'package:letshop/features/screens/favorites_screen.dart';
import 'package:letshop/features/screens/notifications_screen.dart';

// Business
import 'package:letshop/features/screens/business_dashboard_screen.dart';
import 'package:letshop/features/screens/customers_screen.dart';
import 'package:letshop/features/screens/sales_profit_screen.dart';
import 'package:letshop/features/screens/wallet_screen.dart';
import 'package:letshop/features/screens/advertising_screen.dart';
import 'package:letshop/features/screens/promotions_screen.dart';
import 'package:letshop/features/screens/settings_screen.dart';
import 'package:letshop/features/screens/help_support_screen.dart' hide HelpSupportScreen;
import 'package:letshop/features/screens/affiliate_screen.dart';

class AppRoutes {
  // ============================================================
  // MAIN ROUTES
  // ============================================================

  static const String initial = '/';

  static const String login = '/login';
  static const String register = '/register';

  static const String mainShell = '/main';

  // ============================================================
  // STORE ROUTES
  // ============================================================

  /// This is the main seller's store screen.
  static const String store = '/store';

  /// Old route kept for compatibility.
  static const String myStore = '/my-store';

  /// Old route kept for compatibility.
  static const String myStoreLegacy = '/mystoreScreen';

  /// Old code in HomeScreen was using this uppercase route.
  /// Keep it registered so it will not break.
  static const String storeScreenLegacy = '/StoreScreen';

  /// Create store wizard
  static const String createStore = '/CreateStoreWizardScreen';

  static const String allStores = '/all-stores';

  static const String storeProfile = '/store-profile';

  static const String sellerDashboard = '/seller-dashboard';

  static const String storeOrders = '/store-orders';

  static const String storeAnalytics = '/store-analytics';

  static const String storeInventory = '/store-inventory';

  // ============================================================
  // PRODUCT ROUTES
  // ============================================================

  static const String addProduct = '/add-product';

  static const String products = '/products';

  // ============================================================
  // OTHER ROUTES
  // ============================================================

  static const String discover = '/discover';

  static const String chatList = '/chats';

  static const String profile = '/profile';

  static const String myOrders = '/my-orders';

  static const String favorites = '/favorites';

  static const String notifications = '/notifications';

  static const String businessDashboard = '/business-dashboard';

  static const String wallet = '/wallet';

  static const String inventory = '/inventory';

  static const String salesProfit = '/sales-profit';

  static const String customers = '/customers';

  static const String staff = '/staff';

  static const String reviews = '/reviews';

  static const String withdrawals = '/withdrawals';

  static const String affiliate = '/affiliate';

  static const String advertising = '/advertising';

  static const String promotions = '/promotions';

  static const String settings = '/settings';

  static const String helpSupport = '/help-support';

  // ============================================================
  // ROUTE MAP
  // ============================================================

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      // ----------------------------------------------------------
      // SYSTEM
      // ----------------------------------------------------------

      initial: (context) => const MainShellScreen(),

      login: (context) => const LoginScreen(),

      register: (context) => const RegisterScreen(),

      mainShell: (context) => const MainShellScreen(),

      // ----------------------------------------------------------
      // DISCOVER / CHAT
      // ----------------------------------------------------------

      discover: (context) => const DiscoverScreen(),

      chatList: (context) => const ChatListScreen(),

      // Legacy messages route.
      '/messages': (context) => const ChatListScreen(),

      allStores: (context) => const AllStoresScreen(),

      // ----------------------------------------------------------
      // PRODUCTS
      // ----------------------------------------------------------

      addProduct: (context) => const AddProductScreen(),

      // ----------------------------------------------------------
      // CREATE STORE
      // ----------------------------------------------------------

      createStore: (context) => const CreateStoreWizardScreen(),

      // ----------------------------------------------------------
      // THE ACTUAL SELLER STORE
      // ----------------------------------------------------------

      store: (context) => const StoreScreen(),

      // These all point to the SAME StoreScreen.
      //
      // This prevents old parts of your application from
      // accidentally opening different store screens.

      myStore: (context) => const StoreScreen(),

      myStoreLegacy: (context) => const StoreScreen(),

      storeScreenLegacy: (context) => const StoreScreen(),

      // ----------------------------------------------------------
      // STORE MANAGEMENT
      // ----------------------------------------------------------

      sellerDashboard: (context) => const SellerDashboardScreen(),

      storeOrders: (context) => const StoreOrdersScreen(),

      storeAnalytics: (context) {
        final arguments = ModalRoute.of(context)?.settings.arguments;
        final storeId = arguments as String?;

        if (storeId == null) {
          return const Scaffold(
            body: Center(
              child: Text('Store ID was not provided.'),
            ),
          );
        }

        return StoreAnalyticsScreen(
          storeId: storeId,
        );
      },

      storeInventory: (context) => const StoreInventoryScreen(),

      // ----------------------------------------------------------
      // STORE PROFILE
      // ----------------------------------------------------------

      storeProfile: (context) {
        final arguments = ModalRoute.of(context)?.settings.arguments;
        final storeId = arguments as String?;

        if (storeId == null) {
          return const Scaffold(
            body: Center(
              child: Text('Store ID was not provided.'),
            ),
          );
        }

        return StoreProfileScreen(
          storeId: storeId,
        );
      },

      // ----------------------------------------------------------
      // ACCOUNT
      // ----------------------------------------------------------

      profile: (context) => const ProfileScreen(),
      '/profile': (context) => const UserProfileScreen(),

      myOrders: (context) {
        final arguments = ModalRoute.of(context)?.settings.arguments;
        final storeId = arguments as String?;

        if (storeId == null) {
          return const Scaffold(
            body: Center(
              child: Text('Store ID was not provided.'),
            ),
          );
        }

        return OrderScreen(storeId: storeId);
      },

      favorites: (context) => const FavoritesScreen(),

      notifications: (context) => const NotificationsScreen(),

      // ----------------------------------------------------------
      // BUSINESS
      // ----------------------------------------------------------

      businessDashboard: (context) =>
          const BusinessDashboardScreen(),

      wallet: (context) => const WalletScreen(),

      inventory: (context) => const StoreInventoryScreen(),

      salesProfit: (context) => const SalesProfitScreen(),

      customers: (context) => const CustomersScreen(),

      // ----------------------------------------------------------
      // PLACEHOLDER BUSINESS FEATURES
      // ----------------------------------------------------------

      staff: (context) =>
          const PlaceholderStoreScreen(title: 'Staff'),

      reviews: (context) =>
          const PlaceholderStoreScreen(title: 'Reviews'),

      withdrawals: (context) =>
          const WalletScreen(),

      // ----------------------------------------------------------
      // GROWTH
      // ----------------------------------------------------------

      affiliate: (context) => const AffiliateScreen(),

      advertising: (context) => const AdvertisingScreen(),

      promotions: (context) => const PromotionsScreen(),

      // ----------------------------------------------------------
      // SETTINGS
      // ----------------------------------------------------------

      settings: (context) => const SettingsScreen(),

      helpSupport: (context) => const HelpSupportScreen(),
    };
  }

  // ============================================================
  // DYNAMIC PUBLIC STORE ROUTE
  // ============================================================

  static Route<dynamic>? onGenerateRoute(
    RouteSettings settings,
  ) {
    final routeName = settings.name;

    if (routeName != null &&
        routeName.startsWith('/store/')) {
      final slug = routeName.replaceFirst('/store/', '');

      if (slug.isNotEmpty) {
        return MaterialPageRoute(
          builder: (context) => PublicStoreScreen(
            storeSlug: slug,
          ),
          settings: settings,
        );
      }
    }

    return null;
  }
}

// ============================================================
// PLACEHOLDER SCREEN
// ============================================================

class PlaceholderStoreScreen extends StatelessWidget {
  final String title;

  const PlaceholderStoreScreen({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
      ),
      body: Center(
        child: Text('$title Page'),
      ),
    );
  }
}
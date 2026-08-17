import 'package:flutter/material.dart';
import 'package:letshop/features/auth/presentation/screens/login_screen.dart';
import 'package:letshop/features/auth/presentation/screens/register_screen.dart';
import 'package:letshop/features/chat/presentation/screens/chat_list_screen.dart';
import 'package:letshop/features/discover/presentation/screens/discover_screen.dart';
import 'package:letshop/features/main_shell/main_shell.dart';
import 'package:letshop/features/products/presentation/screens/add_product_screen.dart';



class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String mainShell = '/main';
  static const String addProduct = '/add-product';
  static const String discover = '/discover';
  static const String chatList = '/chats';

  static Map<String, WidgetBuilder> getRoutes() {
    return {
      login: (context) => const LoginScreen(),
      register: (context) => const RegisterScreen(),
      mainShell: (context) => const MainShellScreen(), // Houses Home, Discover, Create Modal, Chats, Profile
      addProduct: (context) => const AddProductScreen(),
      discover: (context) => const DiscoverScreen(),
      chatList: (context) => const ChatListScreen(),
    };
  }
}
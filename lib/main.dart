// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// 1. Navigation & Theme
import 'core/theme/app_theme.dart';
import 'navigation/main_nav_screen.dart';

// 2. Import your actual Auth screen files here (Adjust paths if different)
import 'features/auth/presentation/screens/register_screen.dart';
import 'features/auth/presentation/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await Supabase.initialize(
    url: 'https://nboeoghmkpbmlthbjfor.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5ib2VvZ2hta3BibWx0aGJqZm9yIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODU0OTkwNzQsImV4cCI6MjEwMTA3NTA3NH0.ZpZ5RF9QcfIr3yvVZLuiX9mtWwVvBnbOOhmPpAV347A',
  );

  runApp(const MarketHubApp());
}

class MarketHubApp extends StatelessWidget {
  const MarketHubApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MarketHub Social Commerce',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,

      // Routes point to your imported Auth screen widgets
      initialRoute: '/register',
      routes: {
        '/register': (context) => const RegisterScreen(),
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const MainNavigationScreen(),
      },
    );
  }
}
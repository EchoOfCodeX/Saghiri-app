import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
//  Core
import 'package:babycare/core/api_client.dart';
// Providers
import 'package:babycare/providers/Health_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Reminder_provider.dart';

// Pages
import 'package:babycare/pages/Welcome.dart';
import 'package:babycare/pages/Home.dart';
import 'package:babycare/pages/Singup.dart';
import 'package:babycare/pages/Login.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:babycare/pages/Ai.dart';

void main() async {
  
  WidgetsFlutterBinding.ensureInitialized();

  // تحميل التوكن المحفوظ عند فتح التطبيق
  await ApiClient.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => Health()),
        ChangeNotifierProvider(create: (_) => BabyInfoProvider()),
        ChangeNotifierProvider(create: (_) => ReminderProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Baby Care App',
      theme: ThemeData(
        primaryColor: const Color(0xFF2D6A4F), // Example Green
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),

      // The Wrapper decides if we show Home or Welcome
      home: const AuthWrapper(),

      // Named routes for manual navigation
      routes: {
        "Home": (context) => const Home(),
        "Signup": (context) => const SignUpPage(),
        "Login": (context) => const LoginPage(),
        "Reminder": (context) => const ReminderPage(),
        "Settings": (context) => const Setting(),
        "History": (context) => const History(),
        "Ai": (context) => const Ai(),
      },
    );
  }
}

/// AUTH WRAPPER: The "Gatekeeper" of your app
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // This widget rebuilds whenever AuthProvider calls notifyListeners()
    final authProvider = context.watch<AuthProvider>();

    if (authProvider.isAuthenticated) {
      return const Home(); // Direct to Home if logged in
    } else {
      return const Welcome(); // Direct to Welcome if logged out
    }
  }
}
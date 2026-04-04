import 'package:babycare/pages/Ai.dart';
import 'package:flutter/material.dart';
import 'package:babycare/pages/Welcome.dart';
import 'package:babycare/pages/Home.dart';
import 'package:babycare/pages/Singup.dart';
import 'package:babycare/pages/Login.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:babycare/core/api_client.dart';
// provider part
import 'package:provider/provider.dart';
import 'package:babycare/providers/Health_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Reminder_provider.dart';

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
        primarySwatch: Colors.blue,
      ),
      home: Welcome(),
      routes: {
        "Home": (context) => Home(),
        "Signup": (context) => SignUpPage(),
        "Login": (context) => LoginPage(),
        "Reminder": (context) => ReminderPage(),
        "Settings": (context) => Setting(),
        "History": (context) => History(),
        "Ai": (context) => Ai(),
      },
    );
  }
}

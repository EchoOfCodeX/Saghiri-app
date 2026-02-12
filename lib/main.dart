import 'package:flutter/material.dart';
import 'package:babycare/pages/Welcome.dart';
import 'package:babycare/pages/Home.dart';
import 'package:babycare/pages/Singup.dart';
import 'package:babycare/pages/Login.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:provider/provider.dart'; //
import 'package:babycare/providers/Babyinfo_provider.dart'; //

import 'dart:ui';
import 'package:flutter/rendering.dart';

class BabyCareColors{
  // app colors
  static const Color primaryGreen =Color(0xFFE0F2E9);
  static const Color secondGreen =Color(0xff004d40);
  // status colors
  static const Color dangerRed =Color(0xffE52020);
  static const Color normalGreen = Color(0xff4CAF50);
  // colors of containers of temp,beatheart,birth
  static const Color blueColors =Color(0xff6db3ec);
  static const Color containersColors =Color(0xffcae7fc);
  static const Color reminderColors =Color(0xffe7fcca);
  static const Color babypink =Color(0xfffccae7);
}

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BabyInfoProvider()), // ✅ إضافة Provider هنا
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key}); // ي cons

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Baby Care App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: Welcome(), // الصفحة الرئيسية عند فتح التطبيق
      routes: {
        "Home": (context) => const Home(),
        "Signup": (context) => const SignUpPage(),
        "Login": (context) => const LoginPage(),
        "Reminder": (context) => const ReminderPage(),
        "Settings": (context) => const Setting(),
        "History": (context) => const History(),
      },
    );
  }
}

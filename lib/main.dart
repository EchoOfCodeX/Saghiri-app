
import 'package:babycare/pages/Ai.dart';
import 'package:flutter/material.dart';
import 'package:babycare/pages/Welcome.dart';
import 'package:babycare/pages/Home.dart';
import 'package:babycare/pages/Singup.dart';
import 'package:babycare/pages/Login.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
//provider part
import 'package:provider/provider.dart';
import 'package:babycare/providers/Health_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Reminder_provider.dart' ;






void main() {

  // تشغيل التطبيق مع استخدام MultiProvider لإدارة أكثر من حالة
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

  // استخدام const لتحسين الأداء عند عدم وجود متغيرات قابلة للتغيير
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // إخفاء شريط Debug في أعلى التطبيق
      debugShowCheckedModeBanner: false,
      title: 'Baby Care App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // الصفحة الأولى التي تظهر عند تشغيل التطبيق
      home: Welcome(),

      // تعريف المسارات للتنقل بين الصفحات باستخدام الاسم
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

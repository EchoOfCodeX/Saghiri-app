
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



// كلاس يحتوي على جميع ألوان التطبيق لتوحيد التصميم في مكان واحد
class BabyCareColors {
  static const Color primaryGreen = Color(0xFFE0F2E9);
  static const Color secondGreen = Color(0xff004d40);
  static const Color dangerRed = Color(0xffE52020);
  static const Color normalGreen = Color(0xff4CAF50);
  static const Color blueColors = Color(0xff6db3ec);
  static const Color containersColors = Color(0xffcae7fc);
  static const Color reminderColors = Color(0xffe7fcca);
  static const Color babypink = Color(0xfffccae7);
}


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

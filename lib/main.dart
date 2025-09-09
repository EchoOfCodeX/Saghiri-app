import 'package:flutter/material.dart';
import 'package:babycare/pages/Welcome.dart';
import 'package:babycare/pages/Home.dart';
import 'package:babycare/pages/Singup.dart';
import 'package:babycare/pages/Login.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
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
        "Home": (context) => Home(),
        "Signup": (context) => SignUpPage(),
        "Login": (context) => LoginPage(),
      },
    );
  }
}

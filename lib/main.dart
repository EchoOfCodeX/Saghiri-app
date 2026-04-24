import 'package:babycare/providers/Reminder_provider.dart';
import 'package:babycare/services/fcm_service.dart';
import 'package:babycare/services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

// استيراد الـ Providers الخاصة بك
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/providers/Health_provider.dart';
import 'package:babycare/providers/cry_provider.dart';

// استيراد الصفحات
import 'package:babycare/pages/Login.dart';
import 'package:babycare/pages/Singup.dart';
import 'package:babycare/pages/Home.dart';

void main() async {
  // 1. التأكد من تهيئة Flutter
  WidgetsFlutterBinding.ensureInitialized();

  // 2. تهيئة Firebase (يجب أن تكون قبل خدمات التنبيهات)
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyAX26pbeLte0nI-OJbDa6RPuZnRmrGEK_U",
      appId: "1:101564845539:android:2f54c467349ea9da2964d6",
      messagingSenderId: "101564845539",
      projectId: "babycare-29e4d",
      storageBucket: "babycare-29e4d.firebasestorage.app",
    ),
  );

  // 3. تهيئة خدمات التنبيهات بعد تشغيل Firebase
  await NotificationService.init();
  await FCMService.init();

  // --- إعدادات Firestore ---
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => BabyInfoProvider()),
        ChangeNotifierProvider(create: (_) => Health()),
        ChangeNotifierProvider(create: (_) => ReminderProvider()),
        ChangeNotifierProvider(create: (_) => CryProvider()),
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
      title: 'Baby Care',
      theme: ThemeData(
        primarySwatch: Colors.teal,
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. حالة الانتظار
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          // 2. إذا وجدنا مستخدماً مسجلاً دخول مسبقاً
          if (snapshot.hasData && snapshot.data != null) {
            final String uid = snapshot.data!.uid;

            // جلب بيانات الطفل فوراً
            Future.microtask(() {
              if (context.mounted) {
                Provider.of<BabyInfoProvider>(context, listen: false).fetchBabyData(uid);
              }
            });

            return const Home();
          }

          // 3. إذا لم يجد مستخدماً
          return const LoginPage();
        },
      ),
      routes: {
        '/Login': (context) => const LoginPage(),
        '/SignUp': (context) => const SignUpPage(),
        '/Home': (context) => const Home(),
      },
    );
  }
}
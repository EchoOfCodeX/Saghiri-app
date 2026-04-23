import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;

  AuthProvider() {
    // مراقبة حالة المستخدم لضمان بقاء الجلسة نشطة (مثل إنستغرام)
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  // Getters
  User? get user => _user;
  bool get isAuthenticated => _user != null;

  // --- دالة تسجيل الدخول ---
  Future<String?> login({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }

  // --- دالة تسجيل الخروج ---
  Future<void> logout() async {
    await _auth.signOut();
  }

  // --- دالة تغيير كلمة المرور (المطلوبة) ---
  Future<String?> changePassword(String newPassword) async {
    try {
      if (_user != null) {
        // تحديث كلمة المرور في Firebase
        await _user!.updatePassword(newPassword);
        notifyListeners();
        return null; // نجاح العملية
      } else {
        return "User session not found. Please log in again.";
      }
    } on FirebaseAuthException catch (e) {
      // تنبيه هام: Firebase يطلب أحياناً تسجيل دخول حديث قبل تغيير كلمة المرور
      if (e.code == 'requires-recent-login') {
        return "This action is sensitive and requires recent authentication. Please log in again.";
      }
      return e.message;
    } catch (e) {
      return "An unexpected error occurred.";
    }
  }

  // --- دالة تسجيل حساب جديد (للاحتياط) ---
  Future<String?> signUp({required String email, required String password}) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    }
  }
}
import 'package:flutter/material.dart';
import 'package:babycare/services/auth_service.dart';

class AuthProvider with ChangeNotifier {
  String? _userName;
  String? _token;
  int? _parentId;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  String? get userName => _userName;
  int? get parentId => _parentId;
  bool get isAuthenticated => _token != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // تسجيل الدخول
  Future<bool> login({
    required String userName,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await AuthService.login(
      username: userName,
      password: password,
    );

    _isLoading = false;

    if (result['success']) {
      _userName = result['username'];
      _token = result['token'];
      _parentId = result['parentId'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // إنشاء حساب جديد
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String password,
    required String birthDate,
    required String gender,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await AuthService.register(
      firstName: firstName,
      lastName: lastName,
      password: password,
      birthDate: birthDate,
      gender: gender,
    );

    _isLoading = false;

    if (result['success']) {
      _parentId = result['parentId'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = result['message'];
      notifyListeners();
      return false;
    }
  }

  // تسجيل الخروج
  Future<void> logout() async {
    await AuthService.logout();
    _userName = null;
    _token = null;
    _parentId = null;
    notifyListeners();
  }
  // تغيير كلمة المرور (مؤقتاً محلياً)
  bool changePassword(String oldPassword, String newPassword) {
    // سنربطها بالسيرفر لاحقاً
    return true;
  }
}
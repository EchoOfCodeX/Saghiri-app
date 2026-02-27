import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  String? _userName = "Amina";
  String? _password = "1234";
  String? _token = "dummy_token"; // ✅ مسجل دخول بشكل افتراضي

  String? get userName => _userName;
  bool get isAuthenticated => _token != null;

  void login({required String userName, required String password}) {
    _userName = userName;
    _password = password;
    _token = "dummy_token";
    notifyListeners();
  }

  void logout() {
    _userName = null;
    _password = null;
    _token = null;
    notifyListeners();
  }

  bool changePassword(String oldPassword, String newPassword) {
    if (_password == oldPassword) {
      _password = newPassword;
      notifyListeners();
      return true;
    }
    return false;
  }
}
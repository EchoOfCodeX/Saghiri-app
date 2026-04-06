import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  String? _userName;
  String? _password;
  String? _token;

  String? get userName => _userName;

  // This is the "Switch" that controls which page the user sees
  bool get isAuthenticated => _token != null;

  void login({required String userName, required String password}) {
    _userName = userName;
    _password = password;
    _token = "dummy_token";
    notifyListeners();
  }

  // New SignUp method: Once called, isAuthenticated becomes true
  void signUp({required String userName, required String password}) {
    _userName = userName;
    _password = password;
    _token = "dummy_token"; // Automatically "logs in" after sign up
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
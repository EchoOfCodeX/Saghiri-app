import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  String? _userName;
  String? _password;
  bool _isLoggedIn = false;

  String? get userName => _userName;
  bool get isLoggedIn => _isLoggedIn;

  void login(String name, String password) {
    _userName = name;
    _password = password;
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _userName = null;
    _password = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  //  Change Password Function
  bool changePassword(String oldPassword, String newPassword) {
    if (_password == oldPassword) {
      _password = newPassword;
      notifyListeners();
      return true; // success
    } else {
      return false; // wrong old password
    }
  }
}

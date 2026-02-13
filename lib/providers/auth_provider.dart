import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class AuthProvider with ChangeNotifier {
  String? _userName;
  bool _isLoggedIn = false;

  String? get userName => _userName;
  bool get isLoggedIn => _isLoggedIn;

  void login(String name) {
    _userName = name;
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _userName = null;
    _isLoggedIn = false;
    notifyListeners();
  }
}

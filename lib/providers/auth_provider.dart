import 'package:flutter/material.dart';
import 'package:provider/provider.dart';


class AuthProvider with ChangeNotifier {
  String? _userName;
  String? _token;

  String? get userName => _userName;
  String? get token => _token;
  bool get isAuthenticated => _token != null;

  void login({required String username, required String token}) {
    _userName = username;
    _token = token;
    notifyListeners();
  }

  void logout() {
    _userName = null;
    _token = null;
    notifyListeners();
  }
}

import 'package:flutter/material.dart';
import 'package:babycare/services/auth_service.dart';
import 'package:babycare/core/api_client.dart';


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
      username: userName.toLowerCase().replaceAll(' ', ''),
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
  //Future<bool> register({
   // required String firstName,
   // required String lastName,
   // required String password,
  //  required String gender,
   // required String birthDate,
  //}) async {
   // _isLoading = true;
  //  _errorMessage = null;
   // notifyListeners();

    //final result = await AuthService.register(
     // firstName: firstName,
      //lastName: lastName,
      //password: password,
      //gender: gender,
      //birthDate: birthDate
  //  );

    //_isLoading = false;

   // if (result['success']) {
     // _parentId = int.tryParse(result['parentId'].toString());
     // notifyListeners();
     // return true;
   // } else {
    //  _errorMessage = result['message'];
    //  notifyListeners();
    //  return false;
   // }
  //}

  // تسجيل الخروج
  Future<void> logout() async {
    await AuthService.logout();
    _userName = null;
    _token = null;
    _parentId = null;
    notifyListeners();
  }

  void setUserName(String name) {
  _userName = name;
  notifyListeners();
}
  
  // 
  // تغيير كلمة المرور - ربط حقيقي مع السيرفر
Future<bool> changePassword({
  required String oldPassword,
  required String newPassword,
}) async {
  
  // يمكن إرجاع true مؤقتاً مع طباعة رسالة
  try {
    
    //  '/api/babies/${_parentId}/password' او
    await ApiClient.put(
      '/parents/$_parentId/password',  // التاكد من الendpoint 
      {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      },
    );
    return true;
  } catch (e) {
    _errorMessage = 'Failed to change password: ${e.toString()}';
    notifyListeners();
    return false;
  }
}
}


import 'package:babycare/core/api_client.dart';

class AuthService {
  // تسجيل الدخول
  static Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    try {
      final response = await ApiClient.post('/auth/login', {
        'username': username,
        'password': password,
      });

      final data = response.data;

      // حفظ التوكن تلقائياً
      await ApiClient.setToken(data['accessToken']);
       // معالجة آمنة للـ id (String أو int)
      final rawId = data['baby']?['id'] ?? data['parent']?['id'] ?? data['id'];
      final babyId = rawId is int 
          ? rawId 
          : int.tryParse(rawId.toString()) ?? 0;


      return {
        'success': true,
        'token': data['accessToken'],
        'babyId': babyId,
        'username': data['baby']?['firstName'] ?? username,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  // تسجيل الطفل لأول مرة
  static Future<Map<String, dynamic>> registerBaby({
    required String firstName,
    required String lastName,
    required String password,
    required String gender,
    required String birthDate,
  }) async {
    try {
      // الخطوة 1: تسجيل الطفل في السيرفر
      final response = await ApiClient.post('/auth/register', {
        'firstName': firstName,
        'lastName': lastName,
        'gender': gender,
        'birthDate': birthDate,
        'password': password,
      });

      final data = response.data['data'];

      // الخطوة 2: تسجيل الدخول تلقائياً للحصول على التوكن
      final String username = '$firstName $lastName';
      final loginResponse = await ApiClient.post('/auth/login', {
        'username': username,
        'password': password,
      });
      await ApiClient.setToken(loginResponse.data['accessToken']);

      return {
        'success': true,
        'baby': data,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }


  // تسجيل الخروج
  static Future<void> logout() async {
    await ApiClient.clearToken();
  }
}


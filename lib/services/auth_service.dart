import 'package:babycare/core/api_client.dart';
import 'package:babycare/models/baby_model.dart';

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

      return {
        'success': true,
        'token': data['accessToken'],
        'parentId': data['parent']['id'],
        'username': data['parent']['username'],
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  // إنشاء حساب جديد
  static Future<Map<String, dynamic>> register({
  required String firstName,
  required String lastName,
  required String password,
  required String birthDate,
  required String gender,
}) async {
  try {
    final String username = '$firstName $lastName';

    // الخطوة 1: إنشاء حساب الوالد
    final parentResponse = await ApiClient.post('/parents', {
      'username': username,
      'password': password,
    });
    final parentId = parentResponse.data['data']['id'];

    // الخطوة 2: تسجيل الدخول تلقائياً للحصول على التوكن
    final loginResponse = await ApiClient.post('/auth/login', {
      'username': username,
      'password': password,
    });
    await ApiClient.setToken(loginResponse.data['accessToken']);

    // الخطوة 3: إضافة بيانات الطفل بعد الحصول على التوكن
    final babyResponse = await ApiClient.post('/babies', {
      'firstName': firstName,
      'lastName': lastName,
      'birthDate': birthDate,
      'gender': gender,
      'parentId': parentId,
    });

    return {
      'success': true,
      'parentId': parentId,
      'baby': babyResponse.data['data'],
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
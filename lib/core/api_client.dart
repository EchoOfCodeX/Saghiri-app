import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl =
      'https://baby-care-backend-production.up.railway.app/api';

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );

  // إعداد Dio عند بداية التطبيق
  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  // حفظ التوكن بعد Login
  static Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // حذف التوكن عند Logout
  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _dio.options.headers.remove('Authorization');
  }

  // طلب GET
  static Future<Response> get(String endpoint) async {
    return await _dio.get(endpoint);
  }

  // طلب POST
  static Future<Response> post(String endpoint, Map<String, dynamic> body) async {
    return await _dio.post(endpoint, data: body);
  }

  // طلب PUT
  static Future<Response> put(String endpoint, Map<String, dynamic> body) async {
    return await _dio.put(endpoint, data: body);
  }

  // طلب DELETE
  static Future<Response> delete(String endpoint) async {
    return await _dio.delete(endpoint);
  }
}
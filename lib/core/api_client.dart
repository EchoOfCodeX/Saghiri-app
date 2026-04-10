import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl =
      'https://baby-care-backend.onrender.com/api';

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 60 ),
      receiveTimeout: const Duration(seconds: 60 ),
      headers: {'Content-Type': 'application/json'},
    ),
    // إضافة Interceptor لمراقبة الطلبات والاستجابات والأخطاء
  )..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        print('Request: ${options.method} ${options.baseUrl}${options.path}');
        print('Headers: ${options.headers}');
        print('Data: ${options.data}');
        handler.next(options);//   استمر في الطلب الى السيرفر
      },
      onResponse: (response, handler) {
        print('Response: ${response.statusCode} ${response.data}');
        handler.next(response);//تاكيد تمرير النتيجة الى التطبيق لالتقاطها في ال Provider 
      },
      onError: (DioException e, handler) {
        print('Error: ${e.response?.statusCode} ${e.response?.data}');
        handler.next(e); // استمر في تمرير الخطأ لالتقاطه في ال Provider
      },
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

    return await _dio.get(endpoint); // هنا تم استخام ال interceptor
  }

  // طلب POST
  static Future<Response> post(String endpoint, Map<String, dynamic> body) async {

     return await _dio.post(endpoint, data: body); // هنا تم استخام ال interceptor
  }

  // طلب PUT
  static Future<Response> put(String endpoint, Map<String, dynamic> body) async {

      return await _dio.put(endpoint, data: body); // هنا تم استخام ال interceptor
  }
  // طلب DELETE
  static Future<Response> delete(String endpoint) async {
    
     return await _dio.delete(endpoint); // هنا تم استخام ال interceptor
  }
}

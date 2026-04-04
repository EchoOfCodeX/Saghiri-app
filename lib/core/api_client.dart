import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static const String baseUrl =
      'https://baby-care-backend-production.up.railway.app/api/api';

  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Content-Type': 'application/json'},
    ),
  )..interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        print('Request: ${options.method} ${options.baseUrl}${options.path}');
        print('Headers: ${options.headers}');
        print('Data: ${options.data}');
        handler.next(options);
      },
      onResponse: (response, handler) {
        print('Response: ${response.statusCode} ${response.data}');
        handler.next(response);
      },
      onError: (DioException e, handler) {
        print('Error: ${e.response?.statusCode} ${e.response?.data}');
        handler.next(e);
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

  // طلب GET حل مقترح
  static Future<Response> get(String endpoint) async {

    return await _dio.get(endpoint); // هنا تم استخام ال interceptor
  }

  //____________ محاولة إكتشاف الخطأ أثناء الطلب GET ____________//
  // static Future<Response> get(String endpoint) async {
    
  //     print(' GET Request: ${_dio.options.baseUrl}$endpoint'); 
  //     try {// للمراقبة
  //     return await _dio.get(endpoint);
  //   } on DioException catch (e) {
  //     print(' Dio Error: ${e.response?.statusCode} - ${e.response?.data}');
  //     rethrow; // إعادة رمي الخطأ لالتقاطه في الـ Provider
  //   }
  // }

  // طلب POST
  static Future<Response> post(String endpoint, Map<String, dynamic> body) async {
    
    //___________ محاولة إكتشاف الخطأ أثناء الطلب POST ____________//
     return await _dio.post(endpoint, data: body); // هنا تم استخام ال interceptor
    //   print(' POST Request: ${_dio.options.baseUrl}$endpoint');
    //   print(' Body: $body'); 
    // try {
    //   return await _dio.post(endpoint, data: body);
    // } on DioException catch (e) {
    //   print(' Dio Error: ${e.response?.statusCode} - ${e.response?.data}');
    //   rethrow;
    // }
  }

  // طلب PUT
  static Future<Response> put(String endpoint, Map<String, dynamic> body) async {
      return await _dio.put(endpoint, data: body); // هنا تم استخام ال interceptor
    //___________ محاولة إكتشاف الخطأ أثناء الطلب PUT ____________//
    //   print(' Body: $body'); 
    //   print(' PUT Request: ${_dio.options.baseUrl}$endpoint');
    //   try {
    //   return await _dio.put(endpoint, data: body);
    // } on DioException catch (e) {
    //   print(' Dio Error: ${e.response?.statusCode} - ${e.response?.data}');
    //   rethrow;
    // }
  }
  // طلب DELETE
  static Future<Response> delete(String endpoint) async {
    
    //___________ محاولة إكتشاف الخطأ أثناء الطلب DELETE ____________//
     return await _dio.delete(endpoint); // هنا تم استخام ال interceptor
    //   print(' DELETE Request: ${_dio.options.baseUrl}$endpoint');
    //   try {
    //   return await _dio.delete(endpoint);
    // } on DioException catch (e) {
    //   print(' Dio Error: ${e.response?.statusCode} - ${e.response?.data}');
    //   rethrow;
    // }
  }
}

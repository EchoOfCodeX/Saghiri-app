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

      // التحقق من البيانات _______محاولة اكتشاف الأخطاء أثناء التسجيل_________//
      if(firstName.trim().isEmpty || lastName.trim().isEmpty) {
        // التحقق من أن الإسم واللقب ليسا فارغين " " مما قد يجعل ال endpoint يرفض الطلب بسبب عدم وجود بيانات كافية 
        return {
          'success': false,
          'message': 'First name and last name cannot be empty.',
        };
      }
      if(password.length < 6) {
        // التحقق من أن كلمة المرور ليست قصيرة جداً مما قد يجعل ال endpoint يرفض الطلب بسبب ضعف كلمة المرور 
        return {
          'success': false,
          'message': 'Password must be at least 6 characters long.',
        };
      }

      //تنظيف البيانات
      final String cleanedFirstName = firstName.trim();
      final String cleanedLastName = lastName.trim();
      final String username = '$cleanedFirstName $cleanedLastName';

      // الخطوة 1: تسجيل الطفل في السيرفر
      final response = await ApiClient.post('/auth/register', {
        //___________________________ محاولة إكتشاف الخطأ أثناء إرسال البيانات للتسجيل_________//
        //الكود السابق
        // 'firstName': firstName,
        // 'lastName': lastName,
        //___________________________
        
        // الكود الجديد مع تنظيف البيانات
        'firstName': cleanedFirstName,
        'lastName': cleanedLastName,

        'gender': gender,
        'birthDate': birthDate,
        'password': password,
      });

      final data = response.data['data'];

      // الخطوة 2: تسجيل الدخول تلقائياً للحصول على التوكن

      //final String username = '$firstName $lastName'; // استبدلتها لأنه ربما قد يكون هناك مسافات زائدة في الاسم أو اللقب مما يجعل ال endpoint يرفض الطلب بسبب عدم تطابق البيانات مع ما تم تسجيله
      final loginResponse = await ApiClient.post('/auth/login', {
        'username': username,
        'password': password,
      });
      
      // نتحقق من التوكن
      if(loginResponse.data['accessToken'] == null) {
        return {
          'success': false,
          'message': 'Failed to retrieve access token after registration.',
        };
      }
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


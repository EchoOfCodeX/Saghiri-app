import 'package:babycare/core/api_client.dart';

class AuthService {
   //  دالة مساعدة: تحويل آمن من String إلى int تعديل ::
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;           //  إذا كان int بالفعل، نرجعه
    if (value is String) return int.tryParse(value) ?? 0;  //  إذا كان String، نحوله مباشرة
    return 0;                                  //  أي نوع آخر نرجع 0
  }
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
       // معالجة آمنة للـ id (String أو int)تعديل ::
      final parentId = _parseInt(data['parent']?['id'] ?? data['id']);

      return {
        'success': true,
        'token': data['accessToken'],
        'parentId': parentId,
        'username': data['parent']?['username'] ?? username,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
  
  // تسجيل الطفل لأول مرة
  // تسجيل الطفل لأول مرة - نسخة مُصححة
static Future<Map<String, dynamic>> registerBaby({
  required String firstName,
  required String lastName,
  required String password,
  required String gender,
  required String birthDate,
}) async {
  try {
    // تنظيف البيانات
    final cleanedFirstName = firstName.trim();
    final cleanedLastName = lastName.trim();
    // ملاحظة: الـ username في السيرفر = "firstNamelastName" (بدون مسافة)
    final username = '${cleanedFirstName.toLowerCase()}${cleanedLastName.toLowerCase()}';
    
    if (password.length < 6) {
      return {'success': false, 'message': 'Password too short'};
    }

    //  الخطوة 1: تسجيل حساب الوالد (الذي يمثل الطفل في هذا التطبيق)
    final registerResponse = await ApiClient.post('/auth/register', {
      'username': username,
      'firstName': cleanedFirstName,
      'lastName': cleanedLastName,
      'gender': gender,  // FEMALE/MALE
      'birthDate': birthDate,
      'password': password,
    });

    // استخراج parentId بشكل آمن (قد يكون String أو int)
    final registerData = registerResponse.data['data'] ?? registerResponse.data;
   final parentId = _parseInt(registerData['id']);

    //  تسجيل الدخول تلقائياً للحصول على التوكن
    final loginResponse = await ApiClient.post('/auth/login', {
      'username': username,
      'password': password,
    });

    if (loginResponse.data['accessToken'] == null) {
      return {'success': false, 'message': 'Failed to get token'};
    }

    // حفظ التوكن
    await ApiClient.setToken(loginResponse.data['accessToken']);

    //   إنشاء سجل الطفل في السيرفر باستخدام parentId الذي حصلنا عليه من تسجيل الوالد
    // نستخدم التوكن الذي حصلنا عليه للتو
    final babyResponse = await ApiClient.post('/babies', {
      'firstName': cleanedFirstName,
      'lastName': cleanedLastName,
      'gender': gender,
      'birthDate': birthDate,
      'parentId': parentId.toString(), // تأكد من إرسال parentId ك String إذا كان السيرفر يتوقع ذلك
    });

    final babyData = babyResponse.data['data'] ?? babyResponse.data;

    return {
      'success': true,
      'baby': babyData,  //نعيد بيانات الطفل الحقيقية
      'parentId': parentId,
    };

  } catch (e) {
    return {'success': false, 'message': e.toString()};
  }
}


  // تسجيل الخروج
  static Future<void> logout() async {
    await ApiClient.clearToken();
  }
}


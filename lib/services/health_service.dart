import 'dart:async';
import 'package:babycare/core/api_client.dart';
import 'package:babycare/models/health_record_model.dart';

class HealthService {
  /// جلب بيانات العلامات الحيوية من السيرفر وتحديثها كل 5 ثوانٍ تلقائياً
  static Timer? _timer;

  // جلب آخر سجل صحي للطفل
  static Future<List<HealthRecordModel>> getHealthRecords(int babyId) async {
    try {
      final response = await ApiClient.get('/health-records/baby/$babyId');
      final List data = response.data['data'];
      return data.map((e) => HealthRecordModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // جلب السجلات حسب التاريخ
  static Future<List<HealthRecordModel>> getHealthRecordsByDateRange({
    required String startDate,
    required String endDate,
  }) async {
    try {
      final response = await ApiClient.get(
        '/health-records/date-range?startDate=$startDate&endDate=$endDate',
      );
      final List data = response.data['data'];
      return data.map((e) => HealthRecordModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
  }

  // بدء التحديث التلقائي كل 5 ثوانٍ
  static void startAutoRefresh({
    required int babyId,
    required Function(List<HealthRecordModel>) onData,
  }) {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 5), (timer) async {
      final records = await getHealthRecords(babyId);
      onData(records);
    });
  }

  // إيقاف التحديث التلقائي
  static void stopAutoRefresh() {
    _timer?.cancel();
    _timer = null;
  }
}



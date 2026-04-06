import 'package:flutter/material.dart';
import 'package:babycare/services/health_service.dart';
import 'package:babycare/models/health_record_model.dart';

// الوسط بين home & history يحمل البيانات من السيرفر و يحدثها تلقائيا كل 5 ثواني

class Health with ChangeNotifier {
  double? temp;
  double? heartRate;
  double? breathing;

  List<double> tempHistory = [];
  List<double> heartRateHistory = [];
  List<double> breathingHistory = [];
  List<double> spo2History = [];

  String? tempStatus;
  String? heartRateStatus;
  String? healthAlert;

  bool isLoading = false;

  int? _babyId;

  // بدء التحديث التلقائي كل 5 ثوانٍ
  void startMonitoring(int babyId) {
    _babyId = babyId;

    // جلب البيانات فوراً أول مرة
    fetchHealthRecords();

    // ثم كل 5 ثوانٍ تلقائياً
    HealthService.startAutoRefresh(
      babyId: babyId,
      onData: (records) {
        _updateFromRecords(records);
      },
    );
  }

  // إيقاف التحديث عند الخروج من الصفحة
  void stopMonitoring() {
    HealthService.stopAutoRefresh();
  }

  // جلب البيانات يدوياً
  Future<void> fetchHealthRecords() async {
    if (_babyId == null) return;

    isLoading = true;
    notifyListeners();

    final records = await HealthService.getHealthRecords(_babyId!);
    _updateFromRecords(records);

    isLoading = false;
    notifyListeners();
  }

  // جلب السجلات حسب التاريخ للرسوم البيانية في History
  Future<void> fetchByDateRange({
    required String startDate,
    required String endDate,
  }) async {
    isLoading = true;
    notifyListeners();

    final records = await HealthService.getHealthRecordsByDateRange(
      startDate: startDate,
      endDate: endDate,
    );
    _updateFromRecords(records);

    isLoading = false;
    notifyListeners();
  }

  /// تحديث البيانات من السجلات القادمة
  /// تأخذ قائمة السجلات وترتبها من الأقدم للأحدث، تملأ التاريخ للرسوم البيانية، وتضع آخر قراءة كقيمة حالية.
  void _updateFromRecords(List<HealthRecordModel> records) {
    if (records.isEmpty) return;
     // ترتيب السجلات من الأقدم للأحدث
    records.sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
     // تحديث التاريخ للرسوم البيانية
    tempHistory = records
        .where((r) => r.temperature != null)
        .map((r) => r.temperature!)
        .toList();

    heartRateHistory = records
        .where((r) => r.heartRate != null)
        .map((r) => r.heartRate!.toDouble())
        .toList();

    spo2History = records
    .where((r) => r.spo2 != null)
    .map((r) => r.spo2!)
    .toList();

    // آخر قراءة هي القيمة الحالية
    final latest = records.last;
    temp = latest.temperature;
    heartRate = latest.heartRate?.toDouble();
    tempStatus = latest.temperatureStatus;
    heartRateStatus = latest.heartRateStatus;
    healthAlert = latest.healthAlert;
    breathing = latest.spo2;

    notifyListeners();
  }
}



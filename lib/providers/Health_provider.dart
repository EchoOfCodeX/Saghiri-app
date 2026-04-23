import 'package:babycare/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Health with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription? _vitalsSubscription;

  double? temp;
  double? heartRate;
  double? breathing;
  bool isHardwareConnected = true;

  // القوائم اللازمة لصفحة التاريخ (History)
  List<double> tempHistory = [];
  List<double> heartRateHistory = [];
  List<double> breathingHistory = [];

  // توقيت الإشعارات لمنع التكرار المزعج
  DateTime? _lastTempNotification;
  DateTime? _lastHeartNotification;
  DateTime? _lastBreathingNotification;

  // --- 1. دالة استخراج الأرقام من صفحة الـ ESP32 (Parsing) ---
  double? _parseValue(String body, String key) {
    try {
      final RegExp regExp = RegExp('$key: ([0-9.]+)');
      final match = regExp.firstMatch(body);
      return match != null ? double.parse(match.group(1)!) : null;
    } catch (e) {
      return null;
    }
  }

  // --- 2. جلب التاريخ من Firebase لصفحة الـ History ---
  Future<void> fetchVitalsHistory(String uid) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(uid)
          .collection('vitals_history')
          .orderBy('timestamp', descending: true)
          .limit(30)
          .get();

      tempHistory = snapshot.docs
          .map((doc) => (doc['temp'] as num).toDouble())
          .toList()
          .reversed
          .toList();
      heartRateHistory = snapshot.docs
          .map((doc) => (doc['heartRate'] as num).toDouble())
          .toList()
          .reversed
          .toList();
      breathingHistory = snapshot.docs
          .map((doc) => (doc['breathing'] as num).toDouble())
          .toList()
          .reversed
          .toList();

      notifyListeners();
    } catch (e) {
      print("Error fetching history: $e");
    }
  }

  // --- 3. جلب البيانات من الـ IP (ESP32) ---
  Future<void> fetchFromHardware(String ipAddress, String uid) async {
    try {
      final response = await http.get(Uri.parse('http://$ipAddress/'))
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        String body = response.body;

        temp = _parseValue(body, "Temperature");
        heartRate = _parseValue(body, "Heart Rate");
        breathing = _parseValue(body, "Breathing");

        if (temp != null && heartRate != null && breathing != null) {
          isHardwareConnected = true;
          checkVitalsAndNotify(temp!, heartRate!, breathing!);
          saveToFirebase(uid, temp!, heartRate!, breathing!);
        }
        notifyListeners();
      }
    } catch (e) {
      isHardwareConnected = false;
      notifyListeners();
      print("Probem in esp32-3 $e");
    }
    DateTime? _lastAiCheck;
    DateTime now = DateTime.now();
    if (_lastAiCheck == null || now
        .difference(_lastAiCheck!)
        .inMinutes >= 10) {
      predictAndNotifyFever(uid);
      _lastAiCheck = now;
    }
  }

  // --- 4. الاستماع المباشر لـ Firebase (في حال تم الرفع من الـ ESP مباشرة) ---
  void listenToLiveVitals(String uid) {
    _vitalsSubscription?.cancel();
    _vitalsSubscription = _db.collection('users')
        .doc(uid)
        .collection('vitals_history')
        .orderBy('timestamp', descending: true)
        .limit(1)
        .snapshots()
        .listen((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        var data = snapshot.docs.first.data();
        temp = (data['temp'] as num?)?.toDouble();
        heartRate = (data['heartRate'] as num?)?.toDouble();
        breathing = (data['breathing'] as num?)?.toDouble();

        if (temp != null && heartRate != null && breathing != null) {
          checkVitalsAndNotify(temp!, heartRate!, breathing!);
        }
        notifyListeners();
      }
    });
  }

  // --- 5. فحص الحالات الخطيرة وإرسال الإشعارات ---
  void checkVitalsAndNotify(double t, double hr, double br) {
    DateTime now = DateTime.now();

    // فحص الحرارة
    if (t > 38.0 || t < 36.0) {
      if (_lastTempNotification == null || now
          .difference(_lastTempNotification!)
          .inMinutes >= 5) {
        NotificationService.showInstantNotification(
            "the temp is abnormal", "current temp: $t°C");
        _lastTempNotification = now;
      }
    }

    // فحص نبض القلب
    if (hr > 160 || hr < 80) {
      if (_lastHeartNotification == null || now
          .difference(_lastHeartNotification!)
          .inMinutes >= 5) {
        NotificationService.showInstantNotification(
            " Problem in heart rate", "Heart rate: $hr BPM");
        _lastHeartNotification = now;
      }
    }

    // فحص التنفس (تم تعديل الشرط ليكون منطقي)
    if (br > 60 || br < 20) {
      if (_lastBreathingNotification == null || now
          .difference(_lastBreathingNotification!)
          .inMinutes >= 5) {
        NotificationService.showInstantNotification(
            "the breathing is abnormal", "brathing: $br RPM");
        _lastBreathingNotification = now;
      }
    }
  }

  // --- 6. حفظ البيانات في Firebase ---
  Future<void> saveToFirebase(String uid, double t, double hr,
      double br) async {
    try {
      await _db.collection('users').doc(uid).collection('vitals_history').add({
        'temp': t,
        'heartRate': hr,
        'breathing': br,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("problem is save data: $e");
    }
  }

  // دالة التجربة اليدوية
  Future<void> sendSampleData(String uid,
      {double temp = 37.0, double heartRate = 90.0, double breathing = 30.0}) async {
    await saveToFirebase(uid, temp, heartRate, breathing);
  }

  @override
  void dispose() {
    _vitalsSubscription?.cancel();
    super.dispose();
  }

  Future<void> predictAndNotifyFever(String uid) async {
    try {
      // 1. جلب آخر 120 قراءة من Firebase (باستخدام الكود الذي أرسله زميلك)
      final snapshot = await _db
          .collection('users')
          .doc(uid)
          .collection('vitals_history')
          .orderBy('timestamp', descending: true)
          .limit(120)
          .get();

      if (snapshot.docs.length < 10)
        return; // لا نتنبأ إذا كانت البيانات قليلة جداً

      List<double> lastReadings = snapshot.docs
          .map((doc) => (doc['temp'] as num).toDouble())
          .toList();

      // 2. إرسال الطلب إلى Hugging Face
      final response = await http.post(
        Uri.parse('https://abla-t-baby-care-ai-api.hf.space/predict_fever'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'baby_id': uid,
          'temperatures': lastReadings, // نرسل القائمة المستخرجة
        }),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        bool feverRisk = result['fever_risk'] ?? false;
        String message = result['message'] ?? "Warning: Fever risk detected!";

        // 3. إذا وجد خطر، نستخدم الـ NotificationService لإظهار التنبيه
        if (feverRisk) {
          NotificationService.showInstantNotification(
              "AI Fever Prediction",
              message
          );
        }
      }
    } catch (e) {
      print("AI Prediction Error: $e");
    }
  }
}
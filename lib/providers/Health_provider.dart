import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:babycare/services/notification_service.dart';
import '../models/health_recod.dart'; // تأكدي من صحة اسم الملف Reading model

class Health with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription? _vitalsSubscription;

  // --- Current State Variables ---
  double? temp;
  double? heartRate;
  double? breathing; // سنستخدم هذا للـ SpO2 القادم من الهاردوير
  bool isHardwareConnected = false;

  // --- History Lists ---
  List<Reading> _tempFull = [];
  List<Reading> _heartRateFull = [];
  List<Reading> _o2Full = [];

  List<Reading> get tempFull => _tempFull;
  List<Reading> get heartRateFull => _heartRateFull;
  List<Reading> get o2Full => _o2Full;

  // --- Notification & AI Timers ---
  DateTime? _lastTempNotification;
  DateTime? _lastHeartNotification;
  DateTime? _lastBreathingNotification;
  DateTime? _lastAiCheck;

  // --- 1. Fetch from Hardware (JSON Correction) ---
  Future<void> fetchFromHardware(String ipAddress, String uid) async {
    try {
      // تصحيح الرابط ليكون دائماً موجه للـ JSON data
      String baseUrl = ipAddress.startsWith('http') ? ipAddress : 'http://$ipAddress';
      if (!baseUrl.endsWith('/data')) {
        baseUrl = baseUrl.endsWith('/') ? '${baseUrl}data' : '$baseUrl/data';
      }

      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        // فك تشفير الـ JSON القادم من ESP32
        final Map<String, dynamic> data = json.decode(response.body);
        print("✅ Data Received: $data");

        // تحويل القيم مع التأكد من النوع (Casting)
        double rawTemp = double.tryParse(data['temperatureC']?.toString() ?? "0") ?? 0.0;

        if (rawTemp > 0) {
          temp = rawTemp + 3; // إضافة الـ 3 درجات هنا ✅
        }
        heartRate = double.tryParse(data['heartRate']?.toString() ?? "0");
        breathing = double.tryParse(data['spo2']?.toString() ?? "0"); // نستخدم SpO2 مكان breathing مؤقتاً

        if (temp != null && temp! > 0) {
          isHardwareConnected = true;

          // التحقق من القيم وإرسال تنبيهات
          checkVitalsAndNotify(temp!, heartRate ?? 0, breathing ?? 0);

          // الحفظ في Firebase
          saveToFirebase(uid, temp!, heartRate ?? 0, breathing ?? 0);

          // فحص الذكاء الاصطناعي كل 10 دقائق
          DateTime now = DateTime.now();
          if (_lastAiCheck == null || now.difference(_lastAiCheck!).inMinutes >= 10) {
            predictAndNotifyFever(uid);
            _lastAiCheck = now;
          }
        }
        notifyListeners();
      }
    } catch (e) {
      isHardwareConnected = false;
      notifyListeners();
      print("❌ Hardware Error: $e");
    }
  }

  // --- 2. Live Listener (Firebase) ---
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
        notifyListeners();
      }
    });
  }

  // --- 3. Save to Firebase ---
  Future<void> saveToFirebase(String uid, double t, double hr, double br) async {
    try {
      await _db.collection('users').doc(uid).collection('vitals_history').add({
        'temp': t,
        'heartRate': hr,
        'breathing': br,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("❌ Firebase Save Error: $e");
    }
  }

  // --- 4. Vital Sign Threshold Checks ---
  void checkVitalsAndNotify(double t, double hr, double br) {
    DateTime now = DateTime.now();

    // حرارة الطفل (Normal: 36.5 - 37.5)
    if (t > 38.0 || t < 36.0) {
      if (_lastTempNotification == null || now.difference(_lastTempNotification!).inMinutes >= 5) {
        NotificationService.showInstantNotification("تحذير حرارة", "حرارة الطفل غير طبيعية: $t°C");
        _lastTempNotification = now;
      }
    }

    // نبضات القلب (Normal for babies: 100 - 150)
    if ((hr > 160 || hr < 80) && hr > 0) {
      if (_lastHeartNotification == null || now.difference(_lastHeartNotification!).inMinutes >= 5) {
        NotificationService.showInstantNotification("تحذير نبض", "معدل النبض: $hr BPM");
        _lastHeartNotification = now;
      }
    }
  }

  // --- 5. AI Fever Prediction ---
  Future<void> predictAndNotifyFever(String uid) async {
    try {
      final snapshot = await _db.collection('users').doc(uid).collection('vitals_history')
          .orderBy('timestamp', descending: true).limit(10).get();

      if (snapshot.docs.length < 5) return;

      List<double> lastReadings = snapshot.docs.map((doc) => (doc['temp'] as num).toDouble()).toList();

      final response = await http.post(
        Uri.parse('https://abla-t-baby-care-ai-api.hf.space/predict_fever'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'baby_id': uid, 'temperatures': lastReadings}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['fever_risk'] == true) {
          NotificationService.showInstantNotification("تحليل الذكاء الاصطناعي", result['message'] ?? "خطر حمى محتمل");
        }
      }
    } catch (e) {
      print("⚠️ AI API Offline or Error");
    }
  }

  @override
  void dispose() {
    _vitalsSubscription?.cancel();
    super.dispose();
  }
}
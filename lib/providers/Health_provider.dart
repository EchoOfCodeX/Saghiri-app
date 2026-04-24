import 'package:babycare/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/health_recod.dart'; // تأكدي أن كلاس Reading موجود هنا

class Health with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  StreamSubscription? _vitalsSubscription;
  DateTime now = DateTime.now();
  // متغيرات الحالة الحالية
  double? temp;
  double? heartRate;
  double? breathing;
  bool isHardwareConnected = true;

  // القوائم اللازمة لصفحة التاريخ (History) - النوع Reading يحل مشكلة الـ 12 خطأ
  List<Reading> _tempFull = [];
  List<Reading> _heartRateFull = [];
  List<Reading> _o2Full = [];

  List<Reading> get tempFull => _tempFull;
  List<Reading> get heartRateFull => _heartRateFull;
  List<Reading> get o2Full => _o2Full;

  // توقيت الإشعارات والـ AI لمنع التكرار
  DateTime? _lastTempNotification;
  DateTime? _lastHeartNotification;
  DateTime? _lastBreathingNotification;
  DateTime? _lastAiCheck; // تم نقله هنا ليعمل بشكل صحيح

  // --- 1. دالة استخراج الأرقام من صفحة الـ ESP32 ---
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
          .limit(120)
          .get();

      // تحويل البيانات إلى كائنات Reading (قيمة + وقت)
      _tempFull = snapshot.docs.map((doc) {
        return Reading(
          value: (doc['temp'] as num).toDouble(),
          time: (doc['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList().reversed.toList();

      _heartRateFull = snapshot.docs.map((doc) {
        return Reading(
          value: (doc['heartRate'] as num).toDouble(),
          time: (doc['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList().reversed.toList();

      _o2Full = snapshot.docs.map((doc) {
        return Reading(
          value: (doc['breathing'] as num).toDouble(),
          time: (doc['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );
      }).toList().reversed.toList();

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

          // تشغيل التنبؤ بالذكاء الاصطناعي كل 10 دقائق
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
      print("Problem in hardware communication: $e");
    }
  }

  // --- 4. الاستماع المباشر لـ Firebase ---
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

  // --- 5. فحص الحالات الخطيرة وإرسال الإشعارات العادية ---
  void checkVitalsAndNotify(double t, double hr, double br) {


    if ((t > 38.0 || t < 36.0) && (_lastTempNotification == null || now.difference(_lastTempNotification!).inMinutes >= 5)) {
      NotificationService.showInstantNotification("Abnormal Temperature", "Current: $t°C");
      _lastTempNotification = now;
    }

    if ((hr > 160 || hr < 80) && (_lastHeartNotification == null || now.difference(_lastHeartNotification!).inMinutes >= 5)) {
      NotificationService.showInstantNotification("Heart Rate Alert", "Current: $hr BPM");
      _lastHeartNotification = now;
    }

    if ((br > 60 || br < 20) && (_lastBreathingNotification == null || now.difference(_lastBreathingNotification!).inMinutes >= 5)) {
      NotificationService.showInstantNotification("Respiratory Alert", "Current: $br RPM");
      _lastBreathingNotification = now;
    }
  }

  // --- 6. حفظ البيانات في Firebase ---
  Future<void> saveToFirebase(String uid, double t, double hr, double br) async {
    try {
      await _db.collection('users').doc(uid).collection('vitals_history').add({
        'temp': t,
        'heartRate': hr,
        'breathing': br,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print("Error saving to Firebase: $e");
    }
  }

  // --- 7. التنبؤ بالحمى باستخدام الـ AI ---
  Future<void> predictAndNotifyFever(String uid) async {
    try {
      final snapshot = await _db.collection('users').doc(uid).collection('vitals_history')
          .orderBy('timestamp', descending: true).limit(120).get();

      if (snapshot.docs.length < 10) return;

      List<double> lastReadings = snapshot.docs.map((doc) => (doc['temp'] as num).toDouble()).toList();

      final response = await http.post(
        Uri.parse('https://abla-t-baby-care-ai-api.hf.space/predict_fever'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'baby_id': uid, 'temperatures': lastReadings}),
      ).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);
        if (result['fever_risk'] == true) {
          NotificationService.showInstantNotification("AI Fever Prediction", result['message']);
        }
      }
    } catch (e) {
      print("AI Prediction Error: $e");
    }
  }

  @override
  void dispose() {
    _vitalsSubscription?.cancel();
    super.dispose();
  }
}
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';

import '../services/notification_service.dart';

// ─── نموذج البيانات (Model) ──────────────────────────────────────────────
class Reminder {
  String? id;
  final String reminname;
  final String remindescrption;
  final DateTime date;
  final int categoryColorValue; // تخزين اللون كقيمة رقمية
  final String? groupId;
  bool isDone;

  Reminder({
    this.id,
    required this.reminname,
    required this.remindescrption,
    required this.date,
    required this.categoryColorValue,
    this.groupId,
    this.isDone = false,
  });

  // تحويل البيانات من Firebase (Map) إلى كائن Reminder
  factory Reminder.fromMap(Map<String, dynamic> map, String documentId) {
    return Reminder(
      id: documentId,
      reminname: map['reminname'] ?? '',
      remindescrption: map['remindescrption'] ?? '',
      date: (map['date'] as Timestamp).toDate(),
      categoryColorValue: map['categoryColorValue'] ?? 0xFF000000,
      groupId: map['groupId'],
      isDone: map['isDone'] ?? false,
    );
  }

  // تحويل الكائن إلى Map لحفظه في Firebase
  Map<String, dynamic> toMap() {
    return {
      'reminname': reminname,
      'remindescrption': remindescrption,
      'date': Timestamp.fromDate(date), // تحويل DateTime إلى Timestamp الخاص بـ Firebase
      'categoryColorValue': categoryColorValue,
      'groupId': groupId,
      'isDone': isDone,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}

// ─── المزود (Provider) ──────────────────────────────────────────────────
class ReminderProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<Reminder> _reminders = [];
  StreamSubscription? _subscription;

  List<Reminder> get reminders => _reminders;

  // --- 1. الاستماع للتذكيرات بشكل حي (Stream) ---
  void listenToReminders(String uid) {
    _subscription?.cancel(); // إلغاء أي اشتراك قديم لتوفير الذاكرة

    _subscription = _db
        .collection('users')
        .doc(uid)
        .collection('reminders')
        .orderBy('date', descending: false)
        .snapshots()
        .listen((snapshot) {
      _reminders = snapshot.docs.map((doc) {
        return Reminder.fromMap(doc.data(), doc.id);
      }).toList();

      notifyListeners(); // تحديث كل الصفحات (Home و ReminderPage) فوراً
    }, onError: (e) => print("Error listening to reminders: $e"));
  }

  // --- 2. إضافة تذكير جديد ---
  Future<void> addReminder(String uid, Reminder reminder) async {
    try {
      // حفظ في Firebase
      await _db
          .collection('users')
          .doc(uid)
          .collection('reminders')
          .add(reminder.toMap());

      // --- تفعيل التنبيه تلقائياً عند الإضافة ---
      // نستخدم بيانات الـ reminder نفسه بدلاً من الـ controller
      await NotificationService.scheduleNotification(
        id: reminder.date.millisecondsSinceEpoch ~/ 1000, // رقم فريد يعتمد على الوقت
        title: "Baby Care: ${reminder.reminname}",
        body: "It's time for: ${reminder.remindescrption}",
        scheduledDate: reminder.date, // الوقت المختار والمخزن في الكائن
      );

      print("Reminder and Notification set successfully!");
    } catch (e) {
      print("Error adding reminder or setting notification: $e");
    }
  }
  // --- 3. تحديث حالة التذكير (تم/لم يتم) ---
  Future<void> toggleStatus(String uid, Reminder reminder) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('reminders')
          .doc(reminder.id)
          .update({'isDone': !reminder.isDone});
    } catch (e) {
      print("Error updating status: $e");
    }
  }

  // --- 4. حذف تذكير واحد محدد ---
  Future<void> removeReminder(String uid, String reminderId) async {
    try {
      await _db
          .collection('users')
          .doc(uid)
          .collection('reminders')
          .doc(reminderId)
          .delete();
    } catch (e) {
      print("Error deleting reminder: $e");
    }
  }

  // --- 5. حذف مجموعة تذكيرات (حذف كورس دواء كامل) ---
  Future<void> removeGroupReminders(String uid, String groupId) async {
    try {
      var collection = _db.collection('users').doc(uid).collection('reminders');
      var snapshot = await collection.where('groupId', isEqualTo: groupId).get();

      // نقوم بحذف كل الوثائق التي تنتمي لنفس الـ Group ID
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      print("Error deleting group: $e");
    }
  }

  @override
  void dispose() {
    _subscription?.cancel(); // إغلاق البث عند خروج المستخدم من التطبيق
    super.dispose();
  }
}
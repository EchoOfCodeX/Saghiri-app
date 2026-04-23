import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class BabyInfoProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? childName;
  String? childLastName;
  String? gender;
  DateTime birthDate = DateTime.now();
  List<String> completedVaccines = [];

  // --- حسابات العمر ---
  int get _totalDays => DateTime.now().difference(birthDate).inDays;
  int get ageYears => _totalDays ~/ 365;
  int get ageMonths => (_totalDays % 365) ~/ 30;

  String get readableAge {
    if (_totalDays < 30) return '$_totalDays days';
    if (_totalDays < 365) return '${(_totalDays / 30).floor()} months';
    return '${(_totalDays / 365).floor()} years';
  }

  // --- جدول التطعيمات العالمي (Static Data) ---
  List<String> getVaccinesForMonth(int months) {
    Map<int, List<String>> schedule = {
      0: ["Hepatitis B (Birth dose)"],
      1: ["Hepatitis B (2nd dose)"],
      2: ["DTaP", "IPV", "Hib", "PCV13", "Rotavirus"],
      4: ["DTaP", "IPV", "Hib", "PCV13", "Rotavirus (2nd)"],
      6: ["DTaP", "IPV", "Hib", "PCV13", "Hepatitis B (3rd)"],
      12: ["MMR (1st dose)", "Varicella", "Hepatitis A"],
      18: ["DTaP (4th dose)", "IPV (3rd dose)"],
      24: ["Hepatitis A (2nd dose)"],
    };
    return schedule[months] ?? [];
  }

  // --- 1. جلب البيانات من Firebase ---
  Future<void> fetchBabyData(String uid) async {
    try {
      DocumentSnapshot doc = await _db
          .collection('users')
          .doc(uid.trim())
          .collection('profile')
          .doc('info')
          .get();

      if (doc.exists && doc.data() != null) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        childName = data['childName']?.toString();
        childLastName = data['childLastName']?.toString();
        gender = data['gender']?.toString();

        // جلب قائمة التطعيمات المكتملة
        completedVaccines = List<String>.from(data['completedVaccines'] ?? []);

        if (data['birthDate'] != null) {
          if (data['birthDate'] is String) {
            birthDate = DateTime.parse(data['birthDate']);
          } else if (data['birthDate'] is Timestamp) {
            birthDate = (data['birthDate'] as Timestamp).toDate();
          }
        }
        notifyListeners();
        print("✅ Baby data & vaccines loaded!");
      }
    } catch (e) {
      print("❌ Error fetching baby data: $e");
    }
  }

  // --- 2. حفظ/تحديث البيانات الأساسية في Firebase ---
  Future<void> saveBabyData(String uid) async {
    try {
      await _db
          .collection('users')
          .doc(uid.trim())
          .collection('profile')
          .doc('info')
          .set({
        'childName': childName,
        'childLastName': childLastName,
        'gender': gender,
        'birthDate': birthDate.toIso8601String(),
        'completedVaccines': completedVaccines,
      }, SetOptions(merge: true));

      print("✅ Baby data saved successfully!");
    } catch (e) {
      print("❌ Error saving baby data: $e");
      rethrow;
    }
  }

  // --- 3. إدارة التطعيمات (Check/Uncheck) ---
  Future<void> toggleVaccine(String uid, String vaccineName) async {
    // تحديث محلي سريع للواجهة
    if (completedVaccines.contains(vaccineName)) {
      completedVaccines.remove(vaccineName);
    } else {
      completedVaccines.add(vaccineName);
    }
    notifyListeners();

    try {
      // تحديث Firebase في نفس الوثيقة
      await _db
          .collection('users')
          .doc(uid.trim())
          .collection('profile')
          .doc('info')
          .update({
        'completedVaccines': completedVaccines,
      });
      print("✅ Firebase updated with vaccine: $vaccineName");
    } catch (e) {
      print("❌ Error updating vaccine in Firebase: $e");
    }
  }

  // --- 4. تحديث البيانات محلياً (للـ Forms) ---
  void updateProfile({String? name, String? lastName, String? gender, DateTime? dob}) {
    if (name != null) childName = name;
    if (lastName != null) childLastName = lastName;
    if (gender != null) this.gender = gender;
    if (dob != null) birthDate = dob;
    notifyListeners();
  }

  void clearData() {
    childName = null;
    childLastName = null;
    gender = null;
    birthDate = DateTime.now();
    completedVaccines = [];
    notifyListeners();
  }



}
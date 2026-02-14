import 'package:flutter/material.dart';

// Provider لإدارة معلومات الطفل
class BabyInfoProvider with ChangeNotifier {
  // متغيرات الطفل بنفس أسماء متغيرات صفحاتك
  String childName = '';
  String childLastName = '';
  String gender = '';
  int ageInMonths = 0; // سن الطفل بالشهور

  // دوال لتحديث المتغيرات مع notifyListeners
  void updateChildName(String newName) {
    childName = newName;
    notifyListeners();
  }

  void updateChildLastName(String newLastName) {
    childLastName = newLastName;
    notifyListeners();
  }

  void updateGender(String newGender) {
    gender = newGender;
    notifyListeners();
  }

  void updateAgeInMonths(int newAge) {
    ageInMonths = newAge;
    notifyListeners();
  }
}

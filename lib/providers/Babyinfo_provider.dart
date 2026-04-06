import 'package:flutter/material.dart';

class BabyInfoProvider with ChangeNotifier {
  String ? _childName ;
  String ?_childLastName ;
  String ?_gender = 'girl';
  DateTime ?_birthDate = DateTime(2023, 12, 1); // Default birth date

  // --- Getters ---
  String ?get childName => _childName;
  String ?get childLastName => _childLastName;
  String ?get gender => _gender;
  DateTime ? get birthDate => _birthDate;

  // Automatically calculates age in months based on the current date
  int get ageInMonths {
    final now = DateTime.now();
    return (now.year - _birthDate!.year) * 12 + now.month - _birthDate!.month;
  }

  // Returns a readable string like "1 year 2 months"
  String get readableAge {
    int totalMonths = ageInMonths;
    if (totalMonths < 12) return '$totalMonths month${totalMonths == 1 ? '' : 's'}';

    int years = totalMonths ~/ 12;
    int months = totalMonths % 12;
    return months == 0 ? '$years year' : '$years years, $months months';
  }

  // --- Setters ---
  void updateProfile({
    String? name,
    String? lastName,
    String? gender,
    DateTime? dob,
  }) {
    if (name != null) _childName = name;
    if (lastName != null) _childLastName = lastName;
    if (gender != null) _gender = gender;
    if (dob != null) _birthDate = dob;

    notifyListeners();
    // Hint: You could call a function here to save to SharedPreferences/Database
  }

  // Reset functionality (useful for logout or clearing data)
  void reset() {
    _childName = '';
    _childLastName = '';
    _birthDate = DateTime.now();
    notifyListeners();
  }
}
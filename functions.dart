import 'package:babycare/core/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<Map<String, dynamic>?> getUserInfo() async {
  try {
    // 1. الحصول على المستخدم الحالي
    User? user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      // 2. الوصول للمسار الظاهر في الصورة
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid) // الـ ID الخاص بالمستخدم
          .collection('profile')
          .doc('info') // الوثيقة التي تحتوي على birthDate و gender
          .get();

      if (doc.exists) {
        return doc.data() as Map<String, dynamic>;
      } else {
        print("الوثيقة غير موجودة في Firebase");
        return null;
      }
    } else {
      print("لا يوجد مستخدم مسجل حالياً");
      return null;
    }
  } catch (e) {
    print("خطأ أثناء جلب البيانات: $e");
    return null;
  }
}
Color tempStatus(double temp) {
  if (temp >= 36.5 && temp <= 37.5) {
    return BabyCareColors.normalGreen;
  } else {
    return BabyCareColors.dangerRed ;
  }
}

Color heartStatus(double bpm) {
  if (bpm >= 80 && bpm <= 160) {
    return BabyCareColors.normalGreen; // normal
  } else {
    return BabyCareColors.dangerRed;   //unnormal
  }
}
Color breathStatus(double breaths) {
  if (breaths >= 20 && breaths <= 30) {
    return BabyCareColors.normalGreen; // normal
  } else {
    return BabyCareColors.dangerRed;   // unnormal
  }
}

// function that organize the age
String calculateAge({
  required String yearText,
  required String monthText,
  required String dayText,
}) {
  if (yearText.isEmpty || monthText.isEmpty || dayText.isEmpty) {
    return '';
  }

  try {
    final year = int.parse(yearText.trim());
    final month = int.parse(monthText.trim());
    final day = int.parse(dayText.trim());

    final birthDate = DateTime(year, month, day);
    final now = DateTime.now();
    final difference = now.difference(birthDate);
    final ageInDays = difference.inDays;

    if (ageInDays < 0) return 'Invalid date';

    if (ageInDays < 30) {
      return '$ageInDays days';
    } else if (ageInDays < 365) {
      final months = (ageInDays / 30).floor();
      return '$months month${months > 1 ? 's' : ''}';
    } else {
      final years = (ageInDays / 365).floor();
      final remainingMonths = ((ageInDays % 365) / 30).floor();

      if (remainingMonths > 0) {
        return '$years year${years > 1 ? 's' : ''} '
            '$remainingMonths month${remainingMonths > 1 ? 's' : ''}';
      } else {
        return '$years year${years > 1 ? 's' : ''}';
      }
    }
  } catch (e) {
    return '';
  }
}
  List<String> _getVaccinationsByAge(int months) {
    if (months <= 0) return ["Hepatitis B (Birth dose)"];
    if (months == 1) return ["Hepatitis B (2nd dose)"];
    if (months == 2) return ["DTaP", "IPV", "Hib", "PCV13", "Rotavirus"];
    if (months >= 4 && months < 6) return ["DTaP", "IPV", "Hib", "PCV13", "Rotavirus (2nd doses)"];
    if (months >= 6 && months < 12) return ["Flu vaccine", "Hepatitis B", "DTaP"];
    if (months >= 12) return ["MMR", "Chickenpox", "Hepatitis A"];

    return ["Consult doctor for upcoming vaccines"];
  }


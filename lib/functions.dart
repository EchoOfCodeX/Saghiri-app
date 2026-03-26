import 'package:babycare/core/colors.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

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

int convertAgeTextToMonths(String ageText) {
  if (ageText.isEmpty) return 0;

  final regex = RegExp(r'(\d+)\s*year');
  final regexMonth = RegExp(r'(\d+)\s*month');

  int years = 0;
  int months = 0;

  final yearMatch = regex.firstMatch(ageText);
  final monthMatch = regexMonth.firstMatch(ageText);

  if (yearMatch != null) years = int.parse(yearMatch.group(1)!);
  if (monthMatch != null) months = int.parse(monthMatch.group(1)!);

  return years * 12 + months;
}

String ageDisplay(int ageYear, int ageMonth) {
  if (ageYear == 0) {
    return "$ageMonth month(s)";
  } else if (ageMonth == 0) {
    return "$ageYear year(s)";
  } else {
    return "$ageYear year(s) and $ageMonth month(s)";
  }
}
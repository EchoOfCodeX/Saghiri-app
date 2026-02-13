import 'package:babycare/main.dart';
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

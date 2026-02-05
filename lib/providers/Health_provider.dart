import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Health with ChangeNotifier {
  double? temp;
  double? heartRate;
  double? breathing;

  // Method to update temperature
  void updateTemp(double newTemp) {
    temp = newTemp;
    notifyListeners(); // notify widgets to rebuild
  }
  // Method to update heart rate
  void updateHeartRate(double newRate) {
    heartRate = newRate;
    notifyListeners();
  }
  // Method to update breathing
  void updateBreathing(double newBreathing) {
    breathing = newBreathing;
    notifyListeners();
  }
//  Optional: Update all values at once
  void updateFromAPI(Map<String, double> data) {
  temp = data['temp'];
  heartRate = data['heartRate'];
  breathing = data['breathing'];
  notifyListeners();
  }
}

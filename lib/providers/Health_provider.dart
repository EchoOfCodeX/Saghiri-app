import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Health with ChangeNotifier {

  double? temp;
  double? heartRate;
  double? breathing;

  List<double> tempHistory = [];
  List<double> heartRateHistory = [];
  List<double> breathingHistory = [];

  // ─── Constructor: loads dummy data automatically for testing ──────────────
  Health() {
    _loadDummyData();
  }

  void _loadDummyData() {
    // 30 fake temperature values (°C) — normal range ~36.5 to 38.5
    tempHistory = [
      36.5, 36.7, 37.0, 37.2, 36.9, 36.6, 37.5,
      38.0, 37.8, 37.3, 36.8, 36.5, 37.1, 37.4,
      38.2, 37.6, 36.9, 36.7, 37.0, 37.3, 37.8,
      38.1, 37.5, 37.2, 36.8, 36.6, 37.0, 37.4,
      37.9, 37.1,
    ];

    // 30 fake heart rate values (bpm) — normal range ~60 to 100
    heartRateHistory = [
      72, 75, 78, 80, 76, 73, 85,
      88, 82, 79, 74, 71, 77, 83,
      90, 86, 78, 74, 76, 80, 84,
      89, 83, 79, 75, 72, 77, 81,
      87, 80,
    ].map((e) => e.toDouble()).toList();

    // 30 fake oxygen values (%) — normal range ~95 to 100
    breathingHistory = [
      98.0, 97.5, 98.2, 99.0, 97.8, 98.5, 96.5,
      97.0, 98.3, 99.1, 97.6, 98.8, 97.2, 98.0,
      96.8, 97.5, 98.6, 99.0, 97.4, 98.1, 97.9,
      96.6, 97.3, 98.7, 99.2, 97.7, 98.4, 97.1,
      98.9, 97.8,
    ];

    // Set current values to the last reading
    temp        = tempHistory.last;
    heartRate   = heartRateHistory.last;
    breathing   = breathingHistory.last;
  }


  // Method to update temperature
  void updateTemp(double newTemp) {
    temp = newTemp;
    tempHistory.add(newTemp);
    notifyListeners();
  }
  // Method to update heart rate

  void updateHeartRate(double newRate) {
    heartRate = newRate;
    heartRateHistory.add(newRate);
    notifyListeners();
  }
  // Method to update breathing
  void updateBreathing(double newBreathing) {
    breathing = newBreathing;
    breathingHistory.add(newBreathing);
    notifyListeners();
  }
//  Optional: Update all values at once
  void updateFromAPI(Map<String, double> data) {
    temp = data['temp'];
    heartRate = data['heartRate'];
    breathing = data['breathing'];
    notifyListeners();
  }

  // ─── Call this when backend is ready to clear dummy data ─────────────────
  void clearDummyData() {
    tempHistory.clear();
    heartRateHistory.clear();
    breathingHistory.clear();
    temp      = null;
    heartRate = null;
    breathing = null;
    notifyListeners();
  }

}
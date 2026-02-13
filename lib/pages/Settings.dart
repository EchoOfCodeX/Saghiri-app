import 'package:flutter/material.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  String firstname = "Amina";
  String name = "KH";
  int ageMonth = 8;
  int ageYear = 0;
  String gender = "Girl";

  String ageFunction(int ageYear, int ageMonth) {
    if (ageYear == 0) {
      return "$ageMonth month(s)";
    } else if (ageMonth == 0) {
      return "$ageYear year(s)";
    } else {
      return "$ageYear year(s) and $ageMonth month(s)";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Settings"),
      ),
      body: Center(
        child: Text(
          ageFunction(ageYear, ageMonth),
          style: const TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}

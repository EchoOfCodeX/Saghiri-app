import 'package:flutter/material.dart';
import 'package:babycare/main.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../functions.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  // just information after that we use api
  String firstName = "John";
  String lastName = "Doe";
  int ageYear = 3;
  int ageMonth = 5;
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // we choose now each body because the appbar is fixed for all pages
    Widget currentPage;
    if (_currentIndex == 0) {
      currentPage = const HomeContent();
    } else if (_currentIndex == 1) {
      currentPage = const ReminderPage();
    } else if (_currentIndex == 2) {
      currentPage = const History();
    } else {
      currentPage = const Setting();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: BabyCareColors.primaryGreen,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
        leadingWidth: 80,
        leading: const Padding(
          padding: EdgeInsets.all(5.0),
          child: CircleAvatar(
            radius: 30,
            backgroundImage: AssetImage('assets/lion-avatar.jpg'),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "$firstName $lastName",
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: BabyCareColors.secondGreen,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              "$ageYear Years $ageMonth Months",
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.normal,
                color: BabyCareColors.secondGreen,
              ),
            ),
          ],
        ),
      ),
      body: currentPage,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.grey.shade400,
              width: 1.0,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: true,
          showUnselectedLabels: false,
          selectedFontSize: 14,
          unselectedFontSize: 0,
          selectedIconTheme: const IconThemeData(size: 32),
          selectedItemColor: BabyCareColors.secondGreen,
          unselectedIconTheme: const IconThemeData(size: 22),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.alarm), label: "Reminders"),
            BottomNavigationBarItem(icon: Icon(Icons.history), label: "History"),
            BottomNavigationBarItem(icon: Icon(Icons.settings), label: "Settings"),
          ],
        ),
      ),
    );
  }
}

// Body of home page
class HomeContent extends StatelessWidget {
  final double temp = 37;
  final double heartRate = 119;
  final double breathing = 21;

  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(6.0),
      child: Column(
        children: [
          SizedBox(
            height: 60,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Real-time Vital Signs:",
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 20, fontStyle: FontStyle.italic,color:BabyCareColors.secondGreen),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Temperature
                  _buildCard(
                    context,
                    "Temperature",
                    "$temp °C",
                    FontAwesomeIcons.thermometerThreeQuarters,
                    tempStatus(temp),
                  ),
              const SizedBox(width: 10),
              // Column right: Heart Rate
              _buildCard(
                context,
                "Heart Rate",
                "$heartRate bpm",
                FontAwesomeIcons.heartbeat,
                  heartStatus(heartRate),
              ),
            ],
          ),
          SizedBox(height: 20),
          Center(
            child: _buildCard(context,
                "Breathing",
                "$breathing bpm",
                FontAwesomeIcons.lungs,
                breathStatus(breathing),
            ),
          ),
          SizedBox(
            height: 60,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Reminders of the day :",
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 20, fontStyle: FontStyle.italic,color:BabyCareColors.secondGreen),
              ),
            ),
          ),
          Container(
            color: BabyCareColors.primaryGreen,
            child: SingleChildScrollView(
              child: Column(
                children: reminders.map((r) => _buildReminder(r)).toList(),
              ),
            ),
          )


        ],
      ),
    );
  }

// widget that show the container style
  Widget _buildCard(BuildContext context, String title, String value, IconData icon,Color colorStat ) {
    return Container(
      width: MediaQuery.of(context).size.width * 0.45,
      height: MediaQuery.of(context).size.height * 0.14,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),
              const SizedBox(width: 8),
              Icon(icon, color: BabyCareColors.blueColors, size: 30),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 7),
               Icon(Icons.check_circle, color:colorStat , size: 28),
            ],
          ),
        ],
      ),
    );
  }
}
class ReminderModel {
  final String title;     // العنوان الرئيسي للتذكير
  final String subtitle;  // وصف قصير
  final String type;      // نوع التذكير (دواء، فحص، إلخ)
  ReminderModel({
    required this.title,
    required this.subtitle,
    required this.type,
  });
}
Widget _buildReminder(ReminderModel reminder) {
  return Container(
    margin: EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 5,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // for the title of reminder and subtitle represent the hour
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reminder.title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4),
            Text(
              reminder.subtitle,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),

        // the party of type
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: BabyCareColors.babypink, // background of type
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            reminder.type,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
}

List<ReminderModel> reminders = [
  ReminderModel(
    title: "Give Vitamin",
    subtitle: "At 9:00 AM",
    type: "Health",
  ),
  ReminderModel(
    title: "Doctor Appointment",
    subtitle: "Tomorrow 4:00 PM",
    type: "Checkup",
  ),
  ReminderModel(
    title: "Doctor Appointment",
    subtitle: " 4:00 PM",
    type: "doctor",
  ),
];


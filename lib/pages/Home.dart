
import 'package:flutter/material.dart';
import 'package:babycare/main.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../functions.dart';
import 'package:babycare/providers/Health_provider.dart';
import 'package:babycare/providers/auth_provider.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int ageYear = 3;
  int ageMonth = 5;
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // ✅ Read username from AuthProvider
    final auth = context.watch<AuthProvider>();
    final username = auth.userName ?? 'Guest';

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
            // ✅ Display username from AuthProvider
            Text(
              username,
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
        // ✅ Logout action button
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: BabyCareColors.secondGreen),
            tooltip: 'Logout',
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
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

// Body of home page with Consumer
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(6.0),
      child: Column(
        children: [
          const SizedBox(
            height: 60,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Real-time Vital Signs:",
                textDirection: TextDirection.ltr,
                style: TextStyle(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    color: BabyCareColors.secondGreen),
              ),
            ),
          ),

          // ✅ Consumer to listen to Health provider
          Consumer<Health>(
            builder: (context, health, child) {
              return Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildCard(
                        context,
                        "Temperature",
                        "${health.temp ?? '-'} °C",
                        FontAwesomeIcons.thermometerThreeQuarters,
                        tempStatus(health.temp ?? 0),
                      ),
                      const SizedBox(width: 10),
                      _buildCard(
                        context,
                        "Heart Rate",
                        "${health.heartRate ?? '-'} bpm",
                        FontAwesomeIcons.heartbeat,
                        heartStatus(health.heartRate ?? 0),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: _buildCard(
                      context,
                      "Breathing",
                      "${health.breathing ?? '-'} bpm",
                      FontAwesomeIcons.lungs,
                      breathStatus(health.breathing ?? 0),
                    ),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 60),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Reminders of the day :",
              textDirection: TextDirection.ltr,
              style: TextStyle(
                  fontSize: 20,
                  fontStyle: FontStyle.italic,
                  color: BabyCareColors.secondGreen),
            ),
          ),
          Container(
            color: BabyCareColors.primaryGreen,
            child: Column(
              children: reminders.map((r) => _buildReminder(r)).toList(),
            ),
          )
        ],
      ),
    );
  }

  // Widget to build each vital sign card
  Widget _buildCard(BuildContext context, String title, String value,
      IconData icon, Color colorStat) {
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
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(width: 7),
              Icon(Icons.check_circle, color: colorStat, size: 28),
            ],
          ),
        ],
      ),
    );
  }
}

// Reminder Model
class ReminderModel {
  final String title;
  final String subtitle;
  final String type;

  ReminderModel({
    required this.title,
    required this.subtitle,
    required this.type,
  });
}

// Reminder Widget
Widget _buildReminder(ReminderModel reminder) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              reminder.title,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              reminder.subtitle,
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
        Container(
          padding:
          const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: BabyCareColors.babypink,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            reminder.type,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}

// Sample reminders
List<ReminderModel> reminders = [
  ReminderModel(title: "Give Vitamin", subtitle: "At 9:00 AM", type: "Health"),
  ReminderModel(
      title: "Doctor Appointment",
      subtitle: "Tomorrow 4:00 PM",
      type: "Checkup"),
  ReminderModel(
      title: "Doctor Appointment", subtitle: " 4:00 PM", type: "doctor"),
];

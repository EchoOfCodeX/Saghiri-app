import 'package:flutter/material.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:babycare/pages/Ai.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../functions.dart';
import 'package:babycare/providers/Health_provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart'; // Added this
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/Reminder_provider.dart';
import 'package:babycare/models/reminder_model.dart' as reminder_model;

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;

  @override
  //التحديث التلقائي للقيم الحيوية عند فتح الصفحة و ايقافه عند الخروجapi
  void initState() {
    super.initState();
    // بدء التحديث التلقائي للعلامات الحيوية عند فتح الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final babyId = context.read<BabyInfoProvider>().babyId;
      if (babyId != null) {
        context.read<Health>().startMonitoring(babyId);
      }
    });
  }

  @override
  void dispose() {
    // إيقاف التحديث عند الخروج من الصفحة
    context.read<Health>().stopMonitoring();
    super.dispose();
  }

  //api
  @override
  Widget build(BuildContext context) {
    // ─── Provider Logic for AppBar ──────────────────────────────────────────
    final auth = context.watch<AuthProvider>();
    final babyInfo = context.watch<BabyInfoProvider>();

    // Dynamic calculations from Provider
    int ageYear = babyInfo.ageInMonths ~/ 12;
    int ageMonth = babyInfo.ageInMonths % 12;

    // Navigation Logic
    Widget currentPage;
    if (_currentIndex == 0) {
      currentPage = const HomeContent();
    } else if (_currentIndex == 1) {
      currentPage = const ReminderPage();
    } else if (_currentIndex == 2) {
      currentPage = const History();
    } else if (_currentIndex == 3) {
      currentPage = const Ai();
    } else {
      currentPage = const Setting();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: BabyCareColors.primaryGreen,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
        // 1. Move the Container to the 'leading' property
        leadingWidth: 80,
        leading: Padding(
          padding: const EdgeInsets.only(
            left: 10.0,
          ), // Space from the screen edge
          child: Center(
            child: Container(
              width: 50, // Fixed size for the "frame"
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(
                  0.2,
                ), // Subtle background circle
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
                image: DecorationImage(
                  image: AssetImage(
                    babyInfo.gender == 'girl'
                        ? 'assets/icons/Cat.jpg'
                        : 'assets/lion-avatar.jpg',
                  ),

                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "${babyInfo.childName} ${babyInfo.childLastName}",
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
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: BabyCareColors.secondGreen),
            tooltip: 'Logout',
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/Login');
            },
          ),
        ],
      ),
      body: currentPage,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.grey.shade400, width: 1.0),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: true,
          showUnselectedLabels: false,
          selectedItemColor: BabyCareColors.secondGreen,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(
              icon: Icon(Icons.alarm),
              label: "Reminders",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              label: "History",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.smart_toy_outlined),
              label: "AI",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings),
              label: "Settings",
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Reminder Model (Same as your code) ──────────────────────────────────────

//delet static reminder api
// ─── HomeContent (Your Original Container Styles Preserved) ──────────────────
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  @override //api
  void initState() {
    super.initState();
    // جلب التذكيرات عند فتح الصفحة
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final babyId = context.read<BabyInfoProvider>().babyId;
      if (babyId != null) {
        context.read<ReminderProvider>().fetchReminders(babyId);
      }
    });
  }

  Widget build(BuildContext context) {
    //  جلب التذكيرات من Provider (ديناميكي من السيرفر)api
    final reminders = context.watch<ReminderProvider>().reminders;
    final int doneCount = 0;
    final int totalCount = reminders.length;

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
                style: TextStyle(
                  fontSize: 20,
                  // fontStyle: FontStyle.italic,
                  color: BabyCareColors.secondGreen,
                ),
              ),
            ),
          ),
          Consumer<Health>(
            builder: (context, health, child) {
              return Column(
                children: [
                  Row(
                    // 1. This distributes the cards evenly to the edges
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _buildCard(
                          context,
                          "Temperature",
                          "${health.temp ?? '-'} °C",
                          FontAwesomeIcons.thermometerThreeQuarters,
                          tempStatus(health.temp ?? 0),
                        ),
                      ),
                      const SizedBox(width: 16),

                      // 2. REMOVE the SizedBox(width: 10) that was here
                      Expanded(
                        child: _buildCard(
                          context,
                          "Heart Rate",
                          "${health.heartRate ?? '-'} bmp",
                          FontAwesomeIcons.heartbeat,
                          heartStatus(health.heartRate ?? 0),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),
                  // Breathing card remains centered
                  _buildCard(
                    context,
                    "Breathing",
                    "${health.breathing ?? '-'} rpm",
                    FontAwesomeIcons.lungs,
                    breathStatus(health.breathing ?? 0),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Reminders of the day :",
                style: TextStyle(
                  fontSize: 20,
                  // fontStyle: FontStyle.italic,
                  color: BabyCareColors.secondGreen,
                ),
              ),
              Text("$doneCount / $totalCount done"),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: totalCount == 0 ? 0 : doneCount / totalCount,
              minHeight: 7,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(
                BabyCareColors.secondGreen,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Container(
            color: BabyCareColors.primaryGreen,
            child: Column(
              children: reminders.map((r) => _buildReminderItem(r)).toList(),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  // Your original Checklist Item
  Widget _buildReminderItem(reminder_model.ReminderModel reminder) {
  return GestureDetector(
    onTap: () {},
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.transparent,
          width: 1.5,
        ),
        boxShadow: [BoxShadow(
          color: Colors.black.withOpacity(0.05),
          blurRadius: 5,
          offset: const Offset(0, 3),
        )],
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.transparent,
              border: Border.all(
                color: Colors.grey.shade400,
                width: 2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                reminder.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Text(
                reminder.reminderType,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

  // Your Original Vital Card design (Width and Height preserved)
  Widget _buildCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color colorStat,
  ) {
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
              Icon(icon, color: Color(0xFFF9C5D1), size: 30),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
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

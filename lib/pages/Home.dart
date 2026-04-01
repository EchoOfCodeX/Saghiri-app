import 'package:flutter/material.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:babycare/pages/Ai.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';// استيراد أيقونات FontAwesome
import 'package:provider/provider.dart';
import '../functions.dart';
import 'package:babycare/providers/Health_provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int get ageYear =>
      (context.watch<BabyInfoProvider>().ageInMonths / 12).floor();
  int get ageMonth =>
      context.watch<BabyInfoProvider>().ageInMonths % 12;
  int _currentIndex = 0;

  @override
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

  @override
  Widget build(BuildContext context) {
    // جلب بيانات المستخدم من AuthProvider
    final auth = context.watch<AuthProvider>();
    final username = auth.userName ?? 'Guest';

    // تحديد الصفحة المعروضة حسب الزر المختار
    Widget currentPage;
    if (_currentIndex == 0) {
      currentPage = const HomeContent();
    } else if (_currentIndex == 1) {
      currentPage = const ReminderPage();
    } else if (_currentIndex == 2) {
      currentPage = const History();
    } else if (_currentIndex == 3) {
      currentPage =  const Ai ();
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
        // صورة الطفل (Avatar)
        leadingWidth: 80,
        leading: const Padding(
          padding: EdgeInsets.all(5.0),
          child: CircleAvatar(
            radius: 30,
            backgroundImage: AssetImage('assets/lion-avatar.jpg'),
          ),
        ),
        // اسم المستخدم وعمر الطفل
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
        // زر تسجيل الخروج
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: BabyCareColors.secondGreen),
            tooltip: 'Logout',
            onPressed: () {
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, 'Login');
            },
          ),
        ],
      ),
      body: currentPage,
      // شريط التنقل السفلي
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.grey.shade400, width: 1.0),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          // عند الضغط على أيقونة يتم تغيير الصفحة
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: true,
          showUnselectedLabels: false,
          selectedFontSize: 14,
          unselectedFontSize: 0,
          selectedIconTheme: const IconThemeData(size: 32),
          selectedItemColor: BabyCareColors.secondGreen,
          unselectedIconTheme: const IconThemeData(size: 22),
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home),              label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.alarm),             label: "Reminders"),
            BottomNavigationBarItem(icon: Icon(Icons.history),           label: "History"),
            BottomNavigationBarItem(icon: Icon(Icons.smart_toy_outlined),label: "AI"),
            BottomNavigationBarItem(icon: Icon(Icons.settings),          label: "Settings"),
          ],
        ),
      ),
    );
  }
}

// ─── Reminder Model ───────────────────────────────────────────────────────────
class ReminderModel {
  final String title;
  final String subtitle;
  final String type;
  bool isDone;                          // ← NEW: tracks completion

  ReminderModel({
    required this.title,
    required this.subtitle,
    required this.type,
    this.isDone = false,                // starts as not done
  });
}

// ─── Sample reminders ─────────────────────────────────────────────────────────
List<ReminderModel> reminders = [
  ReminderModel(title: "Give Vitamin",       subtitle: "At 9:00 AM",       type: "Health"),
  ReminderModel(title: "Doctor Appointment", subtitle: "Tomorrow 4:00 PM", type: "Checkup"),
  ReminderModel(title: "Doctor Appointment", subtitle: "4:00 PM",          type: "doctor"),
];

// ─── HomeContent — StatefulWidget to handle checklist taps ───────────────────
class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {

  @override
  Widget build(BuildContext context) {
    // حساب عدد التذكيرات المنجزة
    final int doneCount  = reminders.where((r) => r.isDone).length;
    // إجمالي التذكيرات
    final int totalCount = reminders.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(6.0),
      child: Column(
        children: [

          //  عنوان المؤشرات الحيوية
          const SizedBox(
            height: 60,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Real-time Vital Signs:",
                style: TextStyle(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    color: BabyCareColors.secondGreen),
              ),
            ),
          ),
          // الاستماع لتغيرات بيانات الصحة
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
                  // عنوان التذكيرات مع العداد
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

          const SizedBox(height: 30),

          // ── Reminders header + counter ───────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Reminders of the day :",
                style: TextStyle(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    color: BabyCareColors.secondGreen),
              ),
              Text(
                "$doneCount / $totalCount done",
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: doneCount == totalCount
                      ? BabyCareColors.secondGreen
                      : Colors.grey,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // شريط التقدم
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: totalCount == 0 ? 0 : doneCount / totalCount,
              minHeight: 7,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(
                  BabyCareColors.secondGreen),
            ),
          ),

          const SizedBox(height: 10),

          // ── Checklist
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

  // Tappable reminder checklist item
  Widget _buildReminderItem(ReminderModel reminder) {
    return GestureDetector(
      onTap: () {
        setState(() {
          reminder.isDone = !reminder.isDone;   // toggle on tap
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          // light green tint when done, white when not
          color: reminder.isDone
              ? BabyCareColors.secondGreen.withOpacity(0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: reminder.isDone
                ? BabyCareColors.secondGreen.withOpacity(0.5)
                : Colors.transparent,
            width: 1.5,
          ),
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

            // ── Left: circle checkbox + title + subtitle ────────────
            Row(
              children: [
                // Animated circle checkbox
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: reminder.isDone
                        ? BabyCareColors.secondGreen
                        : Colors.transparent,
                    border: Border.all(
                      color: reminder.isDone
                          ? BabyCareColors.secondGreen
                          : Colors.grey.shade400,
                      width: 2,
                    ),
                  ),
                  child: reminder.isDone
                      ? const Icon(Icons.check, color: Colors.white, size: 18)
                      : null,
                ),

                const SizedBox(width: 12),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        // strikethrough text when done
                        decoration: reminder.isDone
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                        color: reminder.isDone ? Colors.grey : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      reminder.subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: reminder.isDone
                            ? Colors.grey.shade400
                            : Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),



          ],
        ),
      ),
    );
  }

  // ─── Vital sign card (unchanged)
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
              Text(title,
                  style: const TextStyle(fontSize: 18, color: Colors.grey)),
              const SizedBox(width: 8),
              Icon(icon, color: BabyCareColors.blueColors, size: 30),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(width: 7),
              Icon(Icons.check_circle, color: colorStat, size: 28),
            ],
          ),
        ],
      ),
    );
  }
}
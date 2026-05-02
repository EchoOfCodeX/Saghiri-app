import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

// Page Imports
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:babycare/pages/Ai.dart';

// Provider & Core Imports
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/Health_provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/providers/Reminder_provider.dart';
import 'package:babycare/providers/cry_provider.dart';
import 'package:babycare/helpers/cry_tips_helper.dart';
import '../functions.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  int _currentIndex = 0;
  Timer? _vitalsTimer;

  // ── Lifecycle ──────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeData();
      Timer.periodic(Duration(seconds: 10), (timer) {
        final healthProvider = Provider.of<Health>(context, listen: false);
        final user = FirebaseAuth.instance.currentUser;

        if (user != null) {

          healthProvider.fetchFromHardware('192.168.4.1', user.uid);
        }
      });
    });
  }

  void _initializeData() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.user != null) {
      final uid = authProvider.user!.uid;
      context.read<BabyInfoProvider>().fetchBabyData(uid);
      context.read<ReminderProvider>().listenToReminders(uid);

      const String espIp = "192.168.4.1";
      _vitalsTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
        context.read<Health>().fetchFromHardware(espIp, uid);
      });
    }
  }

  @override
  void dispose() {
    _vitalsTimer?.cancel();
    super.dispose();
  }

  // ── Cry / Mic ──────────────────────────────────────────────────────────────

  Future<void> _onMicHold() async {
    final cry = context.read<CryProvider>();
    final granted = await cry.startRecording();
    if (!granted && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Microphone permission required')),
      );
    }
  }

  Future<void> _onMicRelease() async {
    final cry = context.read<CryProvider>();
    try {
      await cry.stopAndAnalyze();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analysis failed: $e')),
        );
      }
    }
  }

  // ── Cry Result Overlay ─────────────────────────────────────────────────────

  Widget _buildResultOverlay(Map<String, dynamic> result) {
    final label      = result['top_label'] as String;
    final confidence = (result['confidence'] as double) * 100;
    final emoji      = CryTipsHelper.getEmoji(label);
    final name       = CryTipsHelper.getDisplayName(label);

    return Positioned(
      bottom: 90,
      right: 16,
      left: 16,
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Cry Analysis',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  GestureDetector(
                    onTap: () => context.read<CryProvider>().dismissResult(),
                    child: const Icon(Icons.close, size: 20, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(emoji, style: const TextStyle(fontSize: 40)),
                  const SizedBox(width: 16),
                  // التعديل هنا: استخدام Expanded لمنع الـ Overflow في النصوص
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          name,
                          softWrap: true, // للسماح للنص بالنزول لسطر جديد إذا كان طويلاً
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: BabyCareColors.secondGreen,
                          ),
                        ),
                        Text(
                          '${confidence.toStringAsFixed(0)}% confidence',
                          style: const TextStyle(color: Colors.grey, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<CryProvider>().dismissResult();
                    setState(() => _currentIndex = 3);
                  },
                  icon: const Icon(Icons.chat_bubble_outline, size: 18),
                  label: const Text(
                    'Ask Chatbot',
                    overflow: TextOverflow.ellipsis, // حماية إضافية للزر
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BabyCareColors.secondGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12), // تحسين شكل الزر
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final babyInfo = context.watch<BabyInfoProvider>();
    final cry      = context.watch<CryProvider>();

    final List<Widget> pages = [
      const HomeContent(),
      const ReminderPage(),
      const History(),
      const Ai(),
      const Setting(),
    ];

    return Scaffold(
      backgroundColor: Colors.white,

      // ── AppBar ─────────────────────────────────────────────────────────────
      appBar: AppBar(
        backgroundColor: BabyCareColors.primaryGreen,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
        leadingWidth: 80,
        leading: Consumer<BabyInfoProvider>(
          builder: (context, babyInfo, child) {
            return Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: Center(
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                    image: DecorationImage(
                      image: AssetImage(
                        babyInfo.gender == 'girl'
                            ? 'assets/Cat.jpg'
                            : 'assets/lion-avatar.jpg',
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        title: Consumer2<AuthProvider, BabyInfoProvider>(
          builder: (context, auth, babyInfo, child) {
            if (babyInfo.childName == null) {
              return const Text(
                "Loading...",
                style: TextStyle(fontSize: 14, color: Colors.white70),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${babyInfo.childName} ${babyInfo.childLastName ?? ''}",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: BabyCareColors.secondGreen,
                  ),
                ),
                Text(
                  babyInfo.readableAge,
                  style: const TextStyle(
                    fontSize: 10,
                    color: BabyCareColors.secondGreen,
                  ),
                ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: BabyCareColors.secondGreen),
            tooltip: 'Logout',
            onPressed: () {
              context.read<BabyInfoProvider>().clearData();
              context.read<AuthProvider>().logout();
              Navigator.pushReplacementNamed(context, '/Login');
            },
          ),
        ],
      ),

      // ── Body with cry overlays ─────────────────────────────────────────────
      body: Stack(
        children: [
          pages[_currentIndex],

          // Dim overlay when result is shown
          if (cry.cryResult != null)
            GestureDetector(
              onTap: () => context.read<CryProvider>().dismissResult(),
              child: Container(color: Colors.black.withOpacity(0.35)),
            ),

          // Cry result card
          if (cry.cryResult != null) _buildResultOverlay(cry.cryResult!),

          // Analyzing spinner
          if (cry.isAnalyzing)
            Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Analyzing cry...'),
                  ],
                ),
              ),
            ),
        ],
      ),

      // ── Bottom Nav ─────────────────────────────────────────────────────────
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
          selectedItemColor: BabyCareColors.secondGreen,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: false,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home),               label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.alarm),              label: "Reminders"),
            BottomNavigationBarItem(icon: Icon(Icons.history),            label: "History"),
            BottomNavigationBarItem(icon: Icon(Icons.smart_toy_outlined), label: "AI"),
            BottomNavigationBarItem(icon: Icon(Icons.settings),           label: "Settings"),
          ],
        ),
      ),

      // ── Mic FAB (hold to record cry) ───────────────────────────────────────

      floatingActionButton: _currentIndex == 0 ?  GestureDetector(
        onLongPressStart: (_) => _onMicHold(),
        onLongPressEnd:   (_) => _onMicRelease(),
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: cry.isRecording
                ? BabyCareColors.normalGreen
                : BabyCareColors.white,
            boxShadow: [
              BoxShadow(
                color: (cry.isRecording
                    ? BabyCareColors.white
                    : BabyCareColors.secondGreen)
                    .withOpacity(0.4),
                blurRadius: cry.isRecording ? 20 : 8,
                spreadRadius: cry.isRecording ? 4 : 0,
              ),
            ],
          ),
          child: Icon(
            cry.isRecording ? Icons.mic : Icons.mic_none,
            color: BabyCareColors.secondGreen,
            size: 28,
          ),
        ),
      ): null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }
}

// ─── HomeContent ──────────────────────────────────────────────────────────────

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  @override
  Widget build(BuildContext context) {
    final rp = context.watch<ReminderProvider>();
    final babyProvider = context.watch<BabyInfoProvider>();
    final auth = context.read<AuthProvider>();
    final health = context.watch<Health>();
    final uid = auth.user?.uid ?? "";

    final todayTasks = rp.reminders.where((r) {
      final now = DateTime.now();
      return r.date.year == now.year &&
          r.date.month == now.month &&
          r.date.day == now.day;
    }).toList();

    final monthlyVaccines =
    babyProvider.getVaccinesForMonth(babyProvider.ageMonths);

    final int doneTasks = todayTasks.where((r) => r.isDone).length;
    final int doneVaccines = monthlyVaccines
        .where((v) => babyProvider.completedVaccines.contains(v))
        .length;
    final int totalDone = doneTasks + doneVaccines;
    final int totalCount = todayTasks.length + monthlyVaccines.length;

    return SingleChildScrollView(
      child: Column(
        children: [

          // ───── الجزء العلوي (أبيض) ─────
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 15.0),
                    child: Text(
                      "Real-time Vital Signs",
                      style: TextStyle(
                        fontSize: 20,
                        color: BabyCareColors.secondGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildCard(
                            context,
                            "Temperature",
                            "${(health.temp) ?? '-'} °C",
                            FontAwesomeIcons.thermometerThreeQuarters,
                            tempStatus(health.temp ?? 0),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildCard(
                            context,
                            "Heart Rate",
                            "${health.heartRate ?? '-'} bpm",
                            FontAwesomeIcons.heartbeat,
                            heartStatus(health.heartRate ?? 0),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildCard(
                      context,
                      "Breathing",
                      "${health.breathing ?? '-'} rpm",
                      FontAwesomeIcons.lungs,
                      breathStatus(health.breathing ?? 0),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),

          // ───── الجزء السفلي (أخضر) ─────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: BabyCareColors.primaryGreen,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(25),
              ),
            ),
            child: Column(
              children: [

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Reminders of today",
                      style: TextStyle(
                        fontSize: 20,
                        color: BabyCareColors.secondGreen,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text("$totalDone / $totalCount done"),
                  ],
                ),

                const SizedBox(height: 8),

                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: totalCount == 0 ? 0 : totalDone / totalCount,
                    minHeight: 7,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      BabyCareColors.secondGreen,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: BabyCareColors.primaryGreen,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: (todayTasks.isEmpty && monthlyVaccines.isEmpty)
                      ? const Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Center(
                      child: Text(
                        "No tasks for today",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                      : Column(
                    children: [
                      ...monthlyVaccines.map(
                            (vax) => _buildItemUI(
                          title: vax,
                          description: "Monthly Vaccination Required",
                          isDone: babyProvider.completedVaccines
                              .contains(vax),
                          onTap: () =>
                              babyProvider.toggleVaccine(uid, vax),
                        ),
                      ),
                      ...todayTasks.map(
                            (r) => _buildItemUI(
                          title: r.reminname,
                          description: r.remindescrption,
                          isDone: r.isDone,
                          onTap: () => context
                              .read<ReminderProvider>()
                              .toggleStatus(uid, r),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

  // ── Unified item widget ────────────────────────────────────────────────────

  Widget _buildItemUI({
    required String title,
    required String description,
    required bool isDone,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDone
              ? BabyCareColors.secondGreen.withOpacity(0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDone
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
          children: [
            // Checkbox circle
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone ? BabyCareColors.secondGreen : Colors.transparent,
                border: Border.all(
                  color: isDone
                      ? BabyCareColors.secondGreen
                      : Colors.grey.shade400,
                  width: 2,
                ),
              ),
              child: isDone
                  ? const Icon(Icons.check, color: Colors.white, size: 18)
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration:
                      isDone ? TextDecoration.lineThrough : null,
                      color: isDone ? Colors.grey : Colors.black,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      color:
                      isDone ? Colors.grey.shade400 : Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Vital card widget ──────────────────────────────────────────────────────

  Widget _buildCard(
      BuildContext context,
      String title,
      String value,
      IconData icon,
      Color colorStat,
      ) {
    final babyInfo = context.read<BabyInfoProvider>();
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
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(width: 8),
              Icon(
                icon,
                color: babyInfo.gender == "girl"
                    ? BabyCareColors.babypink
                    : BabyCareColors.blueColors,
                size: 25,
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(width: 7),
              Icon(Icons.check_circle, color: colorStat, size: 20),
            ],
          ),
        ],
      ),
    );
  }

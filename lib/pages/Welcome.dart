
import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:babycare/core/colors.dart';
import 'package:provider/provider.dart';
// إضافات ضرورية للتحقق من المستخدم
import 'package:firebase_auth/firebase_auth.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';

class Welcome extends StatefulWidget {
  const Welcome({super.key});

  @override
  _WelcomeState createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();

    // 1. إظهار الصورة بعد 4 ثوانٍ
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _opacity = 1.0;
        });
      }
    });

    // 2. التحقق من التوجه (Login أو Home) بعد 8 ثوانٍ
    Future.delayed(const Duration(seconds: 8), () async {
      if (!mounted) return;

      // فنياً: نتحقق من حالة المستخدم المسجل في Firebase
      User? user = FirebaseAuth.instance.currentUser;

      if (user != null) {
        // إذا كان المستخدم مسجلاً دخول مسبقاً:
        // نقوم بجلب بيانات الطفل أولاً لضمان جاهزية الصفحة الرئيسية
        await Provider.of<BabyInfoProvider>(context, listen: false)
            .fetchBabyData(user.uid);

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/Home');
        }
      } else {
        // إذا لم يكن هناك مستخدم مسجل:
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/Login');
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffe0f2e9),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedTextKit(
              animatedTexts: [
                TypewriterAnimatedText(
                  'Welcome',
                  textStyle: const TextStyle(
                    fontSize: 55.0,
                    fontWeight: FontWeight.bold,
                    color: BabyCareColors.secondGreen,
                    shadows: [
                      Shadow(
                        color: BabyCareColors.secondGreen,
                        offset: Offset(2, 2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  cursor: "",
                  speed: const Duration(milliseconds: 200),
                ),
              ],
              isRepeatingAnimation: false,
            ),
            const SizedBox(height: 10),
            AnimatedOpacity(
              opacity: _opacity,
              duration: const Duration(seconds: 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45),
                child: Image.asset(
                  'assets/baby_care.png',
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: MediaQuery.of(context).size.height * 0.5,
                  fit: BoxFit.contain, // لجعل اللوغو يظهر كاملاً دون قص
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
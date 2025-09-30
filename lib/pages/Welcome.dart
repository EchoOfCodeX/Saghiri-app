import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:babycare/pages/Login.dart';
import 'package:babycare/pages/Home.dart';

bool isExit = true;

class Welcome extends StatefulWidget {
  @override
  _WelcomeState createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();

    // بعد 4 ثواني: تظهر الصورة + التوجيه للصفحة المناسبة
    Future.delayed(Duration(seconds: 4), () {
      setState(() {
        _opacity = 1.0;
      });
    });
    Future.delayed(Duration(seconds: 8),(){
      if (isExit == true) {
        Navigator.pushReplacementNamed(context, "Home");
      } else {
        Navigator.pushReplacementNamed(context, "Login");
      }
    });

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffe0f2e9),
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
                    color: Color(0xff004d40),
                    shadows: [
                      Shadow(
                        color: Color(0xff004d40),
                        offset: Offset(2, 2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  cursor: "", // باش يحذف الشرط _
                  speed: Duration(milliseconds: 200),
                ),
              ],
              displayFullTextOnTap: true,
            ),
            const SizedBox(height: 10),
            AnimatedOpacity(
              opacity: _opacity,
              duration: Duration(seconds: 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45),
                child: Image.asset(
                  'assets/baby_care.jpg',
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: MediaQuery.of(context).size.height * 0.5,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

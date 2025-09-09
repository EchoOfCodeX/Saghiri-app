import 'package:flutter/material.dart';
import 'package:animated_text_kit/animated_text_kit.dart';

class Welcome extends StatefulWidget {
  @override
  _WelcomeState createState() => _WelcomeState();
}

class _WelcomeState extends State<Welcome> {
  double _opacity = 0.0;

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(seconds: 4), () {
      setState(() {
        _opacity = 1.0;
      });
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffe0f2e9),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // يخلي النص + الصورة في وسط الشاشة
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
                        color:Color(0xff004d40),
                        offset: Offset(2, 2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
            cursor:"", // I do it for remove this _
                  speed: Duration(milliseconds: 200),
                ),
              ],
              displayFullTextOnTap: true,
            ),

            const SizedBox(height: 10), // مسافة بين النص والصورة

            AnimatedOpacity(
            // الصورة
              opacity: _opacity,
            duration: Duration(seconds: 4),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30), // زوايا مدورة
                child: Image.asset(
                  'assets/baby_care.jpg',
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: MediaQuery.of(context).size.height * 0.5,
                  fit: BoxFit.cover, // يخلي الصورة تملى الحيز وتبان أجمل
                ),
            )
            )
          ],
        ),
      ),
    );
  }
}

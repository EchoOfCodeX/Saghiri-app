
import 'package:flutter/material.dart';
// UI import
import 'package:animated_text_kit/animated_text_kit.dart';// we need it to show the letter one by one
import 'package:babycare/core/colors.dart'; // for colors

//import the packege of provider to cheak if it is exist => go home page or no => go to the log in page
import 'package:provider/provider.dart';
import 'package:babycare/providers/auth_provider.dart';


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

    //after 4 sec the photo appears in the page
    Future.delayed(Duration(seconds: 4), () {
      if (mounted) {
        setState(() {
          _opacity = 1.0;
        });
      }
    });

    //After 8 seconds, it goes to the Home or Login page depending on the status
    Future.delayed(Duration(seconds: 8), () {
      if (!mounted) return;
        final auth = context.read<AuthProvider>();
        // Read authentication information from the provider (like username or token)
        Navigator.pushReplacementNamed(
          context,
          auth.isAuthenticated ? "Home" : "Login",
        );
        // If the user is already authenticated, navigate to the Home page
        // If the user is not authenticated, navigate to the Login page
    });
  }
// in this part the UI building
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
                    color: BabyCareColors.secondGreen,
                    shadows: [
                      Shadow(
                        color:BabyCareColors.secondGreen,
                        offset: Offset(2, 2),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  cursor: "",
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
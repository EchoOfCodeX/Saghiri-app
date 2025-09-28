import 'package:flutter/material.dart';
import 'package:babycare/main.dart';
// Example custom colors (replace with your BabyCareColors)

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _BabyCareHomeState();
}

class _BabyCareHomeState extends State<Home> {
  // Variables defined here (no user input needed)
  String firstName = "John";
  String lastName = "Doe";
  int ageYear = 3;
  int ageMonth = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: BabyCareColors.primaryGreen,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
        leadingWidth: 80, // enough space for the bigger circle
        leading: Padding(
          padding: const EdgeInsets.all(5.0),
          child: CircleAvatar(
            radius: 30, // bigger circular image
            backgroundImage: const AssetImage('assets/lion-avatar.jpg'),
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
      body: const Center(child: Text("Welcome to BabyCare App!")),
    );
  }
}

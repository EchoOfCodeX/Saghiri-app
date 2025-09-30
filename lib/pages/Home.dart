import 'package:flutter/material.dart';
import 'package:babycare/main.dart';
import 'package:babycare/pages/History.dart';
import 'package:babycare/pages/Reminder.dart';
import 'package:babycare/pages/Settings.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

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
  double temp = 37;
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    // we choose now each body because the appbar is fixed for all pages
    Widget currentPage;
    if (_currentIndex == 0) {
      currentPage = HomeContent();
    } else if (_currentIndex == 1) {
      currentPage = Reminder();
    } else if (_currentIndex == 2) {
      currentPage = History();
    } else {
      currentPage = Settings();
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: BabyCareColors.primaryGreen,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),
        leadingWidth: 80,
        leading: Padding(
          padding: const EdgeInsets.all(5.0),
          child: CircleAvatar(
            radius: 30,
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
          selectedIconTheme: IconThemeData(size: 32),
          selectedItemColor: BabyCareColors.secondGreen,
          unselectedIconTheme: IconThemeData(size: 22),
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

//this start the body of home page
class HomeContent extends StatelessWidget {
  final double temp =37;
  final double heartRate =117;
  final double breathing = 18;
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
              style: TextStyle(fontSize: 20, fontStyle: FontStyle.italic),
            ),
          ),
        ),
        Row(
            children: [
              // Temperature Card
              Container(
                width: MediaQuery.of(context).size.width * 0.45,
                height: MediaQuery.of(context).size.height * 0.14,
                decoration: BoxDecoration(
                  color: BabyCareColors.containersColors,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Temperature",
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(width: 8),
                        Icon(FontAwesomeIcons.thermometerThreeQuarters, color: BabyCareColors.blueColors, size: 30),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "$temp °C",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 7),
                        Icon(Icons.check_circle, color: Colors.green, size: 27),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(width: 10),
              // Second container of heart rate
              Container(
                width: MediaQuery.of(context).size.width * 0.45,
                height: MediaQuery.of(context).size.height * 0.14,
                decoration: BoxDecoration(
                  color: BabyCareColors.containersColors,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      spreadRadius: 2,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    )
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Heart Rate",
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(width: 8),
                        Icon(FontAwesomeIcons.heartbeat, color: BabyCareColors.blueColors, size: 30),
                      ],
                    ),
                    SizedBox(height: 5),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "$heartRate bpm",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(width: 7),
                        Icon(Icons.check_circle, color: Colors.green, size: 27),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 40,),
          // for the container of Breathing
          Container(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.50,
              height: MediaQuery.of(context).size.height * 0.14,
              decoration: BoxDecoration(
                color: BabyCareColors.containersColors,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    spreadRadius: 2,
                    blurRadius: 6,
                    offset: Offset(0, 3),
                  )
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Breathing",
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(width: 8),
                      Icon(FontAwesomeIcons.lungs, color: BabyCareColors.blueColors, size: 30),
                    ],
                  ),
                  SizedBox(height: 5),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "$breathing bpm",
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 7),
                      Icon(Icons.check_circle, color: Colors.green, size: 27),
                    ],
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

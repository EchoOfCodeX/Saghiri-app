import 'package:babycare/functions.dart';
import 'package:babycare/main.dart';
import 'package:flutter/material.dart';

class Home extends StatefulWidget {
  @override
  HomeState createState() => HomeState();
}

final String name = "Khoudas";
final String firstName = "Amina";
final int age = 3;
final double temp = 39;
final double heart = 113;
final double breath= 2; // Should be "breath" for breathing rate


class HomeState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    final tempStatus = getTempStatus(temp, age)['message'];
    final tempColor = getTempColor(tempStatus);
    return Scaffold(

      appBar: AppBar(
        toolbarHeight: 120,
        backgroundColor: BabyCareColors.primaryGreen,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
        ), // shape
     /*leadingWidth: 130,
        leading: Padding(
          padding: const EdgeInsets.all(10.0),
         child: Image.asset(
            "assets/duck.jpg",
            height: 100,
            width: 100,
          ),
        ),*/
        actions: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center, // النصوص في الوسط
            children: [
              Text(
                "First name: $firstName",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: BabyCareColors.secondGreen),
              ),
              SizedBox(height: 3),
              Text(
                "Name: $name",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.normal,
                    color: BabyCareColors.secondGreen),
              ),
              SizedBox(height: 3),
              Text(
                "Age: $age",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.normal,
                    color: BabyCareColors.secondGreen),
              ),
            ],
          )
        ],
      ),

      body: Column(
        children: [
          SizedBox(height: MediaQuery.of(context).size.height * 0.03),

          // first row that show temp and heartbeat
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Container for temperature
              Container(
                height: 160,
                width: 160,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xff000000),
                      blurRadius: 8,
                      offset: Offset(2, 4),
                    )
                  ],
                ),
    child:  Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Row(
        children: [
    Icon(Icons.device_thermostat, color: tempColor, size: 32), // أيقونة المحرار
    SizedBox  (width: 1),
    Text(
    "$temp °C",
    style: TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color:  tempColor
    ),
    ),]),
    SizedBox(height: 8),
    Text(
    getTempStatus(temp,age)['message'],
    style: TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color:  tempColor
    ),
      textAlign: TextAlign.center
    ),
    ],
    ),
    ),
    // Container Heartbeat
              Container(
                height: 160,
                width: 160,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: BabyCareColors.normalGreen,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xff000000),
                      blurRadius: 8,
                      offset: Offset(2, 4),
                    )
                  ],
                ),
                child:  Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "$heart bpm",
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "⚠️ Go to the doctor",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 20,),
          Center(
            // container for birth
              child: Container(
                  height: 160,
                  width: 160,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: BabyCareColors.normalGreen,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xff000000),
                        blurRadius: 8,
                        offset: Offset(2, 4),
                      )
                    ],
                  ),
                  child:  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "$breath rpm", // rpm = respirations per minute
                          style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        "⚠️ Go to the doctor",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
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

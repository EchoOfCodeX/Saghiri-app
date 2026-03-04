import 'package:flutter/material.dart';
import 'package:babycare/core/colors.dart';

class Ai extends StatelessWidget {
  const Ai({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.smart_toy_outlined,
            size: 80,
            color: BabyCareColors.secondGreen,
          ),
          SizedBox(height: 16),
          Text(
            "AI Assistant",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: BabyCareColors.secondGreen,
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Coming soon...",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
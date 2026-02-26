import 'package:babycare/main.dart';
import 'package:flutter/material.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:flutter_switch/flutter_switch.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingsState();
}

class _SettingsState extends State<Setting> {
  bool isConnected = true;

  @override
  Widget build(BuildContext context) {
    final babyProvider = context.watch<BabyInfoProvider>();
    Color textColor = BabyCareColors.secondGreen;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Profile Settings :",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BabyCareColors.secondGreen,
              ),
            ),
            const SizedBox(height: 15),

            /// Row 1
            Row(
              children: [
                Expanded(
                  child: _buildCard(
                    context,
                    "First Name",
                    babyProvider.childName,
                    FontAwesomeIcons.baby,
                    textColor,
                        () => _showEditFirstNameDialog(context, babyProvider),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildCard(
                    context,
                    "Last Name",
                    babyProvider.childLastName,
                    FontAwesomeIcons.idCard,
                    textColor,
                        () => _showEditLastNameDialog(context, babyProvider),
                  ),
                ),
              ],
            ),

            /// Row 2
            Row(
              children: [
                Expanded(
                  child: _buildCard(
                    context,
                    "Gender",
                    babyProvider.gender,
                    FontAwesomeIcons.user,
                    textColor,
                        () => _showEditGenderDialog(context, babyProvider),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildCard(
                    context,
                    "Age",
                    "${babyProvider.ageInMonths} months",
                    FontAwesomeIcons.cakeCandles,
                    textColor,
                        () => _showEditAgeDialog(context, babyProvider),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Change Password
            _buildCard(
              context,
              "Change Password",
              "Update your password",
              Icons.lock,
              textColor,
                  () => _showChangePasswordDialog(context),
            ),

            const SizedBox(height: 20),

            // Smart Bracelet Settings
            const Text(
              "Smart Bracelet Settings:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BabyCareColors.secondGreen,
              ),
            ),
            const SizedBox(height: 10),

            // Connection Status Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isConnected ? BabyCareColors.secondGreen : Colors.red,
                  width: 1.5,
                ),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isConnected
                        ? Icons.bluetooth_connected
                        : Icons.bluetooth_disabled,
                    color: BabyCareColors.secondGreen,
                    size: 22,
                  ),
                ),
                title: Text(
                  isConnected ? "Connected" : "Not Connected",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: BabyCareColors.secondGreen,
                  ),
                ),
                trailing: FlutterSwitch(
                  width: 60,
                  height: 30,
                  toggleSize: 25,
                  value: isConnected,
                  activeColor: Colors.green,
                  inactiveColor: Colors.red.shade300,
                  activeText: "ON",
                  inactiveText: "OFF",
                  showOnOff: true,
                  onToggle: (val) {
                    setState(() {
                      isConnected = val;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 15),

            // Battery Level Card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: BabyCareColors.secondGreen.withOpacity(0.3),
                  width: 1.5,
                ),
              ),
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.battery_full,
                    color: BabyCareColors.secondGreen,
                    size: 22,
                  ),
                ),
                title: const Text(
                  "Battery Level",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: BabyCareColors.secondGreen,
                  ),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: BabyCareColors.normalGreen,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "85%",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Popular Questions
            const Text(
              "Popular Questions",
              style: TextStyle(
                color: BabyCareColors.secondGreen,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            ExpansionTile(
              title: const Text("How to connect the bracelet?"),
              children: const [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    "Turn on Bluetooth and press connect from the home screen.",
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: const Text("Why is the bracelet not connecting?"),
              children: const [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    "Make sure Bluetooth is enabled and the bracelet is charged.",
                  ),
                ),
              ],
            ),
            ExpansionTile(
              title: const Text("How to change baby information?"),
              children: const [
                Padding(
                  padding: EdgeInsets.all(12),
                  child: Text(
                    "Go to Settings and edit the baby profile.",
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// =========================
  /// CARD WIDGET
  /// =========================
  Widget _buildCard(
      BuildContext context,
      String title,
      String info,
      IconData icon,
      Color colorWrite,
      VoidCallback onTap,
      ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.12,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: colorWrite.withOpacity(0.8),
              spreadRadius: 1,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                title.toUpperCase(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colorWrite,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(icon, color: colorWrite, size: 16),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      info,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colorWrite,
                      ),
                      overflow: TextOverflow.ellipsis,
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

  /// =========================
  /// DIALOGS
  /// =========================

  void _showEditFirstNameDialog(BuildContext context, BabyInfoProvider provider) {
    TextEditingController controller = TextEditingController(text: provider.childName);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit First Name"),
          content: TextField(controller: controller),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.black)),
            ),
            ElevatedButton(
              onPressed: () {
                provider.updateChildName(controller.text);
                Navigator.pop(context);
              },
              child: const Text("Save", style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  void _showEditLastNameDialog(BuildContext context, BabyInfoProvider provider) {
    TextEditingController controller = TextEditingController(text: provider.childLastName);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Last Name"),
          content: TextField(controller: controller),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.black)),
            ),
            ElevatedButton(
              onPressed: () {
                provider.updateChildLastName(controller.text);
                Navigator.pop(context);
              },
              child: const Text("Save", style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  void _showEditAgeDialog(BuildContext context, BabyInfoProvider provider) {
    TextEditingController controller = TextEditingController(text: provider.ageInMonths.toString());

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Age (months)"),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.black)),
            ),
            ElevatedButton(
              onPressed: () {
                int newAge = int.tryParse(controller.text) ?? 0;
                provider.updateAgeInMonths(newAge);
                Navigator.pop(context);
              },
              child: const Text("Save", style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  void _showEditGenderDialog(BuildContext context, BabyInfoProvider provider) {
    String selectedGender = provider.gender;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Select Gender"),
          content: StatefulBuilder(
            builder: (context, setState) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioListTile<String>(
                    title: const Text("Girl"),
                    value: "girl",
                    groupValue: selectedGender,
                    activeColor: BabyCareColors.babypink,
                    onChanged: (value) {
                      setState(() => selectedGender = value!);
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text("Boy"),
                    value: "boy",
                    groupValue: selectedGender,
                    activeColor: BabyCareColors.blueColors,
                    onChanged: (value) {
                      setState(() => selectedGender = value!);
                    },
                  ),
                ],
              );
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle(color: Colors.black)),
            ),
            ElevatedButton(
              onPressed: () {
                provider.updateGender(selectedGender);
                Navigator.pop(context);
              },
              child: const Text("Save", style: TextStyle(color: Colors.black)),
            ),
          ],
        );
      },
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    TextEditingController oldController = TextEditingController();
    TextEditingController newController = TextEditingController();
    bool _obscureOld = true;
    bool _obscureNew = true;

    showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(builder: (context, setState) {
          return AlertDialog(
            title: const Text("Change Password"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: oldController,
                  obscureText: _obscureOld,
                  cursorColor: Colors.black,
                  decoration: InputDecoration(
                    labelText: "Old Password",
                    labelStyle: const TextStyle(color: Colors.black),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureOld ? Icons.visibility : Icons.visibility_off),
                      onPressed: () {
                        setState(() => _obscureOld = !_obscureOld);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: newController,
                  obscureText: _obscureNew,
                  cursorColor: Colors.black,
                  decoration: InputDecoration(
                    labelText: "New Password",
                    labelStyle: const TextStyle(color: Colors.black),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.black),
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(_obscureNew ? Icons.visibility : Icons.visibility_off),
                      onPressed: () {
                        setState(() => _obscureNew = !_obscureNew);
                      },
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel", style: TextStyle(color: Colors.black)),
              ),
              ElevatedButton(
                onPressed: () {
                  final authProvider = context.read<AuthProvider>();

                  bool success = authProvider.changePassword(
                    oldController.text,
                    newController.text,
                  );

                  if (success) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Password updated successfully")),
                    );
                    Navigator.pop(context);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Old password is incorrect")),
                    );
                  }
                },
                child: const Text("Save", style: TextStyle(color: Colors.black)),
              ),
            ],
          );
        });
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/providers/auth_provider.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingsState();
}

class _SettingsState extends State<Setting> {
  bool isConnected = true;

  // --- دالة المزامنة السحابية ---
  // نستخدمها بعد كل عملية تعديل لترسل البيانات الجديدة لـ Firebase
  Future<void> _syncWithFirebase(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final baby = Provider.of<BabyInfoProvider>(context, listen: false);

    if (auth.user != null) {
      try {
        await baby.saveBabyData(auth.user!.uid);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Cloud Synced ✅"), duration: Duration(seconds: 1)),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error Syncing: $e"), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final babyProvider = context.watch<BabyInfoProvider>();
    final authProvider = context.read<AuthProvider>();
    Color textColor = BabyCareColors.secondGreen;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Profile Settings :",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BabyCareColors.secondGreen),
            ),
            const SizedBox(height: 15),

            Row(
              children: [
                Expanded(child: _buildCard(context, "First Name", babyProvider.childName ?? "baby", FontAwesomeIcons.baby, textColor, () => _showEditFirstNameDialog(context, babyProvider))),
                const SizedBox(width: 10),
                Expanded(child: _buildCard(context, "Last Name", babyProvider.childLastName ?? "baby", FontAwesomeIcons.idCard, textColor, () => _showEditLastNameDialog(context, babyProvider))),
              ],
            ),

            Row(
              children: [
                Expanded(child: _buildCard(context, "Gender", babyProvider.gender ?? "gender", FontAwesomeIcons.user, textColor, () => _showEditGenderDialog(context, babyProvider))),
                const SizedBox(width: 10),
                Expanded(child: _buildCard(context, "Age", babyProvider.readableAge, FontAwesomeIcons.cakeCandles, textColor, () => _showEditAgeDialog(context, babyProvider))),
              ],
            ),

            const SizedBox(height: 10),

            _buildCard(
              context,
              "Change Password",
              "Update your security",
              Icons.lock,
              textColor,
                  () => _showChangePasswordDialog(context, authProvider),
            ),

            const SizedBox(height: 25),
            const Text("Smart Bracelet Settings:", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: BabyCareColors.secondGreen)),
            const SizedBox(height: 10),

            _buildStatusTile(
              icon: isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
              title: isConnected ? "Connected" : "Not Connected",
              trailing: Switch(value: isConnected, activeColor: Colors.green, onChanged: (val) => setState(() => isConnected = val)),
              borderColor: isConnected ? BabyCareColors.secondGreen : Colors.red,
            ),

            const SizedBox(height: 10),

            _buildStatusTile(
              icon: Icons.battery_full,
              title: "Battery Level",
              trailing: const Text("85%", style: TextStyle(fontWeight: FontWeight.bold, color: BabyCareColors.secondGreen)),
              borderColor: BabyCareColors.secondGreen.withOpacity(0.2),
            ),

            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () => _showLogoutDialog(context, authProvider),
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widgets البناء ---

  Widget _buildStatusTile({required IconData icon, required String title, required Widget trailing, required Color borderColor}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: ListTile(
        leading: Icon(icon, color: BabyCareColors.secondGreen),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: BabyCareColors.secondGreen)),
        trailing: trailing,
      ),
    );
  }

  Widget _buildCard(BuildContext context, String title, String info, IconData icon, Color colorWrite, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: colorWrite.withOpacity(0.2), spreadRadius: 1, blurRadius: 4, offset: const Offset(0, 2))],
        ),
        margin: const EdgeInsets.only(bottom: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(title.toUpperCase(), style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: colorWrite)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: colorWrite, size: 16),
                const SizedBox(width: 8),
                Text(info, style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: colorWrite)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- دوال التعديل مع المزامنة ---

  void _showEditFirstNameDialog(BuildContext context, BabyInfoProvider provider) {
    TextEditingController controller = TextEditingController(text: provider.childName);
    _showBaseEditDialog(context, "First Name", controller, (val) => provider.updateProfile(name: val));
  }

  void _showEditLastNameDialog(BuildContext context, BabyInfoProvider provider) {
    TextEditingController controller = TextEditingController(text: provider.childLastName);
    _showBaseEditDialog(context, "Last Name", controller, (val) => provider.updateProfile(lastName: val));
  }

  void _showEditAgeDialog(BuildContext context, BabyInfoProvider provider) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: provider.birthDate,
      firstDate: DateTime(2021),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      provider.updateProfile(dob: picked);
      await _syncWithFirebase(context); // مزامنة فورية
    }
  }

  void _showEditGenderDialog(BuildContext context, BabyInfoProvider provider) {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text("Select Gender"),
        children: [
          SimpleDialogOption(onPressed: () async {
            provider.updateProfile(gender: "girl");
            await _syncWithFirebase(context);
            Navigator.pop(context);
          }, child: const Text("Girl")),
          SimpleDialogOption(onPressed: () async {
            provider.updateProfile(gender: "boy");
            await _syncWithFirebase(context);
            Navigator.pop(context);
          }, child: const Text("Boy")),
        ],
      ),
    );
  }

  void _showBaseEditDialog(BuildContext context, String title, TextEditingController controller, Function(String) onSave) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Edit $title"),
        content: TextField(controller: controller, decoration: InputDecoration(hintText: "Enter $title")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () async {
                onSave(controller.text); // تحديث الـ Provider
                await _syncWithFirebase(context); // تحديث الـ Firebase
                Navigator.pop(context);
              },
              child: const Text("Save")
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthProvider auth) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Stay")),
          TextButton(onPressed: () { auth.logout(); Navigator.pushReplacementNamed(context, '/Login'); }, child: const Text("Logout", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, AuthProvider auth) {
    TextEditingController passController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Change Password"),
        content: TextField(controller: passController, obscureText: true, decoration: const InputDecoration(hintText: "New password (min 6 chars)")),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
              onPressed: () async {
                if (passController.text.length < 6) return;
                String? error = await auth.changePassword(passController.text);
                if (error == null) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password Updated")));
                }
              },
              child: const Text("Update")
          ),
        ],
      ),
    );
  }
}
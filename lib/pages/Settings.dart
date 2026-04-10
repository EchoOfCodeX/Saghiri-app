import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import '../providers/auth_provider.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingsState();
}

class _SettingsState extends State<Setting> {
  // Bluetooth status state
  bool isConnected = true;

  @override
  Widget build(BuildContext context) {
    // Listen to the BabyInfoProvider for data updates
    final babyProvider = context.watch<BabyInfoProvider>();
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
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BabyCareColors.secondGreen,
              ),
            ),
            const SizedBox(height: 15),

            /// Row 1: First Name and Last Name
            Row(
              children: [
                Expanded(
                  child: _buildCard(
                    context,
                    "First Name",
                    babyProvider.childName ?? "baby",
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
                    babyProvider.childLastName ?? "baby",
                    FontAwesomeIcons.idCard,
                    textColor,
                        () => _showEditLastNameDialog(context, babyProvider),
                  ),
                ),
              ],
            ),

            /// Row 2: Gender and Age (Calculated in full words)
            Row(
              children: [
                Expanded(
                  child: _buildCard(
                    context,
                    "Gender",
                    babyProvider.gender ?? "gender",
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
                    babyProvider.readableAge, // Displays "X years Y months"
                    FontAwesomeIcons.cakeCandles,
                    textColor,
                        () => _showEditAgeDialog(context, babyProvider),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            /// Change Password Card
            _buildCard(
              context,
              "Change Password",
              "Update your password",
              Icons.lock,
              textColor,
                  () => _showChangePasswordDialog(context),
            ),

            const SizedBox(height: 20),

            const Text(
              "Smart Bracelet Settings:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BabyCareColors.secondGreen,
              ),
            ),

            const SizedBox(height: 10),

            /// Bracelet Connection Status Container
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
                leading: Icon(
                  isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
                  color: BabyCareColors.secondGreen,
                  size: 22,
                ),
                title: Text(
                  isConnected ? "Connected" : "Not Connected",
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: BabyCareColors.secondGreen,
                  ),
                ),
                trailing: SizedBox(
                  width: 60,
                  child: Switch(
                    value: isConnected,
                    activeColor: Colors.green,
                    onChanged: (val) {
                      setState(() => isConnected = val);
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// Battery Level Container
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
                leading: const Icon(
                  Icons.battery_full,
                  color: BabyCareColors.secondGreen,
                  size: 22,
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

            /// Popular Questions Section
            const Text(
              "Popular Questions",
              style: TextStyle(
                color: BabyCareColors.secondGreen,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildFAQ("How to connect the bracelet?", "Turn on Bluetooth and press connect from the home screen."),
            _buildFAQ("Why is the bracelet not connecting?", "Make sure Bluetooth is enabled and the bracelet is charged."),
            _buildFAQ("How to change baby information?", "Go to Settings and edit the baby profile."),
          ],
        ),
      ),
    );
  }

  /// CARD WIDGET: Kept your original design, shadow, and formula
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

  /// FAQ Component
  Widget _buildFAQ(String title, String content) {
    return ExpansionTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(content),
        ),
      ],
    );
  }

  /// --- Dialog Functions ---

  void _showEditFirstNameDialog(BuildContext context, BabyInfoProvider provider) {
    TextEditingController controller = TextEditingController(text: provider.childName ?? "baby");
    _showBaseEditDialog(context, "Edit First Name", controller, (val) => provider.updateProfile(name: val));
  }

  void _showEditLastNameDialog(BuildContext context, BabyInfoProvider provider) {
    TextEditingController controller = TextEditingController(text: provider.childLastName ?? "baby");
    _showBaseEditDialog(context, "Edit Last Name", controller, (val) => provider.updateProfile(lastName: val));
  }

  void _showEditAgeDialog(BuildContext context, BabyInfoProvider provider) async {
    // Uses Calendar Picker to update the birthDate stored in Provider
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: provider.birthDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: BabyCareColors.secondGreen),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      provider.updateProfile(dob: picked);
    }
  }

  void _showEditGenderDialog(BuildContext context, BabyInfoProvider provider) {
    String? selectedGender = provider.gender;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Select Gender"),
        content: StatefulBuilder(
          builder: (context, setLocalState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<String>(
                title: const Text("Girl"),
                value: "girl",
                groupValue: selectedGender,
                activeColor: BabyCareColors.secondGreen,
                onChanged: (value) => setLocalState(() => selectedGender = value!),
              ),
              RadioListTile<String>(
                title: const Text("Boy"),
                value: "boy",
                groupValue: selectedGender,
                activeColor: BabyCareColors.secondGreen,
                onChanged: (value) => setLocalState(() => selectedGender = value!),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              provider.updateProfile(gender: selectedGender);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  // Base dialog to reduce code repetition
  void _showBaseEditDialog(BuildContext context, String title, TextEditingController controller, Function(String) onSave) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () {
              onSave(controller.text);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context) {
    TextEditingController oldController = TextEditingController();
    TextEditingController newController = TextEditingController();
    bool obscureOld = true;
    bool obscureNew = true;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setLocalState) => AlertDialog(
          title: const Text("Change Password"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: oldController,
                obscureText: obscureOld,
                decoration: InputDecoration(
                  labelText: "Old Password",
                  suffixIcon: IconButton(
                    icon: Icon(obscureOld ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setLocalState(() => obscureOld = !obscureOld),
                  ),
                ),
              ),
              TextField(
                controller: newController,
                obscureText: obscureNew,
                decoration: InputDecoration(
                  labelText: "New Password",
                  suffixIcon: IconButton(
                    icon: Icon(obscureNew ? Icons.visibility : Icons.visibility_off),
                    onPressed: () => setLocalState(() => obscureNew = !obscureNew),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(//api تغيير كلمة المرور في ال authProvider
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel",
                    style: TextStyle(color: Colors.black))),
            ElevatedButton (
              onPressed: () async{
                final authProvider = context.read<AuthProvider>();
                // تغيير كلمة المرور :
                final success = await authProvider.changePassword(
                oldPassword: oldController.text,
                newPassword: newController.text,
                  );
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Password updated")));
                  Navigator.pop(context);
                }
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }
}
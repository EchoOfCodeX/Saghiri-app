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

  // ── Firebase sync helper ───────────────────────────────────────────────────
  Future<void> _syncWithFirebase(BuildContext context) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final baby = Provider.of<BabyInfoProvider>(context, listen: false);

    if (auth.user != null) {
      try {
        await baby.saveBabyData(auth.user!.uid);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Cloud Synced ✅"),
              duration: Duration(seconds: 1),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text("Error Syncing: $e"),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final babyProvider = context.watch<BabyInfoProvider>();
    final authProvider = context.read<AuthProvider>();
    const Color textColor = BabyCareColors.secondGreen;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Profile Settings ─────────────────────────────────────────────
            const Text(
              "Profile Settings :",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BabyCareColors.secondGreen,
              ),
            ),
            const SizedBox(height: 15),

            // Row 1: First Name & Last Name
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

            // Row 2: Gender & Age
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
                    babyProvider.readableAge,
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
              "Update your security",
              Icons.lock,
              textColor,
                  () => _showChangePasswordDialog(context, authProvider),
            ),

            const SizedBox(height: 25),

            // ── Smart Bracelet Settings ──────────────────────────────────────
            const Text(
              "Smart Bracelet Settings:",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: BabyCareColors.secondGreen,
              ),
            ),
            const SizedBox(height: 10),

            // Connection status tile
            _buildStatusTile(
              icon: isConnected
                  ? Icons.bluetooth_connected
                  : Icons.bluetooth_disabled,
              title: isConnected ? "Connected" : "Not Connected",
              borderColor: isConnected
                  ? BabyCareColors.secondGreen
                  : BabyCareColors.dangerRed,
              trailing: Switch(
                value: isConnected,
                activeColor: BabyCareColors.normalGreen,
                onChanged: (val) => setState(() => isConnected = val),
              ),
            ),

            const SizedBox(height: 10),

            // Battery level tile
            _buildStatusTile(
              icon: Icons.battery_full,
              title: "Battery Level",
              borderColor: BabyCareColors.secondGreen.withOpacity(0.3),
              trailing: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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

            const SizedBox(height: 20),

            // ── Popular Questions ────────────────────────────────────────────
            const Text(
              "Popular Questions",
              style: TextStyle(
                color: BabyCareColors.secondGreen,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            _buildFAQ(
              "How to connect the bracelet?",
              "Turn on Bluetooth and press connect from the home screen.",
            ),
            _buildFAQ(
              "Why is the bracelet not connecting?",
              "Make sure Bluetooth is enabled and the bracelet is charged.",
            ),
            _buildFAQ(
              "How to change baby information?",
              "Go to Settings and edit the baby profile.",
            ),

            const SizedBox(height: 30),

            // ── Logout Button ────────────────────────────────────────────────
            ElevatedButton.icon(
              onPressed: () => _showLogoutDialog(context, authProvider),
              icon: const Icon(Icons.logout),
              label: const Text("Logout"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade400,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ── Reusable Widgets ───────────────────────────────────────────────────────

  /// Info card with shadow — uses File 1 layout (left-aligned, padding-based)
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

  /// Bracelet status tile — extracted helper from File 2
  Widget _buildStatusTile({
    required IconData icon,
    required String title,
    required Widget trailing,
    required Color borderColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
      ),
      child: ListTile(
        leading: Icon(icon, color: BabyCareColors.secondGreen, size: 22),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: BabyCareColors.secondGreen,
          ),
        ),
        trailing: trailing,
      ),
    );
  }

  /// FAQ accordion
  Widget _buildFAQ(String title, String content) {
    return ExpansionTile(
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w500)),
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(content),
        ),
      ],
    );
  }

  // ── Dialog Functions ───────────────────────────────────────────────────────

  void _showEditFirstNameDialog(
      BuildContext context, BabyInfoProvider provider) {
    final controller =
    TextEditingController(text: provider.childName ?? "baby");
    _showBaseEditDialog(
      context,
      "First Name",
      controller,
          (val) => provider.updateProfile(name: val),
    );
  }

  void _showEditLastNameDialog(
      BuildContext context, BabyInfoProvider provider) {
    final controller =
    TextEditingController(text: provider.childLastName ?? "baby");
    _showBaseEditDialog(
      context,
      "Last Name",
      controller,
          (val) => provider.updateProfile(lastName: val),
    );
  }

  void _showEditAgeDialog(
      BuildContext context, BabyInfoProvider provider) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: provider.birthDate,
      firstDate: DateTime(2021),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
                primary: BabyCareColors.secondGreen),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      provider.updateProfile(dob: picked);
      await _syncWithFirebase(context);
    }
  }

  void _showEditGenderDialog(
      BuildContext context, BabyInfoProvider provider) {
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
                onChanged: (value) =>
                    setLocalState(() => selectedGender = value!),
              ),
              RadioListTile<String>(
                title: const Text("Boy"),
                value: "boy",
                groupValue: selectedGender,
                activeColor: BabyCareColors.secondGreen,
                onChanged: (value) =>
                    setLocalState(() => selectedGender = value!),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              provider.updateProfile(gender: selectedGender);
              await _syncWithFirebase(context);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  /// Base text-field dialog — syncs to Firebase on save
  void _showBaseEditDialog(
      BuildContext context,
      String title,
      TextEditingController controller,
      Function(String) onSave,
      ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Edit $title"),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(hintText: "Enter $title"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              onSave(controller.text);
              await _syncWithFirebase(context);
              Navigator.pop(context);
            },
            child: const Text("Save"),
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
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Stay")),
          TextButton(
            onPressed: () {
              auth.logout();
              Navigator.pushReplacementNamed(context, '/Login');
            },
            child: const Text("Logout",
                style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  /// Change password — File 1's two-field (old + new) UX, File 2's async API
  void _showChangePasswordDialog(
      BuildContext context, AuthProvider auth) {
    final oldController = TextEditingController();
    final newController = TextEditingController();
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
                    icon: Icon(obscureOld
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () =>
                        setLocalState(() => obscureOld = !obscureOld),
                  ),
                ),
              ),
              TextField(
                controller: newController,
                obscureText: obscureNew,
                decoration: InputDecoration(
                  labelText: "New Password",
                  suffixIcon: IconButton(
                    icon: Icon(obscureNew
                        ? Icons.visibility
                        : Icons.visibility_off),
                    onPressed: () =>
                        setLocalState(() => obscureNew = !obscureNew),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () async {
                if (newController.text.length < 6) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content:
                        Text("Password must be at least 6 characters")),
                  );
                  return;
                }
                final String? error =
                await auth.changePassword(newController.text);
                if (error == null) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Password Updated ✅")),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text(error),
                        backgroundColor: Colors.red),
                  );
                }
              },
              child: const Text("Update"),
            ),
          ],
        ),
      ),
    );
  }
}
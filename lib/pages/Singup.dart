import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _childNameController = TextEditingController();
  final _childLastNameController = TextEditingController();
  final _passController = TextEditingController();
  final _yearController = TextEditingController();
  final _monthController = TextEditingController();
  final _dayController = TextEditingController();

  String? _gender;
  bool _isLoading = false;

  Future<void> _handleSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select gender")));
      return;
    }

    // --- منطق التحقق من العمر (أقل من 3 سنوات) ---
    try {
      final dob = DateTime(
        int.parse(_yearController.text.trim()),
        int.parse(_monthController.text.trim()),
        int.parse(_dayController.text.trim()),
      );

      final now = DateTime.now();
      final ageInDays = now.difference(dob).inDays;
      final threeYearsInDays = 3 * 365;

      if (ageInDays > threeYearsInDays || dob.isAfter(now)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Invalid Date: App is for babies under 3 years old only"),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      final authProvider = context.read<AuthProvider>();
      final babyProvider = context.read<BabyInfoProvider>();

      String? error = await authProvider.signUp(
        email: _emailController.text.trim(),
        password: _passController.text,
      );

      if (error == null) {
        final String uid = authProvider.user!.uid;

        babyProvider.updateProfile(
          name: _childNameController.text.trim(),
          lastName: _childLastNameController.text.trim(),
          gender: _gender,
          dob: dob,
        );

        await babyProvider.saveBabyData(uid);

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/Home');
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red));
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a valid date")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BabyCareColors.primaryGreen,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 60),
              const Text(
                "Create Account",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: BabyCareColors.secondGreen),
              ),
              const SizedBox(height: 30),

              TextFormField(controller: _emailController, decoration: _inputDeco("Parent's Email", Icons.email)),
              const SizedBox(height: 15),

              TextFormField(controller: _childNameController, decoration: _inputDeco("Baby Name", Icons.child_care)),
              const SizedBox(height: 15),

              TextFormField(controller: _childLastNameController, decoration: _inputDeco("Family Name", Icons.family_restroom)),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(child: TextFormField(controller: _dayController, keyboardType: TextInputType.number, decoration: _inputDeco("Day", null))),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(controller: _monthController, keyboardType: TextInputType.number, decoration: _inputDeco("Month", null))),
                  const SizedBox(width: 8),
                  Expanded(child: TextFormField(controller: _yearController, keyboardType: TextInputType.number, decoration: _inputDeco("Year", null))),
                ],
              ),
              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                items: const [
                  DropdownMenuItem(value: "girl", child: Text("Girl")),
                  DropdownMenuItem(value: "boy", child: Text("Boy"))
                ],
                onChanged: (v) => _gender = v,
                decoration: _inputDeco("Gender", Icons.transgender),
                dropdownColor: Colors.white,
              ),
              const SizedBox(height: 15),

              TextFormField(controller: _passController, obscureText: true, decoration: _inputDeco("Password", Icons.lock)),
              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BabyCareColors.secondGreen,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Sign Up", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),

              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Already have an account? Login", style: TextStyle(color: BabyCareColors.secondGreen)),
              )
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDeco(String hint, IconData? icon) {
    return InputDecoration(
      prefixIcon: icon != null ? Icon(icon, color: BabyCareColors.secondGreen) : null,
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    );
  }
}
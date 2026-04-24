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

  // Controllers
  final _emailController = TextEditingController();
  final _childNameController = TextEditingController();
  final _childLastNameController = TextEditingController();
  final _passController = TextEditingController();
  final _yearController = TextEditingController();
  final _monthController = TextEditingController();
  final _dayController = TextEditingController();

  String? _gender;
  bool _isLoading = false;
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _childNameController.dispose();
    _childLastNameController.dispose();
    _passController.dispose();
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    super.dispose();
  }

  // --- منطق حساب العمر وعرضه ---
  String _calculateAgeDisplay() {
    final yearText = _yearController.text.trim();
    final monthText = _monthController.text.trim();
    final dayText = _dayController.text.trim();

    if (yearText.isEmpty || monthText.isEmpty || dayText.isEmpty) return '';

    try {
      final dob = DateTime(int.parse(yearText), int.parse(monthText), int.parse(dayText));
      final now = DateTime.now();
      final ageInDays = now.difference(dob).inDays;

      if (ageInDays < 0) return 'Invalid date';
      if (ageInDays < 30) return '$ageInDays days';
      if (ageInDays < 365) return '${(ageInDays / 30).floor()} months';
      return '${(ageInDays / 365).floor()} years';
    } catch (e) {
      return '';
    }
  }

  // --- منطق إنشاء الحساب ---
  Future<void> _handleSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_gender == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please select gender")));
      return;
    }

    try {
      final dob = DateTime(
        int.parse(_yearController.text.trim()),
        int.parse(_monthController.text.trim()),
        int.parse(_dayController.text.trim()),
      );

      final now = DateTime.now();
      final ageInDays = now.difference(dob).inDays;
      const threeYearsInDays = 3 * 365;

      // التأكد من أن الطفل أقل من 3 سنوات
      if (ageInDays > threeYearsInDays || dob.isAfter(now)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Invalid Date: App is for babies under 3 years old only"),
            backgroundColor: BabyCareColors.dangerRed,
          ),
        );
        return;
      }

      setState(() => _isLoading = true);

      final authProvider = context.read<AuthProvider>();
      final babyProvider = context.read<BabyInfoProvider>();

      // 1. إنشاء الحساب في Firebase Auth
      String? error = await authProvider.signUp(
        email: _emailController.text.trim(),
        password: _passController.text,
      );

      if (error == null) {
        final String uid = authProvider.user!.uid;

        // 2. تحديث بيانات الطفل محلياً وفي Firestore
        babyProvider.updateProfile(
          name: _childNameController.text.trim(),
          lastName: _childLastNameController.text.trim(),
          gender: _gender,
          dob: dob,
        );

        await babyProvider.saveBabyData(uid);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Welcome to Saghiri!'), backgroundColor: BabyCareColors.secondGreen),
          );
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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 40),
                const Text('Baby Care',
                    style: TextStyle(color: BabyCareColors.secondGreen, fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                const Text("Create your baby's profile",
                    style: TextStyle(color: BabyCareColors.secondGreen, fontSize: 16)),
                const SizedBox(height: 35),

                // Email
                TextFormField(
                  controller: _emailController,
                  decoration: _inputDecoration(icon: Icons.email, hint: "Parent's Email"),
                  validator: (v) => v == null || !v.contains('@') ? "Enter a valid email" : null,
                ),
                const SizedBox(height: 15),

                // Baby Name
                TextFormField(
                  controller: _childNameController,
                  decoration: _inputDecoration(icon: Icons.child_care, hint: "Baby Name"),
                  validator: (v) => v == null || v.isEmpty ? "Enter baby name" : null,
                ),
                const SizedBox(height: 15),

                // Family Name
                TextFormField(
                  controller: _childLastNameController,
                  decoration: _inputDecoration(icon: Icons.family_restroom, hint: "Family Name"),
                  validator: (v) => v == null || v.isEmpty ? "Enter family name" : null,
                ),
                const SizedBox(height: 15),

                // Birthday Section (صندوق التاريخ الجمالي)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9), borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(children: [
                        Icon(Icons.cake, color: BabyCareColors.secondGreen),
                        SizedBox(width: 8),
                        Text('Date of Birth', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600))
                      ]),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(child: TextFormField(controller: _dayController, keyboardType: TextInputType.number, decoration: _innerDateDeco('Day'), onChanged: (v) => setState(() {}))),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _monthController, keyboardType: TextInputType.number, decoration: _innerDateDeco('Month'), onChanged: (v) => setState(() {}))),
                          const SizedBox(width: 8),
                          Expanded(child: TextFormField(controller: _yearController, keyboardType: TextInputType.number, decoration: _innerDateDeco('Year'), onChanged: (v) => setState(() {}))),
                        ],
                      ),
                      if (_calculateAgeDisplay().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text('Age: ${_calculateAgeDisplay()}',
                              style: const TextStyle(color: BabyCareColors.secondGreen, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 15),

                // Gender
                DropdownButtonFormField<String>(
                  items: const [
                    DropdownMenuItem(value: "girl", child: Text("Girl")),
                    DropdownMenuItem(value: "boy", child: Text("Boy"))
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                  decoration: _inputDecoration(icon: Icons.transgender, hint: "Gender"),
                  validator: (v) => v == null ? "Select gender" : null,
                ),
                const SizedBox(height: 15),

                // Password
                TextFormField(
                  controller: _passController,
                  obscureText: _obscure,
                  decoration: _inputDecoration(icon: Icons.lock, hint: "Password").copyWith(
                    suffixIcon: IconButton(
                        icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => _obscure = !_obscure)),
                  ),
                  validator: (v) => v == null || v.length < 6 ? "Password must be 6+ characters" : null,
                ),
                const SizedBox(height: 40),

                // Sign Up Button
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
                  child: const Text("Already have an account? Login",
                      style: TextStyle(color: BabyCareColors.secondGreen, decoration: TextDecoration.underline)),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({required IconData icon, required String hint}) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: BabyCareColors.secondGreen),
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withOpacity(0.9),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16.0), borderSide: BorderSide.none),
    );
  }

  InputDecoration _innerDateDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.teal.shade50,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10),
    );
  }
}
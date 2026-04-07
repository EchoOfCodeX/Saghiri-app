import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Note: Ensure these paths match your project structure exactly
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'Home.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _childNameController = TextEditingController();
  final _childLastNameController = TextEditingController();
  final _passController = TextEditingController();
  final _yearController = TextEditingController();
  final _monthController = TextEditingController();
  final _dayController = TextEditingController();

  String? _gender;
  bool _obscure = true;

  @override
  void dispose() {
    _childNameController.dispose();
    _childLastNameController.dispose();
    _passController.dispose();
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    super.dispose();
  }

  // Reusable Decoration
  InputDecoration _inputDecoration({required IconData icon, required String hint}) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: Colors.teal),
      hintText: hint,
      filled: true,
      fillColor: Colors.white.withOpacity(0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.0),
        borderSide: BorderSide.none,
      ),
    );
  }

  InputDecoration _innerDateDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.teal.shade50,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  // Age Calculation Logic
  String _calculateAge() {
    final yearText = _yearController.text.trim();
    final monthText = _monthController.text.trim();
    final dayText = _dayController.text.trim();

    if (yearText.isEmpty || monthText.isEmpty || dayText.isEmpty) return '';

    try {
      final birthDate = DateTime(
          int.parse(yearText), int.parse(monthText), int.parse(dayText));
      final ageInDays = DateTime.now().difference(birthDate).inDays;

      if (ageInDays < 0) return 'Invalid date';
      if (ageInDays < 30) return '$ageInDays days';
      if (ageInDays < 365) return '${(ageInDays / 30).floor()} months';
      return '${(ageInDays / 365).floor()} years';
    } catch (e) {
      return '';
    }
  }

  // Check if baby is older than 3 years
  bool _isTooOld() {
    try {
      final birthDate = DateTime(
        int.parse(_yearController.text.trim()),
        int.parse(_monthController.text.trim()),
        int.parse(_dayController.text.trim()),
      );
      final ageInDays = DateTime.now().difference(birthDate).inDays;
      // 3 years is approx 1095 days
      return ageInDays > 1095;
    } catch (e) {
      return false;
    }
  }

  // Handle Account Creation
  void _handleSignUp() {
    if (_formKey.currentState?.validate() ?? false) {
      // Age Validation Check
      if (_isTooOld()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Baby must be less than 3 years old"),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      try {
        // 1. Save Baby Info to Provider
        context.read<BabyInfoProvider>().updateProfile(
          name: _childNameController.text.trim(),
          lastName: _childLastNameController.text.trim(),
          gender: _gender,
          dob: DateTime(
            int.parse(_yearController.text.trim()),
            int.parse(_monthController.text.trim()),
            int.parse(_dayController.text.trim()),
          ),
        );

        // 2. Perform Login Logic
        context.read<AuthProvider>().login(
          userName: _childNameController.text.trim(),
          password: _passController.text,
        );

        // 3. Show Success Message
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Welcome to BabyCare!'),
            backgroundColor: Colors.green,
          ),
        );

        // 4. Navigate to Home
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const Home()),
              (route) => false,
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error: Please check your entries")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: BabyCareColors.primaryGreen,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minHeight: mq.size.height - mq.padding.top - mq.padding.bottom),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Text('Baby Care',
                      style: TextStyle(
                          color: Colors.teal.shade900,
                          fontSize: 28,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text('Create your baby\'s profile',
                      style: TextStyle(
                          color: Colors.teal.shade700,
                          fontSize: 16,
                          fontStyle: FontStyle.italic)),
                  const SizedBox(height: 35),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _childNameController,
                          decoration: _inputDecoration(
                              icon: Icons.child_care, hint: "Baby Name"),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? "Enter your baby name"
                              : null,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _childLastNameController,
                          decoration: _inputDecoration(
                              icon: Icons.family_restroom, hint: "Family Name"),
                          validator: (v) => v == null || v.trim().isEmpty
                              ? "Enter the family name"
                              : null,
                        ),
                        const SizedBox(height: 20),

                        // Birthday Section
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(16)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(children: [
                                Icon(Icons.cake, color: Colors.teal.shade600),
                                const SizedBox(width: 8),
                                const Text('Baby\'s Date of Birth',
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600))
                              ]),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                      child: TextFormField(
                                          controller: _dayController,
                                          keyboardType: TextInputType.number,
                                          decoration: _innerDateDecoration('Day'),
                                          onChanged: (v) => setState(() {}))),
                                  const SizedBox(width: 8),
                                  Expanded(
                                      child: TextFormField(
                                          controller: _monthController,
                                          keyboardType: TextInputType.number,
                                          decoration:
                                          _innerDateDecoration('Month'),
                                          onChanged: (v) => setState(() {}))),
                                  const SizedBox(width: 8),
                                  Expanded(
                                      child: TextFormField(
                                          controller: _yearController,
                                          keyboardType: TextInputType.number,
                                          decoration:
                                          _innerDateDecoration('Year'),
                                          onChanged: (v) => setState(() {}))),
                                ],
                              ),
                              // AGE DISPLAY AND RESTRICTION TEXT
                              if (_calculateAge().isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Age: ${_calculateAge()}',
                                          style: TextStyle(
                                              color: Colors.teal.shade700,
                                              fontWeight: FontWeight.bold)),
                                      if (_isTooOld())
                                        const Text(
                                          'Your baby must be less than 3 years',
                                          style: TextStyle(
                                              color: Colors.red,
                                              fontSize: 12,
                                              fontWeight: FontWeight.bold),
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        DropdownButtonFormField<String>(
                          decoration: _inputDecoration(
                              icon: Icons.transgender, hint: "Baby Gender"),
                          items: const [
                            DropdownMenuItem(value: "girl", child: Text("Girl")),
                            DropdownMenuItem(value: "boy", child: Text("Boy"))
                          ],
                          onChanged: (v) => setState(() => _gender = v),
                          validator: (v) =>
                          v == null ? "Choose the gender" : null,
                        ),
                        const SizedBox(height: 20),

                        TextFormField(
                          controller: _passController,
                          obscureText: _obscure,
                          decoration: _inputDecoration(
                              icon: Icons.lock, hint: "Password")
                              .copyWith(
                            suffixIcon: IconButton(
                                icon: Icon(_obscure
                                    ? Icons.visibility
                                    : Icons.visibility_off),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure)),
                          ),
                          validator: (v) => v != null && v.length < 6
                              ? "The password is too short"
                              : null,
                        ),
                        const SizedBox(height: 30),

                        // SIGN UP BUTTON
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: _handleSignUp,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal.shade900,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.0)),
                            ),
                            child: const Text('Create Account',
                                style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                        const SizedBox(height: 20),

                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Text("Already have an account? Login",
                              style: TextStyle(
                                  color: Colors.teal.shade700,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

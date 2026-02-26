import 'package:babycare/main.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/functions.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final _childNameController = TextEditingController();
  final _childLastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _yearController = TextEditingController(); // For baby's birth year
  final _monthController = TextEditingController(); // For baby's birth month
  final _dayController = TextEditingController(); // For baby's birth day

  String? _gender;
  bool _obscure = true;

  @override
  // function to see if the information is null or not
  void dispose() {
    _childNameController.dispose();
    _childLastNameController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _yearController.dispose();
    _monthController.dispose();
    _dayController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required IconData icon,
    required String hint,
  }) {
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
  // function that organize the age
  String _calculateAge() {
    return calculateAge(
      yearText: _yearController.text,
      monthText: _monthController.text,
      dayText: _dayController.text,
    );
  }


  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Scaffold(
      backgroundColor:BabyCareColors.primaryGreen ,
      body:
      Container(
        /*decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/background.jpg"),
            fit: BoxFit.cover,
          ),
        ),*/
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: mq.size.height - mq.padding.top - mq.padding.bottom,
              ),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    const SizedBox(height: 40),

                    // App Title
                    Text(
                      'Baby Care',
                      style: TextStyle(
                        color: Colors.teal.shade900,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            offset: const Offset(2, 2),
                            blurRadius: 4,
                            color: Colors.black.withOpacity(0.1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    Text(
                      'Create your baby\'s profile',
                      style: TextStyle(
                        color: Colors.teal.shade700,
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 35),

                    // Form
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          // Baby Name
                          TextFormField(
                            controller: _childNameController,
                            decoration: _inputDecoration(
                              icon: Icons.child_care,
                              hint: "Baby Name",
                            ),
                            validator: (v) =>
                            v == null || v.trim().isEmpty ? "Enter your baby name" : null,
                          ),
                          const SizedBox(height: 20),

                          // Family Name
                          TextFormField(
                            controller: _childLastNameController,
                            decoration: _inputDecoration(
                              icon: Icons.family_restroom,
                              hint: "Family Name",
                            ),
                            validator: (v) =>
                            v == null || v.trim().isEmpty ? "Enter the family name" : null,
                          ),
                          const SizedBox(height: 20),

                          // Baby's Date of Birth Section
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.cake, color: Colors.teal.shade600),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Baby\'s Date of Birth',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.teal.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    // Day Field
                                    Expanded(
                                      child: TextFormField(
                                        controller: _dayController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: 'Day',
                                          filled: true,
                                          fillColor: Colors.teal.shade50,
                                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return "Day required";
                                          }
                                          final day = int.tryParse(value.trim());
                                          if (day == null || day < 1 || day > 31) {
                                            return "Invalid day";
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Month Field
                                    Expanded(
                                      child: TextFormField(
                                        controller: _monthController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: 'Month',
                                          filled: true,
                                          fillColor: Colors.teal.shade50,
                                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return "Month required";
                                          }
                                          final month = int.tryParse(value.trim());
                                          if (month == null || month < 1 || month > 12) {
                                            return "Invalid month";
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Year Field
                                    Expanded(
                                      child: TextFormField(
                                        controller: _yearController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: 'Year',
                                          filled: true,
                                          fillColor: Colors.teal.shade50,
                                          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return "Year required";
                                          }
                                          final year = int.tryParse(value.trim());
                                          final currentYear = DateTime.now().year;
                                          if (year == null || year < 2000 || year > currentYear) {
                                            return "Invalid year";
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Show calculated age
                                if (_calculateAge().isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.teal.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.info_outline,
                                            color: Colors.teal.shade700, size: 16),
                                        const SizedBox(width: 6),
                                        Text(
                                          'Age: ${_calculateAge()}',
                                          style: TextStyle(
                                            color: Colors.teal.shade700,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Gender
                          DropdownButtonFormField<String>(
                            decoration: _inputDecoration(
                              icon: Icons.transgender,
                              hint: "Baby Gender",
                            ),
                            value: _gender,
                            items: const [
                              DropdownMenuItem(value: "girl", child: Text("Girl")),
                              DropdownMenuItem(value: "boy", child: Text("Boy")),
                            ],
                            onChanged: (v) => setState(() => _gender = v),
                            validator: (v) => v == null ? "Choose the gender" : null,
                          ),
                          const SizedBox(height: 20),


                          const SizedBox(height: 20),

                          // Password
                          TextFormField(
                            controller: _passController,
                            obscureText: _obscure,
                            decoration: _inputDecoration(
                              icon: Icons.lock,
                              hint: "Password",
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure ? Icons.visibility : Icons.visibility_off,
                                  color: Colors.teal.shade900,
                                ),
                                onPressed: () => setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: (v) =>
                            v != null && v.length < 6 ? "The password is too short" : null,
                          ),
                          const SizedBox(height: 30),

                          // Sign Up Button
                         SizedBox(
                           width: double.infinity,
                           height: 54,
                           child: ElevatedButton(
                             onPressed: () {
                               // 1️⃣ التحقق من صحة الفورم
                               if (_formKey.currentState?.validate() ?? false) {

                                 // 2️⃣ أخذ الـ Provider
                                 final babyProvider = Provider.of<BabyInfoProvider>(context, listen: false);

                                 // 3️⃣ تحديث بيانات الطفل في الـ Provider
                                 babyProvider.updateChildName(_childNameController.text.trim());
                                 babyProvider.updateChildLastName(_childLastNameController.text.trim());
                                 if (_gender != null) babyProvider.updateGender(_gender!);

                                 final ageText = _calculateAge();
                                 final ageInMonths = convertAgeTextToMonths(ageText); // دالة تحول النص إلى شهور
                                 babyProvider.updateAgeInMonths(ageInMonths);

                                 // 4️⃣ عرض رسالة نجاح
                                 ScaffoldMessenger.of(context).showSnackBar(
                                   SnackBar(
                                     content: Text(
                                       ageText.isNotEmpty
                                           ? "Account created for ${babyProvider.childName} (${ageText} old) successfully! 👶"
                                           : "Account created for ${babyProvider.childName} successfully! 👶"
                                     ),
                                     backgroundColor: Colors.teal.shade800,
                                     behavior: SnackBarBehavior.floating,
                                     shape: RoundedRectangleBorder(
                                       borderRadius: BorderRadius.circular(10),
                                     ),
                                   ),
                                 );

                                 // 5️⃣ الانتقال للصفحة التالية أو العودة للـ Login
                                 Navigator.pop(context);
                               }
                             },
                             style: ElevatedButton.styleFrom(
                               backgroundColor: Colors.teal.shade900,
                               elevation: 3,
                               shadowColor: Colors.teal.withOpacity(0.3),
                               shape: RoundedRectangleBorder(
                                 borderRadius: BorderRadius.circular(16.0),
                               ),
                             ),
                             child: const Text(
                               'Create Account',
                               style: TextStyle(
                                 fontSize: 18,
                                 color: Colors.white,
                                 fontWeight: FontWeight.w600,
                               ),
                             ),
                           ),
                         ),

                          const SizedBox(height: 20),

                          // Back to Login Link
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "Already have an account? ",
                                style: TextStyle(
                                  color: Colors.teal.shade800,
                                  fontSize: 16,
                                ),
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pop(context);
                                },
                                child: Text(
                                  "Login",
                                  style: TextStyle(
                                    color: Colors.teal.shade700,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              ),
                            ],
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
      ),
    );
  }
}
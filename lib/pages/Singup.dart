import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Note: Ensure these paths match your project structure exactly
import 'package:babycare/core/colors.dart';
import 'package:babycare/services/auth_service.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/models/baby_model.dart';
import 'package:flutter/material.dart' show Navigator;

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
  bool _isLoading = false;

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

  // ─── الدالة الجديدة ───────────────────────────────────────────────────────
    Future<void> _handleSignUp() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    print(' Starting signup ...');
    setState(() => _isLoading = true);

    try {
      // تجهيز البيانات
      final firstName = _childNameController.text.trim();
      final lastName = _childLastNameController.text.trim();
      final password = _passController.text.trim();
      final gender = (_gender ?? 'girl').toUpperCase() == 'GIRL' ? 'FEMALE' : 'MALE';
      final year = _yearController.text.trim();
      final month = _monthController.text.trim().padLeft(2, '0');
      final day = _dayController.text.trim().padLeft(2, '0');
      final birthDate = '$year-$month-$day';
      // استدعاء التسجيل (مرة واحدة فقط)
      final result = await AuthService.registerBaby(
        firstName: firstName,
        lastName: lastName,
        password: password,
        gender: gender,
        birthDate: birthDate,
      );

      print(' AuthService result: success=${result['success']}, message=${result['message']}');

      if (!mounted) {
        return;
      }
      setState(() => _isLoading = false);

      if (result['success']) {// التسجيل ناجح
        print(' Registration successful, processing baby data...');
        
        // معالجة بيانات الطفل بأمان
        try {
          final babyData = result['baby'];
          if (babyData != null) {
            final baby = BabyModel.fromJson(babyData);
            context.read<BabyInfoProvider>().setBaby(baby);
            print(' BabyModel created successfully');
          }
        } catch (e) {
          print(' BabyModel parsing skipped (non-critical): $e');
          // لا نوقف العملية إذا فشل تحويل النموذج
        }
        // تحديث اسم المستخدم
        context.read<AuthProvider>().setUserName('$firstName$lastName');

        // عرض رسالة النجاح
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Welcome $firstName! 👶'),
              backgroundColor: Colors.teal.shade800,
              behavior: SnackBarBehavior.floating,
              duration: Duration(seconds: 2),
            ),
          );
          
        }
        
        
        // الانتقال لصفحة Home (مع تحقق إضافي)
        if (mounted) {
          print(' Attempting navigation to Home...');
          // تأخير بسيط لضمان ظهور الـ SnackBar أولاً
          await Future.delayed(Duration(milliseconds: 300));
          
          if (mounted) {
            try {
              Navigator.pushReplacementNamed(context, 'Home');
              print(' Navigation triggered');
            } catch (e) {
              print('Navigation failed: $e');
              // محاولة بديلة
              Navigator.pushNamedAndRemoveUntil(
                context, 
                'Home', 
                (route) => false,
              );
            }
          }
        }
        
      } else {
        print(' Registration failed: ${result['message']}');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Registration failed'),
              backgroundColor: Colors.red.shade700,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }

    } catch (e, stack) {
      print('Unexpected error in _handleSignUp: $e');
      print('Stack trace: $stack');
      
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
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

      if (ageInDays < 30) {
        return '$ageInDays days';
      } else if (ageInDays < 365) {
        final months = (ageInDays / 30).floor();
        return '$months month${months > 1 ? 's' : ''}';
      } else {
        final years = (ageInDays / 365).floor();
        final remainingMonths = ((ageInDays % 365) / 30).floor();
        if (remainingMonths > 0) {
          return '$years year${years > 1 ? 's' : ''} $remainingMonths month${remainingMonths > 1 ? 's' : ''}';
        } else {
          return '$years year${years > 1 ? 's' : ''}';
        }
      }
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

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Scaffold(
      backgroundColor: BabyCareColors.primaryGreen,
      body: Container(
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
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _childNameController,
                            decoration: _inputDecoration(
                              icon: Icons.child_care,
                              hint: "Baby Name",
                            ),
                            validator: (v) =>
                                v == null || v.trim().isEmpty
                                    ? "Enter your baby name"
                                    : null,
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _childLastNameController,
                            decoration: _inputDecoration(
                              icon: Icons.family_restroom,
                              hint: "Family Name",
                            ),
                            validator: (v) =>
                                v == null || v.trim().isEmpty
                                    ? "Enter the family name"
                                    : null,
                          ),
                          const SizedBox(height: 20),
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
                                    Icon(Icons.cake,
                                        color: Colors.teal.shade600),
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
                                    Expanded(
                                      child: TextFormField(
                                        controller: _dayController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: 'Day',
                                          filled: true,
                                          fillColor: Colors.teal.shade50,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 12,
                                                  horizontal: 12),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return "Day required";
                                          }
                                          final day =
                                              int.tryParse(value.trim());
                                          if (day == null ||
                                              day < 1 ||
                                              day > 31) {
                                            return "Invalid day";
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _monthController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: 'Month',
                                          filled: true,
                                          fillColor: Colors.teal.shade50,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 12,
                                                  horizontal: 12),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return "Month required";
                                          }
                                          final month =
                                              int.tryParse(value.trim());
                                          if (month == null ||
                                              month < 1 ||
                                              month > 12) {
                                            return "Invalid month";
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _yearController,
                                        keyboardType: TextInputType.number,
                                        decoration: InputDecoration(
                                          hintText: 'Year',
                                          filled: true,
                                          fillColor: Colors.teal.shade50,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 12,
                                                  horizontal: 12),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            borderSide: BorderSide.none,
                                          ),
                                        ),
                                        validator: (value) {
                                          if (value == null ||
                                              value.trim().isEmpty) {
                                            return "Year required";
                                          }
                                          final year =
                                              int.tryParse(value.trim());
                                          final currentYear =
                                              DateTime.now().year;
                                          if (year == null ||
                                              year < 2000 ||
                                              year > currentYear) {
                                            return "Invalid year";
                                          }
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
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
                                            color: Colors.teal.shade700,
                                            size: 16),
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
                          DropdownButtonFormField<String>(
                            decoration: _inputDecoration(
                              icon: Icons.transgender,
                              hint: "Baby Gender",
                            ),
                            initialValue: _gender,
                            items: const [
                              DropdownMenuItem(
                                  value: "girl", child: Text("Girl")),
                              DropdownMenuItem(
                                  value: "boy", child: Text("Boy")),
                            ],
                            onChanged: (v) => setState(() => _gender = v),
                            validator: (v) =>
                                v == null ? "Choose the gender" : null,
                          ),
                          const SizedBox(height: 20),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _passController,
                            obscureText: _obscure,
                            decoration: _inputDecoration(
                              icon: Icons.lock,
                              hint: "Password",
                            ).copyWith(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscure
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.teal.shade900,
                                ),
                                onPressed: () =>
                                    setState(() => _obscure = !_obscure),
                              ),
                            ),
                            validator: (v) =>
                                v != null && v.length < 6
                                    ? "The password is too short"
                                    : null,
                          ),
                          const SizedBox(height: 30),
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            // ─── التعديل الوحيد: استخدام _handleSignUp ───
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleSignUp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal.shade900,
                                disabledBackgroundColor: Colors.teal.shade300,
                                elevation: 3,
                                shadowColor: Colors.teal.withOpacity(0.3),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                              ),
                              child: _isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                Colors.white),
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Text(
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Already have an account? ',
                                style: TextStyle(
                                  color: Colors.teal.shade800,
                                  fontSize: 16,
                                ),
                              ),
                              GestureDetector(
                                onTap: () => Navigator.pop(context),
                                child: Text(
                                  'Login',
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
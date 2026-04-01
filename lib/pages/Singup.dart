import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:babycare/core/colors.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/models/baby_model.dart';
import 'package:babycare/core/api_client.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passController = TextEditingController();

  final _childNameController = TextEditingController();
  final _childLastNameController = TextEditingController();
  final _yearController = TextEditingController();
  final _monthController = TextEditingController();
  final _dayController = TextEditingController();

  String? _gender;
  bool _obscure = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameController.dispose();
    _passController.dispose();
    _childNameController.dispose();
    _childLastNameController.dispose();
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16.0),
        borderSide: BorderSide(color: Colors.teal.shade600, width: 2.0),
      ),
    );
  }

  String _getBirthDate() {
    final y = _yearController.text.trim();
    final m = _monthController.text.trim().padLeft(2, '0');
    final d = _dayController.text.trim().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _calculateAge() {
    final yearText = _yearController.text.trim();
    final monthText = _monthController.text.trim();
    final dayText = _dayController.text.trim();

    if (yearText.isEmpty || monthText.isEmpty || dayText.isEmpty) return '';

    try {
      final birthDate = DateTime(
        int.parse(yearText),
        int.parse(monthText),
        int.parse(dayText),
      );
      final ageInDays = DateTime.now().difference(birthDate).inDays;
      if (ageInDays < 0) return 'Invalid date';
      if (ageInDays < 30) return '$ageInDays days';
      if (ageInDays < 365) return '${(ageInDays / 30).floor()} months';
      final years = (ageInDays / 365).floor();
      final months = ((ageInDays % 365) / 30).floor();
      return months > 0 ? '$years yr $months mo' : '$years yr';
    } catch (e) {
      return '';
    }
  }

  Future<void> _handleSignUp() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final babyProvider = context.read<BabyInfoProvider>();

    // الخطوة الأولى: تسجيل الوالد
    final success = await authProvider.register(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      password: _passController.text.trim(),
      birthDate: '1990-01-01', // مؤقت، يمكن إضافة حقل لاحقاً
      gender: 'MALE', // مؤقت، يمكن إضافة حقل لاحقاً
    );

    if (!mounted) return;

    if (success) {
      final parentId = authProvider.parentId;

      if (parentId != null) {
        // الخطوة الثانية: إضافة بيانات الطفل
        try {
          final response = await ApiClient.post(
            '/babies',
            {
              'firstName': _childNameController.text.trim(),
              'lastName': _childLastNameController.text.trim(),
              'gender': _gender?.toUpperCase(),
              'birthDate': _getBirthDate(),
              'parentId': parentId,
            },
          );

          final baby = BabyModel.fromJson(response.data['data']);
          babyProvider.setBaby(baby);
        } catch (e) {
          // حتى لو فشل إضافة الطفل، الحساب أُنشئ
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Account created for ${_childNameController.text.trim()} 👶',
          ),
          backgroundColor: Colors.teal.shade800,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );

      Navigator.pushReplacementNamed(context, 'Home');
    } else {
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            authProvider.errorMessage ?? 'Registration failed. Please try again.',
          ),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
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
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Create your account',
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [

                          // ── قسم بيانات الوالد ──
                          Text(
                            'Parent Information',
                            style: TextStyle(
                              color: Colors.teal.shade900,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _firstNameController,
                            decoration: _inputDecoration(
                              icon: Icons.person,
                              hint: 'First Name',
                            ),
                            validator: (v) =>
                                v == null || v.trim().isEmpty
                                    ? 'Enter your first name'
                                    : null,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _lastNameController,
                            decoration: _inputDecoration(
                              icon: Icons.person_outline,
                              hint: 'Last Name',
                            ),
                            validator: (v) =>
                                v == null || v.trim().isEmpty
                                    ? 'Enter your last name'
                                    : null,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _passController,
                            obscureText: _obscure,
                            decoration: _inputDecoration(
                              icon: Icons.lock,
                              hint: 'Password',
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
                                    ? 'Password must be at least 6 characters'
                                    : null,
                          ),
                          const SizedBox(height: 28),

                          // ── قسم بيانات الطفل ──
                          Text(
                            'Baby Information',
                            style: TextStyle(
                              color: Colors.teal.shade900,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _childNameController,
                            decoration: _inputDecoration(
                              icon: Icons.child_care,
                              hint: 'Baby First Name',
                            ),
                            validator: (v) =>
                                v == null || v.trim().isEmpty
                                    ? 'Enter baby name'
                                    : null,
                          ),
                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _childLastNameController,
                            decoration: _inputDecoration(
                              icon: Icons.family_restroom,
                              hint: 'Baby Last Name',
                            ),
                            validator: (v) =>
                                v == null || v.trim().isEmpty
                                    ? 'Enter baby last name'
                                    : null,
                          ),
                          const SizedBox(height: 16),

                          // تاريخ ميلاد الطفل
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
                                      "Baby's Date of Birth",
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
                                        onChanged: (_) => setState(() {}),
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
                                        validator: (v) {
                                          final d = int.tryParse(v ?? '');
                                          if (d == null || d < 1 || d > 31)
                                            return 'Invalid';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _monthController,
                                        keyboardType: TextInputType.number,
                                        onChanged: (_) => setState(() {}),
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
                                        validator: (v) {
                                          final m = int.tryParse(v ?? '');
                                          if (m == null || m < 1 || m > 12)
                                            return 'Invalid';
                                          return null;
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextFormField(
                                        controller: _yearController,
                                        keyboardType: TextInputType.number,
                                        onChanged: (_) => setState(() {}),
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
                                        validator: (v) {
                                          final y = int.tryParse(v ?? '');
                                          final now = DateTime.now().year;
                                          if (y == null ||
                                              y < 2000 ||
                                              y > now)
                                            return 'Invalid';
                                          return null;
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                if (_calculateAge().isNotEmpty) ...[
                                  const SizedBox(height: 8),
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
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          DropdownButtonFormField<String>(
                            decoration: _inputDecoration(
                              icon: Icons.transgender,
                              hint: 'Baby Gender',
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'girl', child: Text('Girl')),
                              DropdownMenuItem(
                                  value: 'boy', child: Text('Boy')),
                            ],
                            onChanged: (v) => setState(() => _gender = v),
                            validator: (v) =>
                                v == null ? 'Choose the gender' : null,
                          ),
                          const SizedBox(height: 30),

                          // زر التسجيل
                          SizedBox(
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _handleSignUp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.teal.shade900,
                                disabledBackgroundColor: Colors.teal.shade300,
                                elevation: 3,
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
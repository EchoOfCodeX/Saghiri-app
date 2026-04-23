import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:babycare/providers/auth_provider.dart';
import 'package:babycare/providers/Babyinfo_provider.dart';
import 'package:babycare/core/colors.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  bool _isLoading = false;

  // --- دالة تسجيل الدخول المطورة ---
  Future<void> _handleLogin() async {
    // 1. التحقق من الحقول
    if (_emailController.text.trim().isEmpty || _passController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please fill all fields")),
      );
      return;
    }

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();

    try {
      // 2. محاولة تسجيل الدخول عبر Firebase
      String? result = await authProvider.login(
        email: _emailController.text.trim(),
        password: _passController.text.trim(),
      );

      if (result == null) {
        // نجاح الدخول ✅
        if (mounted) {
          final String uid = authProvider.user!.uid;

          // جلب بيانات الطفل في الخلفية (بدون await) لسرعة الانتقال
          // الـ Consumer في الـ Home سيتكفل بعرضها فور وصولها
          context.read<BabyInfoProvider>().fetchBabyData(uid);

          // الانتقال الفوري لصفحة الرئيسية
          Navigator.pushReplacementNamed(context, '/Home');
        }
      } else {
        // فشل الدخول (خطأ من Firebase) ❌
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("An unexpected error occurred")),
        );
      }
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 60),
              // أيقونة التطبيق
              const Icon(Icons.child_care, size: 100, color: BabyCareColors.secondGreen),
              const SizedBox(height: 20),
              const Text(
                "Welcome Back",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: BabyCareColors.secondGreen,
                ),
              ),
              const SizedBox(height: 40),

              // حقل البريد الإلكتروني
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _inputDecoration(hint: "Email", icon: Icons.email),
              ),
              const SizedBox(height: 15),

              // حقل كلمة المرور
              TextField(
                controller: _passController,
                obscureText: true,
                decoration: _inputDecoration(hint: "Password", icon: Icons.lock),
              ),

              const SizedBox(height: 30),

              // زر الدخول
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleLogin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: BabyCareColors.secondGreen,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    "Login",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // رابط الانتقال لإنشاء حساب
              TextButton(
                onPressed: () => Navigator.pushNamed(context, '/SignUp'),
                child: const Text(
                  "Don't have an account? Sign Up",
                  style: TextStyle(
                      color: BabyCareColors.secondGreen,
                      fontWeight: FontWeight.w600
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // تصميم الحقول الموحد
  InputDecoration _inputDecoration({required String hint, required IconData icon}) {
    return InputDecoration(
      prefixIcon: Icon(icon, color: BabyCareColors.secondGreen),
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: BabyCareColors.secondGreen, width: 1),
      ),
    );
  }
}
import 'package:flutter/material.dart';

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

  String? _gender;
  bool _obscure = true;

  @override
  void dispose() {
    _childNameController.dispose();
    _childLastNameController.dispose();
    _emailController.dispose();
    _passController.dispose();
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

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/background.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SizedBox(
              height: mq.size.height - mq.padding.top - mq.padding.bottom,
              child: Column(
                children: [
                  const SizedBox(height: 40),

                  // عنوان التطبيق
                  Text(
                    'Baby Care',
                    style: TextStyle(
                      color: Colors.teal.shade900,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 45),

                  // النموذج
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // اسم الطفل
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

                        // لقب الطفل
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

                        // الجنس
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

                        // كلمة المرور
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

                        // زر التسجيل
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState?.validate() ?? false) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text("Account created successfully"),
                                    backgroundColor: Colors.teal.shade900,
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.teal.shade900,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16.0),
                              ),
                            ),
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(fontSize: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}


import 'package:flutter/material.dart';
import 'Singup.dart';

class LoginPage extends StatefulWidget {
const LoginPage({super.key});

@override
State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
final _formKey = GlobalKey<FormState>();
final _userController = TextEditingController();
final _passController = TextEditingController();
bool _obscure = true;

@override
void dispose() {
_userController.dispose();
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
// ignore: deprecated_member_use
fillColor: Colors.white.withOpacity(0.85),
contentPadding: const EdgeInsets.symmetric(vertical: 16.0),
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
  image: AssetImage("assets/background_babycare.jpg"), // it is for backend for login page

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
const SizedBox(height: 60),

// عنوان التطبيق
Text(
'Baby Care',
style: TextStyle(
color: Colors.teal.shade900,
fontSize: 40,
fontWeight: FontWeight.bold,
letterSpacing: 1.2,
),
),
const SizedBox(height: 50),

// النموذج
Form(
key: _formKey,
child: Column(
children: [
// Username
TextFormField(
controller: _userController,
decoration: _inputDecoration(
icon: Icons.person,
hint: ' Username ',
),
validator: (v) {
if (v == null || v.trim().isEmpty) {
return "enter the user name";
}
return null;
},
),
const SizedBox(height: 18),

// Password
TextFormField(
controller: _passController,
obscureText: _obscure,
decoration:
_inputDecoration(
icon: Icons.lock,
hint: ' Password',
).copyWith(
suffixIcon: IconButton(
icon: Icon(
_obscure
? Icons.visibility
    : Icons.visibility_off,
color: const Color.fromARGB(255, 4, 52, 47),
),
onPressed: () {
setState(() {
_obscure = !_obscure;
});
},
),

),
validator: (v) {
if (v == null || v.trim().length < 4) {
return "Incorrect password";
}
return null;
},
),
const SizedBox(height: 30),

// زر الدخول
SizedBox(
width: double.infinity,
height: 54,
child: ElevatedButton(
onPressed: () {
if (_formKey.currentState?.validate() ?? false) {
final u = _userController.text.trim();
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Hi،  $u 👶'),
backgroundColor: Color.fromARGB(
255,
4,
52,
47,
),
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
'enter',
style: TextStyle(
fontSize: 18,
color: Colors.white,
),
),
),
),
],
),
),

const SizedBox(height: 40),

// رابط Sign up
Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
const Text("you don't have an account?"),
GestureDetector(
onTap: () {
Navigator.push(
context,
MaterialPageRoute(
builder: (context) => const SignUpPage(),
),
);
},
child: const Text(
"Sign Up",
style: TextStyle(
color: Colors.teal,
fontWeight: FontWeight.bold,
),
),
),
],
),
const SizedBox(height: 20),
],
),
),
),
),
),
);
}
}
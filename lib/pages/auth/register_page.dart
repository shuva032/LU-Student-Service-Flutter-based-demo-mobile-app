import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';

const LinearGradient darkGradient = LinearGradient(
  colors: [
    Color(0xFF0F2027),
    Color(0xFF203A43),
    Color(0xFF2C5364),
  ],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();
  bool loading = false;

  final RegExp nameRegex = RegExp(r'^[a-zA-Z ]{4,}$');
  final RegExp emailRegex =
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  final RegExp passwordRegex =
      RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$');

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    try {
      final res = await SupabaseConfig.client.auth.signUp(
        email: email.text.trim(),
        password: password.text.trim(),
      );

      if (res.user == null) {
        throw Exception("User not created");
      }

      final userId = res.user!.id;

      // 🔥 Insert into PROFILES (IMPORTANT - required by your DB)
      await SupabaseConfig.client.from('profiles').insert({
        'id': userId,
        'name': name.text.trim(),
        'email': email.text.trim(),
        'role': 'student',
      });

      // 🔥 Insert into STUDENTS (optional but recommended)
      await SupabaseConfig.client.from('students').insert({
        'id': userId,
        'full_name': name.text.trim(),
        'email': email.text.trim(),
      });

      // 🔥 If email confirmation is enabled
      if (res.session == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Check your email to confirm account"),
          ),
        );
        Navigator.pop(context);
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration successful")),
      );

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: darkGradient),
        child: Column(
          children: [
            const Spacer(),

            Card(
              color: Colors.black.withOpacity(0.35),
              margin: const EdgeInsets.symmetric(horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        'assets/images/logo.png',
                        width: 250,
                        height: 200,
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        "Create Account",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 24),

                      _input(name, "Full Name", validator: (v) {
                        if (v == null || v.isEmpty) return "Full Name required";
                        if (!nameRegex.hasMatch(v)) return "Invalid name";
                        return null;
                      }),

                      const SizedBox(height: 12),

                      _input(email, "Email", validator: (v) {
                        if (v == null || v.isEmpty) return "Email required";
                        if (!emailRegex.hasMatch(v)) return "Invalid email";
                        return null;
                      }),

                      const SizedBox(height: 12),

                      _input(password, "Password",
                          obscure: true, validator: (v) {
                        if (v == null || v.isEmpty) return "Password required";
                        if (!passwordRegex.hasMatch(v)) return "Weak password";
                        return null;
                      }),

                      const SizedBox(height: 12),

                      _input(confirm, "Confirm Password",
                          obscure: true, validator: (v) {
                        if (v == null || v.isEmpty) {
                          return "Confirm password required";
                        }
                        if (v != password.text) {
                          return "Passwords do not match";
                        }
                        return null;
                      }),

                      const SizedBox(height: 25),

                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: loading ? null : register,
                          child: loading
                              ? const CircularProgressIndicator()
                              : const Text("Register"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.only(bottom: 24),
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Already have an account? Login",
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _input(TextEditingController ctrl, String label,
      {bool obscure = false,
      String? Function(String?)? validator}) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      style: const TextStyle(color: Colors.white),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.white30),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: Colors.tealAccent),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}
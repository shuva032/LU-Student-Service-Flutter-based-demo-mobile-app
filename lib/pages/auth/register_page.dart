import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';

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
  final RegExp emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  final RegExp passwordRegex = RegExp(
    r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&]).{8,}$',
  );

  ////////////////////////////////////////////////////////////
  /// 🔐 REGISTER FUNCTION (UNCHANGED)
  ////////////////////////////////////////////////////////////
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

      await SupabaseConfig.client.from('profiles').insert({
        'id': userId,
        'name': name.text.trim(),
        'email': email.text.trim(),
        'role': 'student',
      });

      await SupabaseConfig.client.from('students').insert({
        'id': userId,
        'full_name': name.text.trim(),
        'email': email.text.trim(),
      });

      if (res.session == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Check your email to confirm account")),
        );
        Navigator.pop(context);
        return;
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Registration successful")));

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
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

  ////////////////////////////////////////////////////////////
  /// 🎨 UI
  ////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// 🔙 BACK
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back),
                ),

                const SizedBox(height: 10),

                /// 🖼️ IMAGE
                Center(
                  child: CircleAvatar(
                    radius: 70,
                    backgroundColor: Colors.grey.shade200,
                    backgroundImage: const NetworkImage(
                      'https://bqmyocflmrtqzjkbomei.supabase.co/storage/v1/object/public/app-assets/logo.png',
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                /// TITLE
                const Center(
                  child: Text(
                    "Student Registration",
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),

                const SizedBox(height: 6),

                const Center(
                  child: Text(
                    "Create your student account",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),

                const SizedBox(height: 30),

                /// NAME
                const Text("Full Name :"),
                const SizedBox(height: 8),
                _inputField(
                  name,
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Full Name required";
                    if (!nameRegex.hasMatch(v)) return "Invalid name";
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                /// EMAIL
                const Text("Email Address :"),
                const SizedBox(height: 8),
                _inputField(
                  email,
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Email required";
                    if (!emailRegex.hasMatch(v)) return "Invalid email";
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                /// PASSWORD
                const Text("Password :"),
                const SizedBox(height: 8),
                _inputField(
                  password,
                  obscure: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Password required";
                    if (!passwordRegex.hasMatch(v)) return "Weak password";
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                /// CONFIRM
                const Text("Confirm Password :"),
                const SizedBox(height: 8),
                _inputField(
                  confirm,
                  obscure: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return "Confirm password required";
                    }
                    if (v != password.text) {
                      return "Passwords do not match";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                /// BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: loading ? null : register,
                    child: loading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Register",
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),

                const SizedBox(height: 20),

                /// LOGIN LINK
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text.rich(
                      TextSpan(
                        text: "Already have account ? ",
                        children: [
                          TextSpan(
                            text: "login here",
                            style: TextStyle(
                              decoration: TextDecoration.underline,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// INPUT FIELD
  ////////////////////////////////////////////////////////////
  Widget _inputField(
    TextEditingController controller, {
    bool obscure = false,
    String? Function(String?)? validator,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.symmetric(horizontal: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

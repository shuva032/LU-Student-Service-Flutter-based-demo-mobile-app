import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:luss/services/supabase_client.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  bool isLoading = true;
  bool isSaving = false;

  File? selectedImage;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  ////////////////////////////////////////////////////////////
  /// LOAD PROFILE
  ////////////////////////////////////////////////////////////
  Future<void> loadProfile() async {
    try {
      final user = SupabaseConfig.client.auth.currentUser;

      if (user == null) return;

      final profile = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      nameController.text = profile['name'] ?? '';

      emailController.text =
          profile['email'] ?? user.email ?? '';
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  ////////////////////////////////////////////////////////////
  /// PICK IMAGE FROM GALLERY
  ////////////////////////////////////////////////////////////
  Future<void> pickImage() async {
    final picker = ImagePicker();

    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        selectedImage = File(pickedFile.path);
      });
    }
  }

  ////////////////////////////////////////////////////////////
  /// SAVE PROFILE
  ////////////////////////////////////////////////////////////
  Future<void> saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final user = SupabaseConfig.client.auth.currentUser;

    if (user == null) return;

    setState(() => isSaving = true);

    try {
      await SupabaseConfig.client
          .from('profiles')
          .update({
            'name': nameController.text.trim(),
          })
          .eq('id', user.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile Updated Successfully"),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (mounted) {
      setState(() => isSaving = false);
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  ////////////////////////////////////////////////////////////
  /// UI
  ////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          "Profile",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),

      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),

              child: Form(
                key: _formKey,

                child: Column(
                  children: [
                    const SizedBox(height: 20),

                    /////////////////////////////////////////////////////
                    /// PROFILE IMAGE
                    /////////////////////////////////////////////////////
                    GestureDetector(
                      onTap: pickImage,
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 55,
                            backgroundColor:
                                const Color(0xFFE8D9FF),

                            backgroundImage:
                                selectedImage != null
                                    ? FileImage(selectedImage!)
                                    : null,

                            child: selectedImage == null
                                ? const Icon(
                                    Icons.person,
                                    size: 55,
                                    color: Colors.deepPurple,
                                  )
                                : null,
                          ),

                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding:
                                  const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.teal,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    /////////////////////////////////////////////////////
                    /// NAME
                    /////////////////////////////////////////////////////
                    TextFormField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Name",
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null ||
                            value.trim().isEmpty) {
                          return "Enter your name";
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 20),

                    /////////////////////////////////////////////////////
                    /// EMAIL (READ ONLY)
                    /////////////////////////////////////////////////////
                    TextFormField(
                      controller: emailController,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: "Verified Email",
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(12),
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    /////////////////////////////////////////////////////
                    /// SAVE BUTTON
                    /////////////////////////////////////////////////////
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(12),
                          ),
                        ),
                        onPressed:
                            isSaving ? null : saveProfile,
                        child: isSaving
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "Save Changes",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
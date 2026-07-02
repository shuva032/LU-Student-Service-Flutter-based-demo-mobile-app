import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';

class GalleryBookingPage extends StatefulWidget {
  const GalleryBookingPage({super.key});

  @override
  State<GalleryBookingPage> createState() => _GalleryBookingPageState();
}

class _GalleryBookingPageState extends State<GalleryBookingPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final idController = TextEditingController();
  final departmentController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final eventTitleController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? selectedDate;

  String deptStatus = "pending";
  String superAdminStatus = "pending";

  bool loading = false;

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  /// 🔥 SUBMIT APPLICATION
  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate() || selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please complete all fields")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final user = SupabaseConfig.client.auth.currentUser;

      if (user == null) throw Exception("User not logged in");

      await SupabaseConfig.client.from('gallery_bookings').insert({
        'user_id': user.id,
        'name': nameController.text.trim(),
        'student_id': idController.text.trim(),
        'department': departmentController.text.trim(),
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
        'event_title': eventTitleController.text.trim(),
        'description': descriptionController.text.trim(),
        'event_date': selectedDate!.toIso8601String(),

        // 🔥 NEW FLOW
        'dept_status': 'pending',
        'super_admin_status': 'pending',
      });

      setState(() {
        deptStatus = "pending";
        superAdminStatus = "pending";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Application submitted to Department Head"),
          backgroundColor: Colors.green,
        ),
      );

      _clearForm();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  void _clearForm() {
    nameController.clear();
    idController.clear();
    departmentController.clear();
    emailController.clear();
    phoneController.clear();
    eventTitleController.clear();
    descriptionController.clear();
    selectedDate = null;
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    departmentController.dispose();
    emailController.dispose();
    phoneController.dispose();
    eventTitleController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        title: const Text("Gallery Booking"),
        backgroundColor: Colors.teal,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),

          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Text(
                    "Student Info",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  _field("Full Name", nameController),
                  _field("Student ID", idController),
                  _field("Department", departmentController),
                  _field("Email", emailController),
                  _field("Phone", phoneController),

                  const SizedBox(height: 20),

                  const Text(
                    "Event Info",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  _field("Event Title", eventTitleController),
                  _field("Description", descriptionController, max: 3),

                  const SizedBox(height: 15),

                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            selectedDate == null   //check weather date is selected or not
                                ? "Select Date"
                                : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                          ),
                          const Icon(Icons.calendar_today),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: loading ? null : _submitApplication,    //if loading true button disable to reduce multiple submission
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(219, 9, 124, 113),
                      ),
                      child: loading
                          ? const CircularProgressIndicator()
                          : const Text("Submit"),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// 🔥 STATUS VIEW
                  _statusBox(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _statusBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.info, color: Colors.orange),
              const SizedBox(width: 10),
              Expanded(child: Text("Dept Status: $deptStatus")),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              const Icon(Icons.admin_panel_settings, color: Colors.blue),
              const SizedBox(width: 10),
              Expanded(child: Text("Super Admin: $superAdminStatus")),
            ],
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController c, {int max = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: c,
        maxLines: max,
        validator: (v) => v == null || v.isEmpty ? "$label required" : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

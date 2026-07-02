import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';

class MakeupExamPage extends StatefulWidget {
  const MakeupExamPage({super.key});

  @override
  State<MakeupExamPage> createState() => _MakeupExamPageState();
}

class _MakeupExamPageState extends State<MakeupExamPage> {
  final _formKey = GlobalKey<FormState>();
  String name = "";
  String department = "";

  final nameController = TextEditingController();
  final departmentController = TextEditingController();
  final idController = TextEditingController();
  final semesterController = TextEditingController();
  final courseCodeController = TextEditingController();
  final courseTitleController = TextEditingController();
  final reasonController = TextEditingController();

  DateTime? missedExamDate;

  bool loading = false;
  bool pageLoading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  /// 👤 LOAD USER
  Future<void> loadUser() async {
    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) return;

      final data = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      nameController.text = data['name'] ?? '';
      departmentController.text = (data['department'] ?? '').toString();
    } catch (e) {
      _showError("Failed to load profile");
    }

    setState(() => pageLoading = false);
  }

  /// 📅 DATE PICKER
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 1)),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => missedExamDate = picked);
    }
  }

  /// 🚀 SUBMIT
  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (missedExamDate == null) {
      _showError("Please select missed exam date");
      return;
    }

    setState(() => loading = true);

    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      final payload = {
        'user_id': user.id,
        'name': nameController.text.trim(),
        'student_id': idController.text.trim(),
        'department': departmentController.text.trim(),

        'semester': semesterController.text.trim(),
        'course_code': courseCodeController.text.trim(),
        'course_title': courseTitleController.text.trim(),

        'missed_exam_date': missedExamDate!.toIso8601String(),

        'reason': reasonController.text.trim(),

        'dept_status': 'pending',
        'super_admin_status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      };

      await SupabaseConfig.client.from('makeup_exams').insert(payload);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Submitted successfully"),
          backgroundColor: Colors.green,
        ),
      );

      clearForm();
    } catch (e) {
      _showError(e.toString());
    }

    setState(() => loading = false);
  }

  void clearForm() {
    idController.clear();
    semesterController.clear();
    courseCodeController.clear();
    courseTitleController.clear();
    reasonController.clear();
    missedExamDate = null;
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    nameController.dispose();
    departmentController.dispose();
    idController.dispose();
    semesterController.dispose();
    courseCodeController.dispose();
    courseTitleController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (pageLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: const Text("Makeup Exam"),
        backgroundColor: const Color.fromARGB(231, 0, 150, 135),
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

                  _field("Name", nameController),
                  _field("Department", departmentController),

                  const SizedBox(height: 20),

                  _field("Student ID", idController),
                  _field("Semester", semesterController),

                  const SizedBox(height: 20),

                  _field("Course Code", courseCodeController),
                  _field("Course Title", courseTitleController),

                  const SizedBox(height: 10),

                  GestureDetector(onTap: pickDate, child: _dateBox()),

                  const SizedBox(height: 20),

                  _field("Reason", reasonController, max: 3),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: loading ? null : submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(227, 0, 150, 135),
                      ),
                      child: loading
                          ? const CircularProgressIndicator()
                          : const Text("Submit"),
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

  Widget _dateBox() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(
          color: missedExamDate == null ? Colors.red : Colors.grey,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            missedExamDate == null
                ? "Select Date (Required)"
                : "${missedExamDate!.day}/${missedExamDate!.month}/${missedExamDate!.year}",
          ),
          const Icon(Icons.calendar_today),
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

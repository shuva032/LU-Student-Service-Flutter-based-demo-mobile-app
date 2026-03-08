import 'package:flutter/material.dart';

class MakeupExamPage extends StatefulWidget {
  const MakeupExamPage({Key? key}) : super(key: key);

  @override
  State<MakeupExamPage> createState() => _MakeupExamPageState();
}

class _MakeupExamPageState extends State<MakeupExamPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController idController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController semesterController = TextEditingController();
  final TextEditingController courseCodeController = TextEditingController();
  final TextEditingController courseTitleController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  DateTime? missedExamDate;
  String status = "Pending";

  Future<void> _pickMissedExamDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        missedExamDate = picked;
      });
    }
  }

  void _submitApplication() {
    if (_formKey.currentState!.validate() && missedExamDate != null) {
      setState(() {
        status = "Sent to Department Head (Pending Approval)";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Makeup Exam Application Submitted Successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      // TODO:
      // Save to Supabase / Firebase
      // Trigger HOD approval workflow
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete all fields including exam date"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Makeup Exam Application"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        elevation: 0,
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
                    "Student Information",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 15),

                  _buildTextField("Full Name", nameController),
                  _buildTextField("Student ID", idController),
                  _buildTextField("Department", departmentController),
                  _buildTextField("Semester", semesterController),

                  const SizedBox(height: 20),

                  const Text(
                    "Exam Information",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(height: 15),

                  _buildTextField("Course Code", courseCodeController),
                  _buildTextField("Course Title", courseTitleController),

                  const SizedBox(height: 10),

                  GestureDetector(
                    onTap: _pickMissedExamDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          vertical: 15, horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            missedExamDate == null
                                ? "Select Missed Exam Date"
                                : "${missedExamDate!.day}/${missedExamDate!.month}/${missedExamDate!.year}",
                          ),
                          const Icon(Icons.calendar_today)
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  _buildTextField(
                    "Reason for Missing Exam",
                    reasonController,
                    maxLines: 3,
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submitApplication,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Submit Application",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.info_outline,
                            color: Colors.orange),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Application Status: $status",
                            style: const TextStyle(
                                fontWeight: FontWeight.w500),
                          ),
                        )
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

  Widget _buildTextField(String label, TextEditingController controller,
      {int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: (value) {
          if (value == null || value.isEmpty) {
            return "$label is required";
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}
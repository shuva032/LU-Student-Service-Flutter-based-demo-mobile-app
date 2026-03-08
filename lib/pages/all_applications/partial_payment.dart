import 'package:flutter/material.dart';

class PartialPaymentPage extends StatefulWidget {
  const PartialPaymentPage({Key? key}) : super(key: key);

  @override
  State<PartialPaymentPage> createState() => _PartialPaymentPageState();
}

class _PartialPaymentPageState extends State<PartialPaymentPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController idController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController semesterController = TextEditingController();
  final TextEditingController totalFeeController = TextEditingController();
  final TextEditingController paidAmountController = TextEditingController();
  final TextEditingController requestAmountController = TextEditingController();
  final TextEditingController reasonController = TextEditingController();

  String status = "Pending";

  double remainingAmount = 0.0;

  void _calculateRemaining() {
    double total = double.tryParse(totalFeeController.text) ?? 0.0;
    double paid = double.tryParse(paidAmountController.text) ?? 0.0;

    setState(() {
      remainingAmount = total - paid;
    });
  }

  void _submitApplication() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        status = "Sent to Accounts Office (Pending Approval)";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Partial Payment Request Submitted Successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      // TODO:
      // Save to Supabase
      // Trigger Accounts/HOD workflow
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text("Partial Payment Application"),
        centerTitle: true,
        backgroundColor: Colors.teal,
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
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 15),

                  _buildTextField("Full Name", nameController),
                  _buildTextField("Student ID", idController),
                  _buildTextField("Department", departmentController),
                  _buildTextField("Semester", semesterController),

                  const SizedBox(height: 20),

                  const Text(
                    "Fee Details",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(height: 15),

                  _buildTextField("Total Fee Amount", totalFeeController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculateRemaining()),

                  _buildTextField("Amount Already Paid", paidAmountController,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => _calculateRemaining()),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "Remaining Amount: ৳ ${remainingAmount.toStringAsFixed(2)}",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                  ),

                  const SizedBox(height: 15),

                  _buildTextField("Requested Installment Amount",
                      requestAmountController,
                      keyboardType: TextInputType.number),

                  const SizedBox(height: 15),

                  _buildTextField(
                    "Reason for Partial Payment",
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
                        backgroundColor: Colors.teal,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Submit Request",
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

  Widget _buildTextField(
    String label,
    TextEditingController controller, {
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        onChanged: onChanged,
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
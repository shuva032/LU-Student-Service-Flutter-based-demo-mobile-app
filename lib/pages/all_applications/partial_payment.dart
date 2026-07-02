import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';

class PartialPaymentPage extends StatefulWidget {
  const PartialPaymentPage({super.key});

  @override
  State<PartialPaymentPage> createState() => _PartialPaymentPageState();
}

class _PartialPaymentPageState extends State<PartialPaymentPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final idController = TextEditingController();
  final departmentController = TextEditingController();
  final semesterController = TextEditingController();
  final totalFeeController = TextEditingController();
  final paidAmountController = TextEditingController();
  final requestAmountController = TextEditingController();
  final reasonController = TextEditingController();

  double remainingAmount = 0.0;

  String deptStatus = "pending";
  String superAdminStatus = "pending";

  bool loading = false;

  /// 🔢 CALCULATE REMAINING
  void _calculateRemaining() {
    final total = double.tryParse(totalFeeController.text) ?? 0.0;
    final paid = double.tryParse(paidAmountController.text) ?? 0.0;

    setState(() {
      remainingAmount = total - paid;
    });
  }

  /// 🚀 SUBMIT TO SUPABASE (SAFE VERSION)
  Future<void> _submitApplication() async {              //data save on form database(En)
    if (!_formKey.currentState!.validate()) return;

    final total = double.tryParse(totalFeeController.text);
    final paid = double.tryParse(paidAmountController.text);
    final request = double.tryParse(requestAmountController.text);

    /// ❌ VALIDATION (IMPORTANT)
    if (total == null || paid == null || request == null) {
      _showError("Invalid number input");
      return;
    }

    if (total <= 0) {
      _showError("Total fee must be greater than 0");
      return;
    }

    if (paid < 0 || request < 0) {
      _showError("Amounts cannot be negative");
      return;
    }

    if (paid > total) {
      _showError("Paid amount cannot exceed total fee");
      return;
    }

    if (request > (total - paid)) {
      _showError("Request cannot exceed remaining amount");
      return;
    }

    setState(() => loading = true);

    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) throw Exception("User not logged in");

      await SupabaseConfig.client.from('partial_payments').insert({
        'user_id': user.id,
        'name': nameController.text.trim(),
        'student_id': idController.text.trim(),
        'department': departmentController.text.trim(),
        'semester': semesterController.text.trim(),
        'total_fee': total,
        'paid_amount': paid,
        'requested_amount': request,
        'reason': reasonController.text.trim(),

        /// 🔥 APPROVAL FLOW
        'dept_status': 'pending',
        'super_admin_status': 'pending',
        'created_at': DateTime.now().toIso8601String(), //save time while submitting application
      });

      setState(() {
        deptStatus = "pending";
        superAdminStatus = "pending";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Submitted Successfully"),
          backgroundColor: Colors.green,
        ),
      );

      _clearForm();
    } catch (e) {
      _showError(e.toString());
    }

    setState(() => loading = false);
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _clearForm() {
    nameController.clear();
    idController.clear();
    departmentController.clear();
    semesterController.clear();
    totalFeeController.clear();
    paidAmountController.clear();
    requestAmountController.clear();
    reasonController.clear();
    remainingAmount = 0.0;
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    departmentController.dispose();
    semesterController.dispose();
    totalFeeController.dispose();
    paidAmountController.dispose();
    requestAmountController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {  //current state of the page
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),

      appBar: AppBar(
        title: const Text("Partial Payment"),
        backgroundColor: Colors.teal,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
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

                  _field("Full Name", nameController),//abstraction used here to hide complex code
                  _field("Student ID", idController),
                  _field("Department", departmentController),
                  _field("Semester", semesterController),

                  const SizedBox(height: 20),

                  const Text(
                    "Fee Info",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  _field(
                    "Total Fee",
                    totalFeeController,
                    type: TextInputType.number,
                    onChanged: (_) => _calculateRemaining(),
                  ),

                  _field(
                    "Paid Amount",
                    paidAmountController,
                    type: TextInputType.number,
                    onChanged: (_) => _calculateRemaining(),
                  ),

                  const SizedBox(height: 10),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.teal.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      "Remaining: ৳ ${remainingAmount.toStringAsFixed(2)}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),

                  const SizedBox(height: 15),

                  _field(
                    "Request Amount",
                    requestAmountController,
                    type: TextInputType.number,
                  ),

                  const SizedBox(height: 15),

                  _field("Reason", reasonController, max: 3),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: loading ? null : _submitApplication,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal,
                      ),
                      child: loading
                          ? const CircularProgressIndicator()
                          : const Text("Submit"),
                    ),
                  ),

                  const SizedBox(height: 20),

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
              Expanded(child: Text("Dept: $deptStatus")),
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

  Widget _field(
    String label,
    TextEditingController c, {
    int max = 1,
    TextInputType type = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: c,
        maxLines: max,
        keyboardType: type,
        onChanged: onChanged,
        validator: (v) => v == null || v.isEmpty ? "$label required" : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';

class BusBookingPage extends StatefulWidget {
  const BusBookingPage({super.key});

  @override
  State<BusBookingPage> createState() => _BusBookingPageState();
}

class _BusBookingPageState extends State<BusBookingPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final idController = TextEditingController();
  final departmentController = TextEditingController();
  final phoneController = TextEditingController();
  final seatCountController = TextEditingController();
  final purposeController = TextEditingController();

  DateTime? travelDate;

  String selectedEvent = "Cultural Program";
  String selectedRoute = "Main Campus → City Center";
  String selectedPickup = "Main Gate";

  String deptStatus = "pending";
  String superAdminStatus = "pending";

  bool loading = false;

  final List<String> events = [
    "Cultural Program",
    "Sports Tournament",
    "Seminar / Workshop",
    "Industrial Visit",
    "Department Tour"
  ];

  final List<String> routes = [
    "Main Campus → City Center",
    "Main Campus → Stadium",
    "Main Campus → Industrial Area",
    "Main Campus → Conference Hall"
  ];

  final List<String> pickupPoints = [
    "Main Gate",
    "Library Front",
    "Dormitory Area",
    "Admin Building"
  ];

  /// 📅 DATE PICKER
  Future<void> _pickTravelDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        travelDate = picked;
      });
    }
  }

  /// 🚀 SUBMIT TO SUPABASE
  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate() || travelDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Fill all fields")),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final user = SupabaseConfig.client.auth.currentUser;

      if (user == null) throw Exception("User not logged in");

      await SupabaseConfig.client.from('bus_bookings').insert({
        'user_id': user.id,
        'name': nameController.text.trim(),
        'student_id': idController.text.trim(),
        'department': departmentController.text.trim(),
        'phone': phoneController.text.trim(),
        'event': selectedEvent,
        'route': selectedRoute,
        'pickup_point': selectedPickup,
        'travel_date': travelDate!.toIso8601String(),
        'seat_count': int.parse(seatCountController.text),
        'purpose': purposeController.text.trim(),

        // 🔥 APPROVAL FLOW
        'dept_status': 'pending',
        'super_admin_status': 'pending',
      });

      setState(() {
        deptStatus = "pending";
        superAdminStatus = "pending";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Submitted to Department"),
          backgroundColor: Colors.green,
        ),
      );

      _clearForm();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  void _clearForm() {
    nameController.clear();
    idController.clear();
    departmentController.clear();
    phoneController.clear();
    seatCountController.clear();
    purposeController.clear();
    travelDate = null;
  }

  @override
  void dispose() {
    nameController.dispose();
    idController.dispose();
    departmentController.dispose();
    phoneController.dispose();
    seatCountController.dispose();
    purposeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),

      /// 🔥 BACK BUTTON ADDED
      appBar: AppBar(
        title: const Text("Bus Booking"),
        backgroundColor: Colors.blueAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // back to dashboard
          },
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

                  const Text("Student Info",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  const SizedBox(height: 15),

                  _field("Full Name", nameController),
                  _field("Student ID", idController),
                  _field("Department", departmentController),
                  _field("Phone", phoneController),

                  const SizedBox(height: 20),

                  const Text("Travel Info",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

                  const SizedBox(height: 15),

                  _dropdown("Event", events, selectedEvent,
                      (v) => setState(() => selectedEvent = v!)),

                  _dropdown("Route", routes, selectedRoute,
                      (v) => setState(() => selectedRoute = v!)),

                  _dropdown("Pickup", pickupPoints, selectedPickup,
                      (v) => setState(() => selectedPickup = v!)),

                  const SizedBox(height: 10),

                  GestureDetector(
                    onTap: _pickTravelDate,
                    child: _dateBox(),
                  ),

                  const SizedBox(height: 15),

                  _field("Seat Count", seatCountController,
                      type: TextInputType.number),

                  _field("Purpose", purposeController, max: 3),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: loading ? null : _submitApplication,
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

  Widget _dateBox() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            travelDate == null
                ? "Select Date"
                : "${travelDate!.day}/${travelDate!.month}/${travelDate!.year}",
          ),
          const Icon(Icons.calendar_today),
        ],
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

  Widget _field(String label, TextEditingController c,
      {int max = 1, TextInputType type = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: c,
        maxLines: max,
        keyboardType: type,
        validator: (v) => v == null || v.isEmpty ? "$label required" : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }

  Widget _dropdown(String label, List<String> items, String value,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        initialValue: value,
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
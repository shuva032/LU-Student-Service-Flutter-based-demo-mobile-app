import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';

class BusBookingPage extends StatefulWidget {
  const BusBookingPage({super.key});

  @override
  State<BusBookingPage> createState() => _BusBookingPageState();
}

class _BusBookingPageState extends State<BusBookingPage> {
  final _formKey = GlobalKey<FormState>(); //check validation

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
    "Department Tour",
  ];

  final List<String> routes = [
    "Main Campus → City Center",
    "Main Campus → Stadium",
    "Main Campus → Industrial Area",
    "Main Campus → Conference Hall",
  ];

  final List<String> pickupPoints = [
    "Main Gate",
    "Library Front",
    "Dormitory Area",
    "Admin Building",
  ];

  Future<void> _pickTravelDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {      //check weather user picked the date or not
      setState(() {
        travelDate = picked;
      });
    }
  }

  Future<void> _submitApplication() async {
    if (!_formKey.currentState!.validate() || travelDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Fill all fields")));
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
        'dept_status': 'pending',
        'super_admin_status': 'pending',
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Submitted Successfully"),
          backgroundColor: Colors.teal,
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
      backgroundColor: const Color(0xFFF4F7FB),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.teal,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Bus Booking",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              /// CARD
              _sectionCard(
                title: "Student Info",
                children: [
                  _field("Full Name", nameController),
                  _field("Student ID", idController),
                  _field("Department", departmentController),
                  _field("Phone", phoneController),
                ],
              ),

              _sectionCard(
                title: "Travel Info",
                children: [
                  _dropdown(
                    "Event",
                    events,
                    selectedEvent,
                    (v) => setState(() => selectedEvent = v!), //store value and refresh
                  ),
                  _dropdown(
                    "Route",
                    routes,
                    selectedRoute,
                    (v) => setState(() => selectedRoute = v!),
                  ),
                  _dropdown(
                    "Pickup",
                    pickupPoints,
                    selectedPickup,
                    (v) => setState(() => selectedPickup = v!),
                  ),
                  _dateBox(),
                  _field(
                    "Seat Count",
                    seatCountController,
                    type: TextInputType.number,
                  ),
                  _field("Purpose", purposeController, max: 3),
                ],
              ),

              const SizedBox(height: 20),

              /// BUTTON
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: loading ? null : _submitApplication,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Submit Application",
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),

              const SizedBox(height: 20),

              _statusBox(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionCard({required String title, required List<Widget> children}) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _dateBox() {
    return GestureDetector(
      onTap: _pickTravelDate,
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              travelDate == null
                  ? "Select Travel Date"
                  : "${travelDate!.day}/${travelDate!.month}/${travelDate!.year}",
            ),
            const Icon(Icons.calendar_today, color: Colors.teal),
          ],
        ),
      ),
    );
  }

  Widget _statusBox() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.teal.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.approval, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(child: Text("Department: $deptStatus")),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.verified_user, color: Colors.teal),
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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: c,
        maxLines: max,
        keyboardType: type,
        validator: (v) => v == null || v.isEmpty ? "$label required" : null,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _dropdown(
    String label,
    List<String> items,
    String value,
    ValueChanged<String?> onChanged,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        value: value,
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class BusBookingPage extends StatefulWidget {
  const BusBookingPage({Key? key}) : super(key: key);

  @override
  State<BusBookingPage> createState() => _BusBookingPageState();
}

class _BusBookingPageState extends State<BusBookingPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController idController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController seatCountController = TextEditingController();
  final TextEditingController purposeController = TextEditingController();

  DateTime? travelDate;
  String selectedEvent = "Cultural Program";
  String selectedRoute = "Main Campus → City Center";
  String selectedPickup = "Main Gate";
  String status = "Pending";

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

  void _submitApplication() {
    if (_formKey.currentState!.validate() && travelDate != null) {
      setState(() {
        status = "Sent to Transport Office (Pending Approval)";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Bus Booking Request Submitted Successfully!"),
          backgroundColor: Colors.green,
        ),
      );

      // TODO:
      // Save to Supabase / Backend
      // Trigger transport approval workflow
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please complete all required fields"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6FB),
      appBar: AppBar(
        title: const Text("Bus Booking Application"),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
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
                        color: Colors.blueAccent),
                  ),
                  const SizedBox(height: 15),

                  _buildTextField("Full Name", nameController),
                  _buildTextField("Student ID", idController),
                  _buildTextField("Department", departmentController),
                  _buildTextField("Phone Number", phoneController),

                  const SizedBox(height: 20),

                  const Text(
                    "Event & Travel Information",
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueAccent),
                  ),
                  const SizedBox(height: 15),

                  _buildDropdown("Select Event", events, selectedEvent,
                      (value) {
                    setState(() => selectedEvent = value!);
                  }),

                  _buildDropdown("Select Route", routes, selectedRoute,
                      (value) {
                    setState(() => selectedRoute = value!);
                  }),

                  _buildDropdown("Pickup Point", pickupPoints, selectedPickup,
                      (value) {
                    setState(() => selectedPickup = value!);
                  }),

                  const SizedBox(height: 10),

                  GestureDetector(
                    onTap: _pickTravelDate,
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
                            travelDate == null
                                ? "Select Travel Date"
                                : "${travelDate!.day}/${travelDate!.month}/${travelDate!.year}",
                          ),
                          const Icon(Icons.calendar_today)
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  _buildTextField("Number of Seats Required",
                      seatCountController,
                      keyboardType: TextInputType.number),

                  _buildTextField("Purpose / Notes", purposeController,
                      maxLines: 3),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _submitApplication,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Submit Booking Request",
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
                            "Booking Status: $status",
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
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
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

  Widget _buildDropdown(String label, List<String> items, String selectedValue,
      ValueChanged<String?> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        value: selectedValue,
        items: items
            .map((item) =>
                DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: onChanged,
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
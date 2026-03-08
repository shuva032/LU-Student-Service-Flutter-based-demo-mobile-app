import 'package:flutter/material.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({Key? key}) : super(key: key);

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {

  String selectedFilter = "All Applications";

  final List<String> filters = [
    "All Applications",
    "Gallery Booking",
    "Makeup Exam",
    "Partial Payment",
    "Bus Booking"
  ];

  int totalApplications = 780;
  int approved = 520;
  int pending = 180;
  int rejected = 80;
  int totalUsers = 450;

  double get approvalRate {
    if (totalApplications == 0) return 0;
    return (approved / totalApplications) * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Reports & Analytics"),
        backgroundColor: Colors.teal,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// FILTER DROPDOWN
            DropdownButtonFormField<String>(
              value: selectedFilter,
              items: filters
                  .map((e) => DropdownMenuItem(
                        value: e,
                        child: Text(e),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  selectedFilter = value!;
                });
              },
              decoration: InputDecoration(
                labelText: "Filter by Application Type",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),

            const SizedBox(height: 25),

            /// STATISTICS CARDS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _statCard("Total Apps", totalApplications, Colors.indigo),
                _statCard("Approved", approved, Colors.green),
                _statCard("Pending", pending, Colors.orange),
                _statCard("Rejected", rejected, Colors.red),
              ],
            ),

            const SizedBox(height: 30),

            /// APPROVAL RATE CARD
            Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      "Approval Rate",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 15),
                    LinearProgressIndicator(
                      value: approvalRate / 100,
                      minHeight: 12,
                      backgroundColor: Colors.grey.shade300,
                      color: Colors.green,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "${approvalRate.toStringAsFixed(2)} %",
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            /// TOTAL USERS
            Card(
              elevation: 6,
              child: ListTile(
                leading: const Icon(Icons.people, color: Colors.blue),
                title: const Text("Total Registered Users"),
                trailing: Text(
                  totalUsers.toString(),
                  style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const Spacer(),

            /// DOWNLOAD BUTTON
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Report download feature coming soon"),
                    ),
                  );
                },
                icon: const Icon(Icons.download),
                label: const Text("Download Report"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, int value, Color color) {
    return Expanded(
      child: Card(
        elevation: 6,
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Text(
                value.toString(),
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: color),
              ),
              const SizedBox(height: 8),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}
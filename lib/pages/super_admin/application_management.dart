import 'package:flutter/material.dart';

class ApplicationManagementPage extends StatefulWidget {
  const ApplicationManagementPage({Key? key}) : super(key: key);

  @override
  State<ApplicationManagementPage> createState() =>
      _ApplicationManagementPageState();
}

class _ApplicationManagementPageState
    extends State<ApplicationManagementPage> {

  List<Map<String, dynamic>> applications = [
    {"title": "Gallery Booking", "status": "Pending"},
    {"title": "Makeup Exam", "status": "Approved"},
  ];

  void _approve(int index) {
    setState(() {
      applications[index]["status"] = "Approved";
    });
  }

  void _reject(int index) {
    setState(() {
      applications[index]["status"] = "Rejected";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Application Management")),
      body: ListView.builder(
        itemCount: applications.length,
        itemBuilder: (context, index) {
          return Card(
            child: ListTile(
              title: Text(applications[index]["title"]),
              subtitle: Text("Status: ${applications[index]["status"]}"),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check, color: Colors.green),
                    onPressed: () => _approve(index),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.red),
                    onPressed: () => _reject(index),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
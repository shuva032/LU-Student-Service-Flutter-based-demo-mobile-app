import 'package:flutter/material.dart';
import 'user_management.dart';
import 'application_management.dart';
import 'reports_page.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({Key? key}) : super(key: key);

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {

  int totalUsers = 450;
  int totalApplications = 780;
  int approvedCount = 520;
  int pendingCount = 180;
  int rejectedCount = 80;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Super Admin Control Panel"),
        backgroundColor: Colors.black87,
      ),
      drawer: _buildDrawer(context),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            /// STATISTICS ROW
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _statCard("Total Users", totalUsers, Colors.blue),
                _statCard("Applications", totalApplications, Colors.indigo),
                _statCard("Approved", approvedCount, Colors.green),
                _statCard("Pending", pendingCount, Colors.orange),
                _statCard("Rejected", rejectedCount, Colors.red),
              ],
            ),

            const SizedBox(height: 30),

            /// CONTROL MODULES
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [

                  _controlCard(
                    context,
                    "User Management",
                    Icons.people,
                    Colors.blueGrey,
                    const UserManagementPage(),
                  ),

                  _controlCard(
                    context,
                    "Application Control",
                    Icons.assignment,
                    Colors.deepPurple,
                    const ApplicationManagementPage(),
                  ),

                  _controlCard(
                    context,
                    "Reports & Analytics",
                    Icons.bar_chart,
                    Colors.teal,
                    const ReportsPage(),
                  ),

                ],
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
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(value.toString(),
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: color)),
              const SizedBox(height: 8),
              Text(title)
            ],
          ),
        ),
      ),
    );
  }

  Widget _controlCard(BuildContext context, String title,
      IconData icon, Color color, Widget page) {
    return InkWell(
      onTap: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => page));
      },
      child: Card(
        elevation: 6,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [color.withOpacity(0.7), color],
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40, color: Colors.white),
                const SizedBox(height: 10),
                Text(title,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        children: const [
          DrawerHeader(
            decoration: BoxDecoration(color: Colors.black87),
            child: Text("Super Admin Panel",
                style: TextStyle(color: Colors.white, fontSize: 20)),
          ),
        ],
      ),
    );
  }
}
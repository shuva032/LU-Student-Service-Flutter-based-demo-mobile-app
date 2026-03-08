import 'package:flutter/material.dart';
import 'package:lums/pages/all_applications/gallery_booking.dart';
import 'package:lums/pages/all_applications/makeup_exam.dart';
import 'package:lums/pages/all_applications/partial_payment.dart';
import 'package:lums/pages/all_applications/bus_booking.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({Key? key}) : super(key: key);

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {

  int totalApplications = 120;
  int pendingApplications = 35;
  int approvedApplications = 70;
  int rejectedApplications = 15;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Student Dashboard"),
        backgroundColor: Colors.indigo,
      ),
      drawer: _buildDrawer(context),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            /// STAT CARDS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildStatCard("Total", totalApplications, Colors.blue),
                _buildStatCard("Pending", pendingApplications, Colors.orange),
                _buildStatCard("Approved", approvedApplications, Colors.green),
                _buildStatCard("Rejected", rejectedApplications, Colors.red),
              ],
            ),

            const SizedBox(height: 30),

            /// APPLICATION CONTROL PANEL
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [

                  _buildAppCard(
                    context,
                    "Gallery Booking",
                    Icons.photo_library,
                    Colors.indigo,
                    const GalleryBookingPage(),
                  ),

                  _buildAppCard(
                    context,
                    "Makeup Exam",
                    Icons.school,
                    Colors.deepPurple,
                    const MakeupExamPage(),
                  ),

                  _buildAppCard(
                    context,
                    "Partial Payment",
                    Icons.payments,
                    Colors.teal,
                    const PartialPaymentPage(),
                  ),

                  _buildAppCard(
                    context,
                    "Bus Booking",
                    Icons.directions_bus,
                    Colors.blueAccent,
                    const BusBookingPage(),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  /// Drawer
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.indigo),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text("Student Admin",
                    style: TextStyle(color: Colors.white, fontSize: 20)),
                SizedBox(height: 10),
                Text("Control Student Applications",
                    style: TextStyle(color: Colors.white70))
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text("Dashboard"),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text("Download Reports"),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text("Download functionality coming soon")),
              );
            },
          ),
        ],
      ),
    );
  }

  /// Statistic Card
  Widget _buildStatCard(String title, int count, Color color) {
    return Expanded(
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color),
              ),
              const SizedBox(height: 10),
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }

  /// Application Navigation Card
  Widget _buildAppCard(BuildContext context, String title, IconData icon,
      Color color, Widget page) {
    return InkWell(
      onTap: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => page));
      },
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.8), color],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 40, color: Colors.white),
                const SizedBox(height: 10),
                Text(
                  title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';
import 'package:lums/pages/auth/login_page.dart';

import 'package:lums/pages/all_applications/gallery_booking.dart';
import 'package:lums/pages/all_applications/makeup_exam.dart';
import 'package:lums/pages/all_applications/partial_payment.dart';
import 'package:lums/pages/all_applications/bus_booking.dart';

class StudentDashboardPage extends StatefulWidget {
  const StudentDashboardPage({super.key});

  @override
  State<StudentDashboardPage> createState() => _StudentDashboardPageState();
}

class _StudentDashboardPageState extends State<StudentDashboardPage> {

  String userName = "";
  String role = "";

  int totalApplications = 0;
  int pendingApplications = 0;
  int approvedApplications = 0;
  int rejectedApplications = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    initLoad();
  }

  ////////////////////////////////////////////////////////////
  /// 🔥 INIT LOAD
  ////////////////////////////////////////////////////////////
  Future<void> initLoad() async {
    try {
      await loadUser();
      await loadStats();
    } catch (e) {
      print("STUDENT DASHBOARD ERROR: $e");
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  ////////////////////////////////////////////////////////////
  /// 🔥 LOAD USER PROFILE (SAFE)
  ////////////////////////////////////////////////////////////
  Future<void> loadUser() async {
    final user = SupabaseConfig.client.auth.currentUser;
    if (user == null) return;

    final data = await SupabaseConfig.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle(); // ✅ FIXED

    if (data == null) return;

    userName = data['name'] ?? '';
    role = data['role'] ?? '';
  }

  ////////////////////////////////////////////////////////////
  /// 🔥 LOAD ALL APPLICATION STATS (ALL TABLES)
  ////////////////////////////////////////////////////////////
  Future<void> loadStats() async {
    final user = SupabaseConfig.client.auth.currentUser;
    if (user == null) return;

    try {
      final gallery = await SupabaseConfig.client
          .from('gallery_bookings')
          .select('dept_status')
          .eq('user_id', user.id);

      final bus = await SupabaseConfig.client
          .from('bus_bookings')
          .select('dept_status')
          .eq('user_id', user.id);

      final exam = await SupabaseConfig.client
          .from('makeup_exams')
          .select('dept_status')
          .eq('user_id', user.id);

      final payment = await SupabaseConfig.client
          .from('partial_payments')
          .select('dept_status')
          .eq('user_id', user.id);

      /// 🔗 COMBINE ALL
      final all = [
        ...gallery,
        ...bus,
        ...exam,
        ...payment,
      ];

      totalApplications = all.length;

      pendingApplications =
          all.where((e) => e['dept_status'] == 'pending').length;

      approvedApplications =
          all.where((e) => e['dept_status'] == 'approved').length;

      rejectedApplications =
          all.where((e) => e['dept_status'] == 'rejected').length;

    } catch (e) {
      print("STATS ERROR: $e");
    }
  }

  ////////////////////////////////////////////////////////////
  /// 🔥 LOGOUT
  ////////////////////////////////////////////////////////////
  Future<void> logout() async {
    await SupabaseConfig.client.auth.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  ////////////////////////////////////////////////////////////
  /// UI
  ////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (role != 'student') {
      return const Scaffold(
        body: Center(child: Text("Access Denied")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: Text("Welcome $userName"),
        backgroundColor: Colors.teal,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          )
        ],
      ),

      drawer: _buildDrawer(context),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            /// 📊 STATS
            Row(
              children: [
                _buildStatCard("Total", totalApplications, Colors.blue),
                _buildStatCard("Pending", pendingApplications, Colors.orange),
                _buildStatCard("Approved", approvedApplications, Colors.green),
                _buildStatCard("Rejected", rejectedApplications, Colors.red),
              ],
            ),

            const SizedBox(height: 30),

            /// 📦 APPLICATION BUTTONS
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [

                  _buildAppCard(
                    context,
                    "Apply Gallery",
                    Icons.photo_library,
                    Colors.teal,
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
                    Colors.orange,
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

  ////////////////////////////////////////////////////////////
  /// 📂 DRAWER
  ////////////////////////////////////////////////////////////
  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.teal),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userName,
                    style: const TextStyle(color: Colors.white, fontSize: 20)),
                const SizedBox(height: 10),
                Text(role,
                    style: const TextStyle(color: Colors.white70))
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text("Dashboard"),
            onTap: () => Navigator.pop(context),
          ),

          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text("Logout"),
            onTap: logout,
          ),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// 📊 STAT CARD
  ////////////////////////////////////////////////////////////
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
              Text(title),
            ],
          ),
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// 📦 APP CARD
  ////////////////////////////////////////////////////////////
  Widget _buildAppCard(
      BuildContext context, String title, IconData icon,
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
                        fontWeight: FontWeight.bold))
              ],
            ),
          ),
        ),
      ),
    );
  }
}
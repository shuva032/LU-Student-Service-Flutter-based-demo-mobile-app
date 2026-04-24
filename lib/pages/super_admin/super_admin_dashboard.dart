import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';
import 'package:lums/pages/auth/login_page.dart';

import 'user_management.dart';
import 'application_management.dart';
import 'reports_page.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() =>
      _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {

  String name = "";
  String role = "";

  int totalUsers = 0; // only students
  int totalApplications = 0;
  int approvedCount = 0;
  int pendingCount = 0;
  int rejectedCount = 0;

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  /// 🔥 LOAD EVERYTHING
  Future<void> loadData() async {
    try {
      final user = SupabaseConfig.client.auth.currentUser;

      if (user == null) return;

      /// 🔹 GET PROFILE
      final profile = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      name = profile['name'] ?? '';
      role = profile['role'] ?? '';

      /// 🚨 SECURITY CHECK
      if (role != 'super_admin') {
        setState(() => loading = false);
        return;
      }

      /// 👤 ONLY STUDENTS
      final students = await SupabaseConfig.client
          .from('profiles')
          .select('id')
          .eq('role', 'student');

      totalUsers = students.length;

      /// 🔥 FETCH ALL APPLICATION TABLES
      final gallery = await SupabaseConfig.client
          .from('gallery_bookings')
          .select('dept_status, super_admin_status');

      final bus = await SupabaseConfig.client
          .from('bus_bookings')
          .select('dept_status, super_admin_status');

      final exam = await SupabaseConfig.client
          .from('makeup_exams')
          .select('dept_status, super_admin_status');

      final payment = await SupabaseConfig.client
          .from('partial_payments')
          .select('dept_status, super_admin_status');

      /// 🔗 COMBINE ALL
      final allApps = [
        ...gallery,
        ...bus,
        ...exam,
        ...payment,
      ];

      /// 🎯 FILTER: ONLY dept approved
      final filteredApps = allApps.where(
        (e) => e['dept_status'] == 'approved',
      ).toList();

      totalApplications = filteredApps.length;

      approvedCount = filteredApps
          .where((e) => e['super_admin_status'] == 'approved')
          .length;

      pendingCount = filteredApps
          .where((e) => e['super_admin_status'] == 'pending')
          .length;

      rejectedCount = filteredApps
          .where((e) => e['super_admin_status'] == 'rejected')
          .length;

    } catch (e) {
      print("ERROR: $e");
    }

    if (mounted) setState(() => loading = false);
  }

  /// 🔥 LOGOUT
  Future<void> logout() async {
    await SupabaseConfig.client.auth.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    /// 🚨 BLOCK NON SUPER ADMIN
    if (role != 'super_admin') {
      return const Scaffold(
        body: Center(child: Text("Access Denied")),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        title: Text("Super Admin - $name"),
        backgroundColor: Colors.black87,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          )
        ],
      ),

      drawer: _buildDrawer(),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            /// 📊 STATISTICS
            Row(
              children: [
                _statCard("Students", totalUsers, Colors.blue),
                _statCard("Applications", totalApplications, Colors.indigo),
                _statCard("Approved", approvedCount, Colors.green),
                _statCard("Pending", pendingCount, Colors.orange),
                _statCard("Rejected", rejectedCount, Colors.red),
              ],
            ),

            const SizedBox(height: 30),

            /// 📦 MODULES
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                children: [

                  _controlCard(
                    "User Management",
                    Icons.people,
                    Colors.blueGrey,
                    const UserManagementPage(),
                  ),

                  _controlCard(
                    "Final Approval",
                    Icons.verified,
                    Colors.green,
                    const ApplicationManagementPage(),
                  ),

                  _controlCard(
                    "Reports",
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
              Text(
                value.toString(),
                style: TextStyle(
                    fontSize: 22,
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

  Widget _controlCard(
      String title, IconData icon, Color color, Widget page) {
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
                Text(
                  title,
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.black87),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        color: Colors.white, fontSize: 18)),
                const SizedBox(height: 5),
                Text(role,
                    style: const TextStyle(color: Colors.white70)),
              ],
            ),
          ),

          const ListTile(
            leading: Icon(Icons.dashboard),
            title: Text("Dashboard"),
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
}
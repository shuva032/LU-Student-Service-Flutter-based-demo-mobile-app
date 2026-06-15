import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';
import 'package:luss/pages/auth/login_page.dart';

import 'user_management.dart';
import 'application_management.dart';
import 'reports_page.dart';

class SuperAdminDashboard extends StatefulWidget {
  const SuperAdminDashboard({super.key});

  @override
  State<SuperAdminDashboard> createState() => _SuperAdminDashboardState();
}

class _SuperAdminDashboardState extends State<SuperAdminDashboard> {
  bool loading = true;
  String? errorMessage; //nullable

  String name = "";
  String role = "";

  int totalStudents = 0;
  int totalAdmins = 0;

  int totalApplications = 0;
  int approvedCount = 0;
  int pendingCount = 0;
  int rejectedCount = 0;

  List<Map<String, dynamic>> recentApplications = [];

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  String _text(dynamic value) {
    final v = value?.toString().trim();
    if (v == null || v.isEmpty) return '-';
    return v;
  }

  Future<void> loadDashboardData() async {
    if (mounted) {
      setState(() {
        loading = true;
        errorMessage = null;
      });
    }

    try {
      final currentUser = SupabaseConfig.client.auth.currentUser;

      if (currentUser == null) {
        throw Exception("User not logged in");
      }

      final profile = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('id', currentUser.id)
          .single();

      name = _text(profile['name']);
      role = _text(profile['role']);

      if (role != 'super_admin') {
        //Role Based Access Control (RBAC) Implement
        if (mounted) {
          setState(() {
            loading = false; //user not authorized so data will not load
          });
        }
        return; //stop loading data if user is not super admin
      }

      final users = await SupabaseConfig.client
          .from('profiles')
          .select('id, role');

      final allUsers = (users as List)
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      totalStudents = allUsers
          .where((e) => _text(e['role']) == 'student')
          .length;

      totalAdmins = allUsers.where((e) => _text(e['role']) == 'admin').length;

      final gallery = await SupabaseConfig.client
          .from('gallery_bookings')
          .select();

      final bus = await SupabaseConfig.client.from('bus_bookings').select();

      final exam = await SupabaseConfig.client.from('makeup_exams').select();

      final payment = await SupabaseConfig.client
          .from('partial_payments')
          .select();

      final allApps = [
        ...(gallery as List).map(
          (e) => {...Map<String, dynamic>.from(e), 'type': 'Gallery'},
        ),
        ...(bus as List).map(
          (e) => {...Map<String, dynamic>.from(e), 'type': 'Bus'},
        ),
        ...(exam as List).map(
          (e) => {...Map<String, dynamic>.from(e), 'type': 'Exam'},
        ),
        ...(payment as List).map(
          (e) => {...Map<String, dynamic>.from(e), 'type': 'Payment'},
        ),
      ];

      totalApplications = allApps.length;

      approvedCount = allApps
          .where((e) => _text(e['super_admin_status']) == 'approved')
          .length;

      pendingCount = allApps
          .where((e) => _text(e['super_admin_status']) == 'pending')
          .length;

      rejectedCount = allApps
          .where((e) => _text(e['super_admin_status']) == 'rejected')
          .length;

      recentApplications = allApps.take(5).toList();
    } catch (e) {
      debugPrint("DASHBOARD ERROR: $e");
      errorMessage = e.toString();
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> logout() async {
    await SupabaseConfig.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _buildStatBox(String title, int value, IconData icon, Color color) {
    return Expanded(
      //available space according to screen
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 10),
            Text(
              value.toString(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            Text(title),
          ],
        ),
      ),
    );
  }

  Widget _serviceButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 34),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentApplicationCard(Map<String, dynamic> app) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.teal,
          child: Text(
            _text(app['type'])[0],
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text(_text(app['name'])),
        subtitle: Text("${_text(app['type'])} • ${_text(app['department'])}"),
        trailing: Chip(label: Text(_text(app['super_admin_status']))),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (role != 'super_admin') {
      return const Scaffold(body: Center(child: Text("Access Denied")));
    }

    if (errorMessage != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text("Error:\n$errorMessage", textAlign: TextAlign.center),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.teal,
        elevation: 0,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadDashboardData,
          ),
          IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        ],
      ),

      body: RefreshIndicator(
        onRefresh: loadDashboardData,
        child: ListView(
          padding: const EdgeInsets.all(20),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 6),
                ],
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: Colors.teal.shade100,
                    child: const Icon(
                      Icons.admin_panel_settings,
                      size: 35,
                      color: Colors.teal,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(role, style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              "Statistics",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _buildStatBox(
                  "Students",
                  totalStudents,
                  Icons.school,
                  Colors.blue,
                ),
                const SizedBox(width: 12),
                _buildStatBox(
                  "Admins",
                  totalAdmins,
                  Icons.admin_panel_settings,
                  Colors.deepPurple,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _buildStatBox(
                  "Applications",
                  totalApplications,
                  Icons.description,
                  Colors.orange,
                ),
                const SizedBox(width: 12),
                _buildStatBox(
                  "Approved",
                  approvedCount,
                  Icons.check_circle,
                  Colors.green,
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                _buildStatBox(
                  "Pending",
                  pendingCount,
                  Icons.pending,
                  Colors.amber,
                ),
                const SizedBox(width: 12),
                _buildStatBox(
                  "Rejected",
                  rejectedCount,
                  Icons.cancel,
                  Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              "Services",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 18),

            _serviceButton(
              title: "User Management",
              icon: Icons.people,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const UserManagementPage()),
                );
              },
            ),

            const SizedBox(height: 16),

            _serviceButton(
              title: "Application List",
              icon: Icons.verified,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ApplicationManagementPage(),
                  ),
                );
              },
            ),

            const SizedBox(height: 16),

            _serviceButton(
              title: "Reports",
              icon: Icons.bar_chart,
              color: Colors.deepPurple,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ReportsPage()),
                );
              },
            ),

            const SizedBox(height: 20),

            const Text(
              "Recent Applications",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 14),

            if (recentApplications.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text("No applications found")),
              )
            else
              ...recentApplications
                  .map((app) => _recentApplicationCard(app))
                  .toList(),
          ],
        ),
      ),
    );
  }
}

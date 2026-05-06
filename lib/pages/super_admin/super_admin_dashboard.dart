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

class _SuperAdminDashboardState
    extends State<SuperAdminDashboard> {

  bool loading = true;
  String? errorMessage;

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

  /// 🔥 LOAD DASHBOARD DATA
  Future<void> loadDashboardData() async {

    if (mounted) {
      setState(() {
        loading = true;
        errorMessage = null;
      });
    }

    try {

      final currentUser =
          SupabaseConfig.client.auth.currentUser;

      if (currentUser == null) {
        throw Exception("User not logged in");
      }

      /// 🔥 FETCH CURRENT PROFILE
      final profile = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('id', currentUser.id)
          .single();

      name = _text(profile['name']);
      role = _text(profile['role']);

      /// 🚫 SECURITY CHECK
      if (role != 'super_admin') {

        if (mounted) {
          setState(() {
            loading = false;
          });
        }

        return;
      }

      /// 🔥 FETCH USERS
      final users = await SupabaseConfig.client
          .from('profiles')
          .select('id, role');

      final allUsers = (users as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      totalStudents = allUsers
          .where((e) => _text(e['role']) == 'student')
          .length;

      totalAdmins = allUsers
          .where((e) => _text(e['role']) == 'admin')
          .length;

      /// 🔥 FETCH ALL APPLICATION TABLES
      final gallery = await SupabaseConfig.client
          .from('gallery_bookings')
          .select();

      final bus = await SupabaseConfig.client
          .from('bus_bookings')
          .select();

      final exam = await SupabaseConfig.client
          .from('makeup_exams')
          .select();

      final payment = await SupabaseConfig.client
          .from('partial_payments')
          .select();

      /// 🔥 COMBINE ALL APPLICATIONS
      final allApps = [

        ...(gallery as List).map((e) => {
          ...Map<String, dynamic>.from(e),
          'type': 'Gallery',
        }),

        ...(bus as List).map((e) => {
          ...Map<String, dynamic>.from(e),
          'type': 'Bus',
        }),

        ...(exam as List).map((e) => {
          ...Map<String, dynamic>.from(e),
          'type': 'Exam',
        }),

        ...(payment as List).map((e) => {
          ...Map<String, dynamic>.from(e),
          'type': 'Payment',
        }),
      ];

      totalApplications = allApps.length;

      approvedCount = allApps.where((e) =>
      _text(e['super_admin_status']) == 'approved'
      ).length;

      pendingCount = allApps.where((e) =>
      _text(e['super_admin_status']) == 'pending'
      ).length;

      rejectedCount = allApps.where((e) =>
      _text(e['super_admin_status']) == 'rejected'
      ).length;

      /// 🔥 RECENT APPLICATIONS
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

  /// 🔥 LOGOUT
  Future<void> logout() async {

    await SupabaseConfig.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
          (route) => false,
    );
  }

  Widget _statCard(
      String title,
      int value,
      Color color,
      IconData icon,
      ) {

    return Expanded(
      child: Card(

        elevation: 6,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),

        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [

              Icon(
                icon,
                color: color,
                size: 32,
              ),

              const SizedBox(height: 12),

              Text(
                value.toString(),

                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),

              const SizedBox(height: 8),

              Text(
                title,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _moduleCard(
      String title,
      IconData icon,
      Color color,
      Widget page,
      ) {

    return InkWell(

      borderRadius: BorderRadius.circular(18),

      onTap: () {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => page,
          ),
        );
      },

      child: Card(

        elevation: 6,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),

        child: Container(

          decoration: BoxDecoration(

            borderRadius: BorderRadius.circular(18),

            gradient: LinearGradient(
              colors: [
                color.withOpacity(0.7),
                color,
              ],
            ),
          ),

          child: Center(

            child: Column(

              mainAxisAlignment:
              MainAxisAlignment.center,

              children: [

                Icon(
                  icon,
                  size: 42,
                  color: Colors.white,
                ),

                const SizedBox(height: 12),

                Text(
                  title,

                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _recentApplicationCard(
      Map<String, dynamic> app,
      ) {

    return Card(

      margin: const EdgeInsets.only(bottom: 10),

      child: ListTile(

        leading: CircleAvatar(
          backgroundColor: Colors.black87,
          child: Text(
            _text(app['type'])[0],
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
        ),

        title: Text(
          _text(app['name']),
        ),

        subtitle: Text(
          "${_text(app['type'])} • ${_text(app['department'])}",
        ),

        trailing: Chip(
          label: Text(
            _text(app['super_admin_status']),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {

      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    /// 🚫 BLOCK NON SUPER ADMIN
    if (role != 'super_admin') {

      return const Scaffold(
        body: Center(
          child: Text("Access Denied"),
        ),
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
            onPressed: loadDashboardData,
          ),

          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),

      drawer: Drawer(

        child: ListView(

          children: [

            DrawerHeader(

              decoration: const BoxDecoration(
                color: Colors.black87,
              ),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.admin_panel_settings,
                      size: 34,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    name,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    role,

                    style: const TextStyle(
                      color: Colors.white70,
                    ),
                  ),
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
      ),

      body: errorMessage != null

          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            "Error:\n$errorMessage",
            textAlign: TextAlign.center,
          ),
        ),
      )

          : RefreshIndicator(

        onRefresh: loadDashboardData,

        child: SingleChildScrollView(

          physics:
          const AlwaysScrollableScrollPhysics(),

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              /// 🔥 USER STATISTICS
              Row(
                children: [

                  _statCard(
                    "Students",
                    totalStudents,
                    Colors.blue,
                    Icons.school,
                  ),

                  const SizedBox(width: 12),

                  _statCard(
                    "Admins",
                    totalAdmins,
                    Colors.deepPurple,
                    Icons.admin_panel_settings,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              /// 🔥 APPLICATION STATISTICS
              Row(
                children: [

                  _statCard(
                    "Applications",
                    totalApplications,
                    Colors.indigo,
                    Icons.description,
                  ),

                  const SizedBox(width: 12),

                  _statCard(
                    "Approved",
                    approvedCount,
                    Colors.green,
                    Icons.check_circle,
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Row(
                children: [

                  _statCard(
                    "Pending",
                    pendingCount,
                    Colors.orange,
                    Icons.pending,
                  ),

                  const SizedBox(width: 12),

                  _statCard(
                    "Rejected",
                    rejectedCount,
                    Colors.red,
                    Icons.cancel,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              /// 🔥 MODULES
              GridView.count(

                shrinkWrap: true,

                physics:
                const NeverScrollableScrollPhysics(),

                crossAxisCount: 2,

                crossAxisSpacing: 16,
                mainAxisSpacing: 16,

                children: [

                  _moduleCard(
                    "User Management",
                    Icons.people,
                    Colors.blueGrey,
                    const UserManagementPage(),
                  ),

                  _moduleCard(
                    "Final Approval",
                    Icons.verified,
                    Colors.green,
                    const ApplicationManagementPage(),
                  ),

                  _moduleCard(
                    "Reports",
                    Icons.bar_chart,
                    Colors.teal,
                    const ReportsPage(),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              /// 🔥 RECENT APPLICATIONS
              const Text(
                "Recent Applications",

                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              recentApplications.isEmpty

                  ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    "No applications found",
                  ),
                ),
              )

                  : Column(
                children: recentApplications
                    .map(
                      (app) =>
                      _recentApplicationCard(app),
                )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
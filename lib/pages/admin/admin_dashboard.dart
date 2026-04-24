import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';
import 'package:lums/pages/auth/login_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {

  String name = "";
  String role = "";
  String department = "";

  bool loading = true;

  int selectedIndex = 0;

  List<Map<String, dynamic>> applications = [];

  int total = 0;
  int pending = 0;
  int approved = 0;
  int rejected = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  ////////////////////////////////////////////////////////////
  /// 🔥 LOAD DATA (ALL TABLES)
  ////////////////////////////////////////////////////////////
  Future<void> loadData() async {
    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) return;

      /// ✅ SAFE PROFILE FETCH
      final profile = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        print("❌ Profile not found");
        return;
      }

      name = profile['name'] ?? '';
      role = profile['role'] ?? '';
      department = profile['department'] ?? '';

      if (role != 'admin') {
        setState(() => loading = false);
        return;
      }

      /// 🔥 FETCH ALL TABLES
      final gallery = await SupabaseConfig.client
          .from('gallery_bookings')
          .select()
          .eq('department', department);

      final bus = await SupabaseConfig.client
          .from('bus_bookings')
          .select()
          .eq('department', department);

      final exam = await SupabaseConfig.client
          .from('makeup_exams')
          .select()
          .eq('department', department);

      final payment = await SupabaseConfig.client
          .from('partial_payments')
          .select()
          .eq('department', department);

      /// 🔗 COMBINE ALL
      applications = [
        ...gallery.map((e) => {...e, 'type': 'Gallery'}),
        ...bus.map((e) => {...e, 'type': 'Bus'}),
        ...exam.map((e) => {...e, 'type': 'Exam'}),
        ...payment.map((e) => {...e, 'type': 'Payment'}),
      ];

      /// 📊 STATS
      total = applications.length;
      pending = applications.where((e) => e['dept_status'] == 'pending').length;
      approved = applications.where((e) => e['dept_status'] == 'approved').length;
      rejected = applications.where((e) => e['dept_status'] == 'rejected').length;

    } catch (e) {
      print("🔥 ERROR: $e");
    }

    setState(() => loading = false);
  }

  ////////////////////////////////////////////////////////////
  /// 🔁 UPDATE STATUS
  ////////////////////////////////////////////////////////////
  Future<void> updateStatus(Map app, String status) async {
    String table = "";

    switch (app['type']) {
      case 'Gallery':
        table = 'gallery_bookings';
        break;
      case 'Bus':
        table = 'bus_bookings';
        break;
      case 'Exam':
        table = 'makeup_exams';
        break;
      case 'Payment':
        table = 'partial_payments';
        break;
    }

    await SupabaseConfig.client
        .from(table)
        .update({'dept_status': status})
        .eq('id', app['id']);

    loadData();
  }

  ////////////////////////////////////////////////////////////
  /// 🔓 LOGOUT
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
  /// 📊 DASHBOARD BODY
  ////////////////////////////////////////////////////////////
  Widget buildDashboard() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [

          /// 📊 STATS
          Row(
            children: [
              _statCard("Total", total, Colors.blue),
              _statCard("Pending", pending, Colors.orange),
              _statCard("Approved", approved, Colors.green),
              _statCard("Rejected", rejected, Colors.red),
            ],
          ),

          const SizedBox(height: 20),

          /// 📋 LIST
          Expanded(
            child: applications.isEmpty
                ? const Center(child: Text("No applications"))
                : ListView.builder(
                    itemCount: applications.length,
                    itemBuilder: (context, index) {

                      final app = applications[index];

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: Padding(
                          padding: const EdgeInsets.all(12),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Text(app['name'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),

                              Text("Type: ${app['type']}"),

                              if (app['type'] == 'Gallery')
                                Text("Event: ${app['event_title']}"),

                              if (app['type'] == 'Bus')
                                Text("Route: ${app['route']}"),

                              if (app['type'] == 'Exam')
                                Text("Course: ${app['course_title']}"),

                              if (app['type'] == 'Payment')
                                Text("Amount: ${app['requested_amount']}"),

                              Text("Status: ${app['dept_status']}"),

                              const SizedBox(height: 10),

                              if (app['dept_status'] == 'pending')
                                Row(
                                  children: [
                                    ElevatedButton(
                                      onPressed: () =>
                                          updateStatus(app, 'approved'),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.green),
                                      child: const Text("Approve"),
                                    ),
                                    const SizedBox(width: 10),
                                    ElevatedButton(
                                      onPressed: () =>
                                          updateStatus(app, 'rejected'),
                                      style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red),
                                      child: const Text("Reject"),
                                    ),
                                  ],
                                )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          )
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// UI
  ////////////////////////////////////////////////////////////
  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (role != 'admin') {
      return const Scaffold(
        body: Center(child: Text("Access Denied")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text("Department Head - $name ($department)"),
      ),

      /// ✅ SIDEBAR
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.indigo),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: const TextStyle(color: Colors.white)),
                  Text(role, style: const TextStyle(color: Colors.white70)),
                  Text(department,
                      style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text("Dashboard"),
              onTap: () {
                setState(() => selectedIndex = 0);
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: logout,
            ),
          ],
        ),
      ),

      body: buildDashboard(),

      /// ✅ BOTTOM NAV
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (i) => setState(() => selectedIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard), label: "Dashboard"),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: "Settings"),
        ],
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// 📊 CARD
  ////////////////////////////////////////////////////////////
  Widget _statCard(String title, int value, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(value.toString(),
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: color)),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}
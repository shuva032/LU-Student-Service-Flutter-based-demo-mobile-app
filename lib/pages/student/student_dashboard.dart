import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';
import 'package:luss/pages/auth/login_page.dart';

import 'package:luss/pages/all_applications/gallery_booking.dart';
import 'package:luss/pages/all_applications/makeup_exam.dart';
import 'package:luss/pages/all_applications/partial_payment.dart';
import 'package:luss/pages/all_applications/bus_booking.dart';
import 'package:luss/pages/student/student_applications_page.dart';

class StudentDashboardPage extends StatefulWidget {
  const StudentDashboardPage({super.key});

  @override
  State<StudentDashboardPage> createState() => _StudentDashboardPageState();
}

class _StudentDashboardPageState extends State<StudentDashboardPage> {
  String userName = "";
  String role = "";
  String email = "";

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

  Future<void> initLoad() async {
    try {
      await loadUser();
      await loadStats();
    } catch (e) {
      debugPrint("ERROR: $e");
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> loadUser() async {
    final user = SupabaseConfig.client.auth.currentUser;
    if (user == null) return;

    email = user.email ?? '';

    final data = await SupabaseConfig.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return;

    setState(() {
      userName = data['name'] ?? '';
      role = data['role'] ?? '';
    });
  }

  Future<void> loadStats() async {
    final user = SupabaseConfig.client.auth.currentUser;
    if (user == null) return;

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

    final all = [...gallery, ...bus, ...exam, ...payment];

    setState(() {
      totalApplications = all.length;
      pendingApplications = all
          .where((e) => e['dept_status'] == 'pending')
          .length;
      approvedApplications = all
          .where((e) => e['dept_status'] == 'approved')
          .length;
      rejectedApplications = all
          .where((e) => e['dept_status'] == 'rejected')
          .length;
    });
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

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (role != 'student') {
      return const Scaffold(body: Center(child: Text("Access Denied")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.teal),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 32, color: Colors.teal),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(role, style: const TextStyle(color: Colors.white70)),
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

      appBar: AppBar(
        backgroundColor: Colors.teal,
        title: const Text(
          "Student Dashboard",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () async {
              setState(() => isLoading = true);

              await initLoad();

              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Dashboard refreshed"),
                    duration: Duration(seconds: 1),
                  ),
                );
              }
            },
          ),

          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: logout,
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 5),
                ],
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Color(0xFFE8D9FF),
                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: Colors.deepPurple,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Name: $userName",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.email, size: 16),
                          const SizedBox(width: 6),
                          Text(
                            SupabaseConfig.client.auth.currentUser?.email ?? '',
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            //           Center(
            //             child: const Text(
            //              "Booking Status",
            //             style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            //           ),
            //         ),
            const Text(
              "Booking Status",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                _statusBox(
                  title: "Total",
                  count: totalApplications,
                  icon: Icons.list,
                  color: Colors.blue,
                ),
                _statusBox(
                  title: "Pending",
                  count: pendingApplications,
                  icon: Icons.access_time,
                  color: Colors.orange,
                ),
                _statusBox(
                  title: "Approved",
                  count: approvedApplications,
                  icon: Icons.check_circle,
                  color: Colors.green,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const StudentApplicationsPage(
                          filterStatus: 'approved',
                        ),
                      ),
                    );
                  },
                ),
                _statusBox(
                  title: "Rejected",
                  count: rejectedApplications,
                  icon: Icons.cancel,
                  color: Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 20),

            const Text(
              "Services",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),

            const SizedBox(height: 10),

            _serviceTile(
              "Bus Booking",
              Icons.directions_bus,
              Colors.deepPurple,
              const BusBookingPage(),
            ),

            _serviceTile(
              "Gallery Booking",
              Icons.image,
              Colors.pink,
              const GalleryBookingPage(),
            ),

            _serviceTile(
              "Makeup Exam",
              Icons.star,
              Colors.amber,
              const MakeupExamPage(),
            ),

            _serviceTile(
              "Partial Payment",
              Icons.payment,
              Colors.teal,
              const PartialPaymentPage(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusBox({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
          ),
          child: Column(
            children: [
              Text(title, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 5),
                  Text(
                    count.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _serviceTile(String title, IconData icon, Color color, Widget page) {
    //reuseable custom widget method
    return InkWell(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (_) => page));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

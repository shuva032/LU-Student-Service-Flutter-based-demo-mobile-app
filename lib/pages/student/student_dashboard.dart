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
  State<StudentDashboardPage> createState() =>
      _StudentDashboardPageState();
}

class _StudentDashboardPageState
    extends State<StudentDashboardPage> {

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

  Future<void> initLoad() async {
    try {
      await loadUser();
      await loadStats();
    } catch (e) {
      print("ERROR: $e");
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  Future<void> loadUser() async {
    final user = SupabaseConfig.client.auth.currentUser;

    if (user == null) return;

    final data = await SupabaseConfig.client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (data == null) return;

    userName = data['name'] ?? '';
    role = data['role'] ?? '';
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

    final all = [
      ...gallery,
      ...bus,
      ...exam,
      ...payment,
    ];

    totalApplications = all.length;

    pendingApplications =
        all.where(
          (e) => e['dept_status'] == 'pending',
        ).length;

    approvedApplications =
        all.where(
          (e) => e['dept_status'] == 'approved',
        ).length;

    rejectedApplications =
        all.where(
          (e) => e['dept_status'] == 'rejected',
        ).length;
  }

  ////////////////////////////////////////////////////////////
  /// 🔥 LOGOUT
  ////////////////////////////////////////////////////////////

  Future<void> logout() async {

    await SupabaseConfig.client.auth.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (role != 'student') {
      return const Scaffold(
        body: Center(
          child: Text("Access Denied"),
        ),
      );
    }

    return Scaffold(

      backgroundColor: const Color(0xFFF4F6FA),

      ////////////////////////////////////////////////////////////
      /// 🔥 DRAWER
      ////////////////////////////////////////////////////////////

      drawer: Drawer(

        child: ListView(
          padding: EdgeInsets.zero,

          children: [

            DrawerHeader(

              decoration: const BoxDecoration(
                color: Colors.teal,
              ),

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                mainAxisAlignment:
                MainAxisAlignment.end,

                children: [

                  const CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,

                    child: Icon(
                      Icons.person,
                      size: 32,
                      color: Colors.teal,
                    ),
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

      ////////////////////////////////////////////////////////////
      /// 🔥 APP BAR
      ////////////////////////////////////////////////////////////

      appBar: AppBar(

        backgroundColor: Colors.teal,

        title: const Text(
          "Student Dashboard",

          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        /// 🔥 MENU ICON
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(
              Icons.menu,
              color: Colors.white,
            ),

            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),

        actions: [

          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Colors.white,
            ),

            onPressed: logout,
          ),
        ],
      ),

      ////////////////////////////////////////////////////////////
      /// 🔥 BODY
      ////////////////////////////////////////////////////////////

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            //////////////////////////////////////////////////////
            /// 👤 PROFILE CARD
            //////////////////////////////////////////////////////

            Container(

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                BorderRadius.circular(15),

                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                  )
                ],
              ),

              child: Row(

                children: [

                  const CircleAvatar(
                    radius: 30,

                    backgroundColor:
                    Color(0xFFE8D9FF),

                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: Colors.deepPurple,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      Text(
                        userName,

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: const [

                          Icon(Icons.email, size: 16),

                          SizedBox(width: 6),

                          Text("student@email.com"),
                        ],
                      ),

                      const SizedBox(height: 6),

                      Row(
                        children: const [

                          Icon(Icons.phone, size: 16),

                          SizedBox(width: 6),

                          Text("+880xxxxxxxxxx"),
                        ],
                      ),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            //////////////////////////////////////////////////////
            /// 📊 BOOKING STATUS
            //////////////////////////////////////////////////////

            const Text(
              "Booking Status",

              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              children: [

                _statusBox(
                  "Total",
                  totalApplications,
                  Icons.list,
                  Colors.blue,
                ),

                _statusBox(
                  "Pending",
                  pendingApplications,
                  Icons.access_time,
                  Colors.orange,
                ),

                _statusBox(
                  "Approved",
                  approvedApplications,
                  Icons.check_circle,
                  Colors.green,
                ),

                _statusBox(
                  "Rejected",
                  rejectedApplications,
                  Icons.cancel,
                  Colors.red,
                ),
              ],
            ),

            const SizedBox(height: 20),

            //////////////////////////////////////////////////////
            /// 🧾 SERVICES
            //////////////////////////////////////////////////////

            const Text(
              "Services",

              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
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

  ////////////////////////////////////////////////////////////
  /// 📊 STATUS BOX
  ////////////////////////////////////////////////////////////

  Widget _statusBox(
      String title,
      int count,
      IconData icon,
      Color color,
      ) {

    return Expanded(

      child: Container(

        margin: const EdgeInsets.symmetric(
          horizontal: 4,
        ),

        padding: const EdgeInsets.all(10),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
          BorderRadius.circular(12),

          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
            )
          ],
        ),

        child: Column(

          children: [

            Text(
              title,
              style: const TextStyle(fontSize: 12),
            ),

            const SizedBox(height: 5),

            Row(

              mainAxisAlignment:
              MainAxisAlignment.center,

              children: [

                Icon(
                  icon,
                  color: color,
                  size: 18,
                ),

                const SizedBox(width: 5),

                Text(
                  count.toString(),

                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  ////////////////////////////////////////////////////////////
  /// 🧾 SERVICE TILE
  ////////////////////////////////////////////////////////////

  Widget _serviceTile(
      String title,
      IconData icon,
      Color color,
      Widget page,
      ) {

    return InkWell(

      onTap: () {

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => page,
          ),
        );
      },

      child: Container(

        margin: const EdgeInsets.only(bottom: 12),

        padding: const EdgeInsets.symmetric(
          vertical: 14,
        ),

        decoration: BoxDecoration(

          color: Colors.white,

          borderRadius:
          BorderRadius.circular(15),

          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
            )
          ],
        ),

        child: Row(

          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            Icon(
              icon,
              color: color,
            ),

            const SizedBox(width: 10),

            Text(
              title,

              style: const TextStyle(
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
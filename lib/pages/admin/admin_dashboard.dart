import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';
import 'package:luss/pages/auth/login_page.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState(); //method createstate call and state change UI
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {   //parent class state features extend
  bool loading = true;
  String? errorMessage;

  String name = '';
  String role = '';
  String department = '';

  int selectedIndex = 0;

  List<Map<String, dynamic>> applications = [];

  int total = 0;
  int pending = 0;
  int approved = 0;
  int rejected = 0;

  @override
  void initState() {     //screen data load
    super.initState();
    loadData();
  }

  String safeText(dynamic value) {          //reduce space
    if (value == null) return '-';
    final text = value.toString().trim();
    return text.isEmpty ? '-' : text;
  }

  Future<List<Map<String, dynamic>>> _fetchTable(
    String tableName,
    String typeName,
  ) async {
    final response = await SupabaseConfig.client
        .from(tableName)
        .select()
        .eq('department', department)
        .order('created_at', ascending: false); //show latest application

    final list = (response as List)
        .map((e) => Map<String, dynamic>.from(e as Map))   //convert row to map then tolist
        .toList();

    return list
        .map((row) => {...row, 'type': typeName, 'table': tableName})
        .toList();
  }

  Future<void> loadData() async {     //wait for data to load
    if (mounted) {               //screen present or not
      setState(() {                //UI update
        loading = true;
        errorMessage = null;
      });
    }

    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) {
        throw Exception('No logged in user');
      }

      final profile = await SupabaseConfig.client
          .from('profiles')
          .select('name, role, department')
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        throw Exception('Profile not found');
      }

      name = safeText(profile['name']);//safeText handles nulls
      role = safeText(profile['role']);
      department = safeText(profile['department']);

      if (role != 'admin') {
        if (mounted) {
          setState(() {
            loading = false;
          });
        }
        return;
      }

      final results = await Future.wait([         //run multiiple asynchronus task
        _fetchTable('gallery_bookings', 'Gallery'),
        _fetchTable('bus_bookings', 'Bus'),
        _fetchTable('makeup_exams', 'Exam'),
        _fetchTable('partial_payments', 'Payment'),
      ]);

      final allApps = results.expand((e) => e).toList();//expand() flattens them into one single list containing all applications from all four tables.

      applications = allApps.where((app) {
        final deptStatus = safeText(app['dept_status']).toLowerCase();
        return deptStatus == 'pending' ||
            deptStatus == 'approved' ||
            deptStatus == 'rejected';
      }).toList();

      total = applications.length;
      pending = applications
          .where((e) => safeText(e['dept_status']).toLowerCase() == 'pending')
          .length;
      approved = applications
          .where((e) => safeText(e['dept_status']).toLowerCase() == 'approved')
          .length;
      rejected = applications
          .where((e) => safeText(e['dept_status']).toLowerCase() == 'rejected')
          .length;
    } catch (e) {
      debugPrint("ADMIN DASHBOARD ERROR: $e");//throw an error
      errorMessage = e.toString();
      applications = [];
    }

    if (mounted) {
      setState(() {
        loading = false;//
      });
    }
  }

//Update mehtod

  Future<void> updateStatus(Map<String, dynamic> app, String status) async {
    final table = safeText(app['table']);//check which table the application belong if nothing then return dash

    if (table == '-') return;

    try {
      await SupabaseConfig.client
          .from(table)
          .update({'dept_status': status})//updated dept statue it will show approved or rejected
          .eq('id', app['id']);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Application $status successfully")),//niche snackbar e pop up hobe data reload hobe
      );

      await loadData();
    } catch (e) {
      debugPrint("UPDATE STATUS ERROR: $e");
      ScaffoldMessenger.of(                       //current screen access
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to update status: $e")));
    }
  }

  //Logout method

  Future<void> logout() async {
    await SupabaseConfig.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(            //user cannot press the back button after logout
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _statCard(String title, int value, Color color) {           //reuseable widget for card 
    return Expanded(                                                //Expanded makes the card take equal width when placed in a Row. 
      child: Card(
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Text(
                value.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: color,
                ),
              ),
              const SizedBox(height: 8),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '$label: ${safeText(value)}',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Map<String, dynamic> app) { //buildcard application er jonno ui card create kore app parameter e supabase teke asha application store hoy
    final type = safeText(app['type']);
    final deptStatus = safeText(app['dept_status']);//safetext return empty string not reduce app crash
    final superStatus = safeText(app['super_admin_status']);
    final nameValue = safeText(app['name']);//variable value can't change after applying final

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    nameValue,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(label: Text(type), backgroundColor: Colors.indigo.shade50),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(
                  label: Text("Dept: $deptStatus"),
                  backgroundColor: Colors.orange.shade50,
                ),
                Chip(
                  label: Text("Super: $superStatus"),
                  backgroundColor: Colors.green.shade50,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _detailRow(Icons.badge, 'Student ID', app['student_id']),
            _detailRow(Icons.school, 'Department', app['department']),
            _detailRow(Icons.access_time, 'Created', app['created_at']),

            if (type == 'Gallery') ...[
              _detailRow(Icons.email, 'Email', app['email']),
              _detailRow(Icons.phone, 'Phone', app['phone']),
              _detailRow(Icons.event, 'Event Title', app['event_title']),
              _detailRow(Icons.description, 'Description', app['description']),
              _detailRow(Icons.calendar_today, 'Event Date', app['event_date']),
            ] else if (type == 'Bus') ...[
              _detailRow(Icons.phone, 'Phone', app['phone']),
              _detailRow(Icons.event, 'Event', app['event']),
              _detailRow(Icons.alt_route, 'Route', app['route']),
              _detailRow(
                Icons.location_on,
                'Pickup Point',
                app['pickup_point'],
              ),
              _detailRow(
                Icons.calendar_today,
                'Travel Date',
                app['travel_date'],
              ),
              _detailRow(
                Icons.confirmation_number,
                'Seat Count',
                app['seat_count'],
              ),
              _detailRow(Icons.notes, 'Purpose', app['purpose']),
            ] else if (type == 'Exam') ...[
              _detailRow(Icons.class_, 'Semester', app['semester']),
              _detailRow(Icons.code, 'Course Code', app['course_code']),
              _detailRow(Icons.menu_book, 'Course Title', app['course_title']),
              _detailRow(
                Icons.calendar_today,
                'Missed Exam Date',
                app['missed_exam_date'],
              ),
              _detailRow(Icons.notes, 'Reason', app['reason']),
            ] else if (type == 'Payment') ...[
              _detailRow(Icons.class_, 'Semester', app['semester']),
              _detailRow(Icons.attach_money, 'Total Fee', app['total_fee']),
              _detailRow(Icons.payments, 'Paid Amount', app['paid_amount']),
              _detailRow(
                Icons.request_page,
                'Requested Amount',
                app['requested_amount'],
              ),
              _detailRow(Icons.notes, 'Reason', app['reason']),
            ],

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),

            if (deptStatus == 'pending')
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => updateStatus(app, 'approved'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text("Approve"),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => updateStatus(app, 'rejected'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text("Reject"),
                    ),
                  ),
                ],
              )
            else
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "Already $deptStatus",
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildDashboard() {
    return RefreshIndicator(
      onRefresh: loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                _statCard("Total", total, Colors.blue),
                const SizedBox(width: 12),
                _statCard("Pending", pending, Colors.orange),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _statCard("Approved", approved, Colors.green),
                const SizedBox(width: 12),
                _statCard("Rejected", rejected, Colors.red),
              ],
            ),
            const SizedBox(height: 20),
            applications.isEmpty
                ? const Padding(
                    padding: EdgeInsets.only(top: 120),
                    child: Center(child: Text("No applications")),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: applications.length,
                    itemBuilder: (context, index) {
                      final app = applications[index];
                      return _buildCard(app);
                    },
                  ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (role != 'admin') {
      return const Scaffold(body: Center(child: Text("Access Denied")));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: Text("Department Head - $name ($department)"),
        backgroundColor: const Color.fromARGB(206, 4, 106, 96),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: loadData),
          IconButton(icon: const Icon(Icons.logout), onPressed: logout),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Colors.indigo),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const CircleAvatar(radius: 26, child: Icon(Icons.person)),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                  const SizedBox(height: 4),
                  Text(role, style: const TextStyle(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text(
                    department,
                    style: const TextStyle(color: Colors.white70),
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
          : buildDashboard(),
    );
  }
}

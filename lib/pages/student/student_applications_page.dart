import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class StudentApplicationsPage extends StatefulWidget {
  const StudentApplicationsPage({super.key});

  @override
  State<StudentApplicationsPage> createState() =>
      _StudentApplicationsPageState();
}

class _StudentApplicationsPageState
    extends State<StudentApplicationsPage> {

  bool loading = true;
  List<Map<String, dynamic>> applications = [];

  @override
  void initState() {
    super.initState();
    loadApplications();
  }

  /// 🔥 FETCH ALL APPLICATIONS
  Future<void> loadApplications() async {
    try {
      final user = SupabaseConfig.client.auth.currentUser;
      if (user == null) return;

      final gallery = await SupabaseConfig.client
          .from('gallery_bookings')
          .select()
          .eq('user_id', user.id);

      final bus = await SupabaseConfig.client
          .from('bus_bookings')
          .select()
          .eq('user_id', user.id);

      final exam = await SupabaseConfig.client
          .from('makeup_exams')
          .select()
          .eq('user_id', user.id);

      final payment = await SupabaseConfig.client
          .from('partial_payments')
          .select()
          .eq('user_id', user.id);

      applications = [
        ...gallery.map((e) => {...e, 'type': 'Gallery'}),
        ...bus.map((e) => {...e, 'type': 'Bus'}),
        ...exam.map((e) => {...e, 'type': 'Exam'}),
        ...payment.map((e) => {...e, 'type': 'Payment'}),
      ];

    } catch (e) {
      print("LOAD ERROR: $e");
    }

    setState(() => loading = false);
  }

  /// 📥 DOWNLOAD (simple text file)
  Future<void> downloadApp(Map app) async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/${app['type']}_${app['id']}.txt');

      await file.writeAsString("""
Application Type: ${app['type']}
Name: ${app['name']}
Department: ${app['department']}

Department Status: ${app['dept_status']}
Final Status: ${app['super_admin_status']}
""");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Downloaded: ${file.path}")),
      );

    } catch (e) {
      print("DOWNLOAD ERROR: $e");
    }
  }

  /// 🎯 STATUS COLOR
  Color getStatusColor(Map app) {
    if (app['super_admin_status'] == 'approved') return Colors.green;
    if (app['super_admin_status'] == 'rejected') return Colors.red;
    if (app['dept_status'] == 'approved') return Colors.orange;
    return Colors.grey;
  }

  /// 🎯 STATUS TEXT
  String getStatusText(Map app) {
    if (app['super_admin_status'] == 'approved') {
      return "Approved (Final)";
    }
    if (app['super_admin_status'] == 'rejected') {
      return "Rejected";
    }
    if (app['dept_status'] == 'approved') {
      return "Waiting for Final Approval";
    }
    return "Pending (Department)";
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("My Applications")),

      body: applications.isEmpty
          ? const Center(child: Text("No applications found"))
          : ListView.builder(
              itemCount: applications.length,
              itemBuilder: (context, index) {

                final app = applications[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: Padding(
                    padding: const EdgeInsets.all(12),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        /// 📌 TITLE
                        Text(
                          "${app['type']} Application",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),

                        const SizedBox(height: 5),

                        Text("Name: ${app['name']}"),
                        Text("Department: ${app['department']}"),

                        const SizedBox(height: 5),

                        /// 🎯 STATUS
                        Text(
                          getStatusText(app),
                          style: TextStyle(
                            color: getStatusColor(app),
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 10),

                        /// 📥 DOWNLOAD BUTTON
                        if (app['super_admin_status'] == 'approved')
                          ElevatedButton.icon(
                            onPressed: () => downloadApp(app),
                            icon: const Icon(Icons.download),
                            label: const Text("Download"),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
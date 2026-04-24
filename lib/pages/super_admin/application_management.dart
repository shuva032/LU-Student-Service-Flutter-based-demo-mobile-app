import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';

class ApplicationManagementPage extends StatefulWidget {
  const ApplicationManagementPage({super.key});

  @override
  State<ApplicationManagementPage> createState() =>
      _ApplicationManagementPageState();
}

class _ApplicationManagementPageState
    extends State<ApplicationManagementPage> {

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

      /// 🔗 COMBINE
      final all = [
        ...gallery.map((e) => {...e, 'type': 'Gallery'}),
        ...bus.map((e) => {...e, 'type': 'Bus'}),
        ...exam.map((e) => {...e, 'type': 'Exam'}),
        ...payment.map((e) => {...e, 'type': 'Payment'}),
      ];

      /// 🎯 FILTER
      applications = all.where((e) =>
          e['dept_status'] == 'approved' &&
          e['super_admin_status'] == 'pending').toList();

    } catch (e) {
      print("APP LOAD ERROR: $e");
    }

    setState(() => loading = false);
  }

  /// 🔁 UPDATE STATUS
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
        .update({'super_admin_status': status})
        .eq('id', app['id']);

    loadApplications();
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Final Approval")),

      body: applications.isEmpty
          ? const Center(child: Text("No pending applications"))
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

                        Text(app['name'] ?? '',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold)),

                        Text("Type: ${app['type']}"),
                        Text("Department: ${app['department']}"),

                        const SizedBox(height: 10),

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
    );
  }
}
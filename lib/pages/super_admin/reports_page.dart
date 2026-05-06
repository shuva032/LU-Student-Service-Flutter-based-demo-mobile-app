import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {

  bool loading = true;
  String? errorMessage;

  String selectedFilter = "All Applications";

  final List<String> filters = [
    "All Applications",
    "Gallery Booking",
    "Makeup Exam",
    "Partial Payment",
    "Bus Booking",
  ];

  int totalApplications = 0;
  int approved = 0;
  int pending = 0;
  int rejected = 0;

  int totalUsers = 0;
  int totalStudents = 0;
  int totalAdmins = 0;

  List<Map<String, dynamic>> allApplications = [];

  @override
  void initState() {
    super.initState();
    loadReports();
  }

  String safeText(dynamic value) {

    if (value == null) {
      return '-';
    }

    return value.toString();
  }

  double get approvalRate {

    if (totalApplications == 0) {
      return 0;
    }

    return (approved / totalApplications) * 100;
  }

  /// 🔥 LOAD REPORT DATA
  Future<void> loadReports() async {

    setState(() {
      loading = true;
      errorMessage = null;
    });

    try {

      /// 🔥 FETCH USERS
      final users = await SupabaseConfig.client
          .from('profiles')
          .select();

      final userList =
      List<Map<String, dynamic>>.from(users);

      totalUsers = userList.length;

      totalStudents = userList
          .where((e) => safeText(e['role']) == 'student')
          .length;

      totalAdmins = userList
          .where((e) => safeText(e['role']) == 'admin')
          .length;

      /// 🔥 FETCH ALL TABLES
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

      /// 🔥 COMBINE APPLICATIONS
      allApplications = [

        ...List<Map<String, dynamic>>.from(gallery)
            .map((e) => {
          ...e,
          'type': 'Gallery Booking',
        }),

        ...List<Map<String, dynamic>>.from(bus)
            .map((e) => {
          ...e,
          'type': 'Bus Booking',
        }),

        ...List<Map<String, dynamic>>.from(exam)
            .map((e) => {
          ...e,
          'type': 'Makeup Exam',
        }),

        ...List<Map<String, dynamic>>.from(payment)
            .map((e) => {
          ...e,
          'type': 'Partial Payment',
        }),
      ];

      /// 🔥 FILTER
      List<Map<String, dynamic>> filtered =
      allApplications;

      if (selectedFilter != "All Applications") {

        filtered = allApplications.where((e) {

          return safeText(e['type']) ==
              selectedFilter;

        }).toList();
      }

      totalApplications = filtered.length;

      approved = filtered
          .where((e) =>
      safeText(e['super_admin_status']) ==
          'approved')
          .length;

      pending = filtered
          .where((e) =>
      safeText(e['super_admin_status']) ==
          'pending')
          .length;

      rejected = filtered
          .where((e) =>
      safeText(e['super_admin_status']) ==
          'rejected')
          .length;

    } catch (e) {

      debugPrint("REPORT ERROR: $e");

      errorMessage = e.toString();
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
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
                size: 30,
              ),

              const SizedBox(height: 10),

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

  @override
  Widget build(BuildContext context) {

    if (loading) {

      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(

      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(

        title: const Text("Reports & Analytics"),

        backgroundColor: Colors.teal,

        actions: [

          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadReports,
          ),
        ],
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

        onRefresh: loadReports,

        child: SingleChildScrollView(

          physics:
          const AlwaysScrollableScrollPhysics(),

          padding: const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              /// 🔥 FILTER
              DropdownButtonFormField<String>(

                value: selectedFilter,

                items: filters
                    .map(
                      (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e),
                  ),
                )
                    .toList(),

                onChanged: (value) {

                  if (value == null) return;

                  setState(() {
                    selectedFilter = value;
                  });

                  loadReports();
                },

                decoration: InputDecoration(

                  labelText:
                  "Filter by Application Type",

                  filled: true,

                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              /// 🔥 APPLICATION STATS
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
                    approved,
                    Colors.green,
                    Icons.check_circle,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [

                  _statCard(
                    "Pending",
                    pending,
                    Colors.orange,
                    Icons.pending,
                  ),

                  const SizedBox(width: 12),

                  _statCard(
                    "Rejected",
                    rejected,
                    Colors.red,
                    Icons.cancel,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              /// 🔥 APPROVAL RATE
              Card(

                elevation: 6,

                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(15),
                ),

                child: Padding(

                  padding: const EdgeInsets.all(20),

                  child: Column(

                    children: [

                      const Text(

                        "Approval Rate",

                        style: TextStyle(
                          fontSize: 18,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      LinearProgressIndicator(

                        value: approvalRate / 100,

                        minHeight: 12,

                        backgroundColor:
                        Colors.grey.shade300,

                        color: Colors.green,
                      ),

                      const SizedBox(height: 12),

                      Text(

                        "${approvalRate.toStringAsFixed(2)} %",

                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),

              /// 🔥 USER REPORTS
              Row(
                children: [

                  _statCard(
                    "Total Users",
                    totalUsers,
                    Colors.blue,
                    Icons.people,
                  ),

                  const SizedBox(width: 12),

                  _statCard(
                    "Students",
                    totalStudents,
                    Colors.deepPurple,
                    Icons.school,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [

                  _statCard(
                    "Admins",
                    totalAdmins,
                    Colors.teal,
                    Icons.admin_panel_settings,
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Container(),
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

              if (allApplications.isEmpty)

                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      "No applications found",
                    ),
                  ),
                )

              else

                Column(

                  children: allApplications
                      .take(5)
                      .map(
                        (app) => Card(

                      child: ListTile(

                        leading: CircleAvatar(

                          backgroundColor:
                          Colors.teal,

                          child: Text(

                            safeText(app['type'])
                                .substring(0, 1),

                            style: const TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),

                        title: Text(
                          safeText(app['name']),
                        ),

                        subtitle: Text(
                          "${safeText(app['type'])} • ${safeText(app['department'])}",
                        ),

                        trailing: Chip(
                          label: Text(
                            safeText(
                              app['super_admin_status'],
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                      .toList(),
                ),

              const SizedBox(height: 30),

              /// 🔥 DOWNLOAD BUTTON
              SizedBox(

                width: double.infinity,
                height: 50,

                child: ElevatedButton.icon(

                  onPressed: () {

                    ScaffoldMessenger.of(context)
                        .showSnackBar(

                      const SnackBar(
                        content: Text(
                          "Report download feature coming soon",
                        ),
                      ),
                    );
                  },

                  icon: const Icon(Icons.download),

                  label: const Text(
                    "Download Report",
                  ),

                  style: ElevatedButton.styleFrom(

                    backgroundColor: Colors.teal,

                    shape: RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
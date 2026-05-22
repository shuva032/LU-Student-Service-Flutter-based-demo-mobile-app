import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';

class ApplicationManagementPage extends StatefulWidget {
  const ApplicationManagementPage({super.key});

  @override
  State<ApplicationManagementPage> createState() =>
      _ApplicationManagementPageState();
}

class _ApplicationManagementPageState extends State<ApplicationManagementPage> {
  bool loading = true;
  String? errorMessage;

  String selectedType = 'All';

  List<Map<String, dynamic>> applications = [];

  @override
  void initState() {
    super.initState();
    loadApplications();
  }

  String _text(dynamic value) {
    final v = value?.toString().trim();
    if (v == null || v.isEmpty) return '-';
    return v;
  }

  Future<List<Map<String, dynamic>>> fetchGalleryApplications() async {
    final response = await SupabaseConfig.client
        .from('gallery_bookings')
        .select()
        .order('created_at', ascending: false);

    final list = (response as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return list
        .map((row) => {
              ...row,
              'type': 'Gallery',
              'table': 'gallery_bookings',
            })
        .toList();
  }

  Future<List<Map<String, dynamic>>> fetchBusApplications() async {
    final response = await SupabaseConfig.client
        .from('bus_bookings')
        .select()
        .order('created_at', ascending: false);

    final list = (response as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return list
        .map((row) => {
              ...row,
              'type': 'Bus',
              'table': 'bus_bookings',
            })
        .toList();
  }

  Future<List<Map<String, dynamic>>> fetchExamApplications() async {
    final response = await SupabaseConfig.client
        .from('makeup_exams')
        .select()
        .order('created_at', ascending: false);

    final list = (response as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return list
        .map((row) => {
              ...row,
              'type': 'Exam',
              'table': 'makeup_exams',
            })
        .toList();
  }

  Future<List<Map<String, dynamic>>> fetchPaymentApplications() async {
    final response = await SupabaseConfig.client
        .from('partial_payments')
        .select()
        .order('created_at', ascending: false);

    final list = (response as List)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    return list
        .map((row) => {
              ...row,
              'type': 'Payment',
              'table': 'partial_payments',
            })
        .toList();
  }

  /// Fetch all tables, then show only:
  /// dept_status = approved
  /// super_admin_status = pending
  Future<void> loadApplications() async {
    if (mounted) {
      setState(() {
        loading = true;
        errorMessage = null;
      });
    }

    try {
      final results = await Future.wait([
        fetchGalleryApplications(),
        fetchBusApplications(),
        fetchExamApplications(),
        fetchPaymentApplications(),
      ]);

      final allApps = results.expand((e) => e).toList();

      applications = allApps.where((app) {
        final deptStatus =
            _text(app['dept_status']).toLowerCase();
        final superAdminStatus =
            _text(app['super_admin_status']).toLowerCase();
        final type = _text(app['type']);

        final typeMatch =
            selectedType == 'All' || selectedType == type;

        return deptStatus == 'approved' &&
            superAdminStatus == 'pending' &&
            typeMatch;
      }).toList();
    } catch (e) {
      debugPrint("APP LOAD ERROR: $e");
      errorMessage = e.toString();
      applications = [];
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  Future<void> updateStatus(
    Map<String, dynamic> app,
    String status,
  ) async {
    final table = _text(app['table']);

    if (table.isEmpty || table == '-') return;

    try {
      await SupabaseConfig.client
          .from(table)
          .update({'super_admin_status': status})
          .eq('id', app['id']);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Application $status successfully"),
        ),
      );

      await loadApplications();
    } catch (e) {
      debugPrint("UPDATE STATUS ERROR: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to update status: $e"),
        ),
      );
    }
  }

  Widget _infoRow(
    IconData icon,
    String label,
    dynamic value,
  ) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "$label: ${_text(value)}",
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String label, String value, Color color) {
    return Chip(
      label: Text("$label: $value"),
      backgroundColor: color.withOpacity(0.12),
      labelStyle: TextStyle(
        color: color,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: color.withOpacity(0.25)),
    );
  }

  Widget _buildApplicationCard(Map<String, dynamic> app) {
    final type = _text(app['type']);
    final name = _text(app['name']);

    return Card(
      elevation: 5,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Chip(
                  label: Text(type),
                  backgroundColor: Colors.blueGrey.shade100,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _statusChip(
                  "Dept",
                  _text(app['dept_status']),
                  Colors.orange,
                ),
                _statusChip(
                  "Super Admin",
                  _text(app['super_admin_status']),
                  Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _infoRow(Icons.badge, "Student ID", app['student_id']),
            _infoRow(Icons.school, "Department", app['department']),
            _infoRow(Icons.access_time, "Created", app['created_at']),

            if (type == 'Gallery') ...[
              _infoRow(Icons.email, "Email", app['email']),
              _infoRow(Icons.phone, "Phone", app['phone']),
              _infoRow(Icons.event, "Event Title", app['event_title']),
              _infoRow(Icons.description, "Description", app['description']),
              _infoRow(Icons.calendar_today, "Event Date", app['event_date']),
            ] else if (type == 'Bus') ...[
              _infoRow(Icons.phone, "Phone", app['phone']),
              _infoRow(Icons.event, "Event", app['event']),
              _infoRow(Icons.alt_route, "Route", app['route']),
              _infoRow(Icons.location_on, "Pickup Point", app['pickup_point']),
              _infoRow(Icons.calendar_today, "Travel Date", app['travel_date']),
              _infoRow(Icons.confirmation_number, "Seat Count", app['seat_count']),
              _infoRow(Icons.notes, "Purpose", app['purpose']),
            ] else if (type == 'Exam') ...[
              _infoRow(Icons.class_, "Semester", app['semester']),
              _infoRow(Icons.code, "Course Code", app['course_code']),
              _infoRow(Icons.menu_book, "Course Title", app['course_title']),
              _infoRow(Icons.calendar_today, "Missed Exam Date", app['missed_exam_date']),
              _infoRow(Icons.notes, "Reason", app['reason']),
            ] else if (type == 'Payment') ...[
              _infoRow(Icons.class_, "Semester", app['semester']),
              _infoRow(Icons.attach_money, "Total Fee", app['total_fee']),
              _infoRow(Icons.payments, "Paid Amount", app['paid_amount']),
              _infoRow(Icons.request_page, "Requested Amount", app['requested_amount']),
              _infoRow(Icons.notes, "Reason", app['reason']),
            ],

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 8),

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
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Final Approval"),
        backgroundColor: const Color.fromARGB(223, 5, 119, 107),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: loadApplications,
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      "Error loading applications:\n$errorMessage",
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: DropdownButtonFormField<String>(
                        value: selectedType,
                        items: const [
                          DropdownMenuItem(
                            value: 'All',
                            child: Text('All Applications'),
                          ),
                          DropdownMenuItem(
                            value: 'Gallery',
                            child: Text('Gallery Booking'),
                          ),
                          DropdownMenuItem(
                            value: 'Bus',
                            child: Text('Bus Booking'),
                          ),
                          DropdownMenuItem(
                            value: 'Exam',
                            child: Text('Makeup Exam'),
                          ),
                          DropdownMenuItem(
                            value: 'Payment',
                            child: Text('Partial Payment'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value == null) return;
                          setState(() {
                            selectedType = value;
                          });
                          loadApplications();
                        },
                        decoration: InputDecoration(
                          labelText: "Filter by Application Type",
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: applications.isEmpty
                          ? const Center(
                              child: Text("No pending applications"),
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(12),
                              itemCount: applications.length,
                              itemBuilder: (context, index) {
                                final app = applications[index];
                                return _buildApplicationCard(app);
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
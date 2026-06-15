import 'package:flutter/material.dart';
import 'package:luss/services/supabase_client.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  bool loading = true;

  List<Map<String, dynamic>> users = [];

  @override
  void initState() {
    //widget crete howar sathe call hoy
    super.initState(); //parent class initialization complete korrayday
    loadUsers();
  }

  ///  FETCH USERS
  Future<void> loadUsers() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await SupabaseConfig.client
          .from('profiles')
          .select()
          .neq('role', 'super_admin')
          .order('created_at', ascending: false);

      users = List<Map<String, dynamic>>.from(
        response,
      ); //type casting or type conversion avoid runtime error
    } catch (e) {
      debugPrint("LOAD USERS ERROR: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error loading users: $e")));
    }

    if (mounted) {
      setState(() {
        loading = false;
      });
    }
  }

  ///  UPDATE ROLE
  Future<void> updateRole(String userId, String newRole) async {
    try {
      await SupabaseConfig.client
          .from('profiles')
          .update({'role': newRole}) //database record modify
          .eq('id', userId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Role updated successfully")),
      );

      loadUsers();
    } catch (e) {
      debugPrint("UPDATE ROLE ERROR: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Role update failed: $e")));
    }
  }

  ///  DELETE USER
  Future<void> deleteUser(String userId) async {
    try {
      await SupabaseConfig.client.from('profiles').delete().eq('id', userId);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("User deleted successfully")),
      );

      loadUsers();
    } catch (e) {
      debugPrint("DELETE USER ERROR: $e");

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Delete failed: $e")));
    }
  }

  ///  DELETE CONFIRM
  void showDeleteDialog(String userId, String name) {
    showDialog(
      context: context,

      builder: (_) => AlertDialog(
        title: const Text("Delete User"),

        content: Text("Are you sure you want to delete $name ?"),

        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),

            onPressed: () async { // anonymous fuction
              Navigator.pop(context);

              await deleteUser(userId);
            },

            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  String safeText(dynamic value) {
    if (value == null) {
      return '-';
    }

    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),

      appBar: AppBar(
        //         title: const Align(
        //   alignment: Alignment.centerRight,
        //   child: Text("User Management"),
        // ),
        automaticallyImplyLeading: true,
        title: Text("User Management"),

        //centerTitle: false,
        backgroundColor: const Color.fromARGB(229, 15, 117, 107),

        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: loadUsers),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())
          : users.isEmpty
          ? const Center(
              child: Text("No users found", style: TextStyle(fontSize: 16)),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),

              itemCount: users.length,

              itemBuilder: (context, index) {
                final user = users[index];

                final String role = safeText(user['role']);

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
                        /// 👤 NAME
                        Row(
                          children: [
                            //const Spacer(),
                            CircleAvatar(
                              radius: 24,
                              backgroundColor: Colors.black87,

                              child: Text(
                                safeText(
                                  user['name'],
                                ).substring(0, 1).toUpperCase(),

                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,

                                children: [
                                  Text(
                                    safeText(user['name']),

                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(safeText(user['email'])),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        ///  DEPARTMENT
                        Row(
                          children: [
                            // Spacer(),
                            const Icon(
                              Icons.school,
                              size: 18,
                              color: Colors.grey,
                            ),

                            const SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                "Department: ${safeText(user['department'])}",
                                textAlign: TextAlign.left,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        /// CREATED
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time,
                              size: 18,
                              color: Colors.grey,
                            ),

                            const SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                "Created: ${safeText(user['created_at'])}",
                                //textAlign:TextAlign.left ,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        ///  ROLE
                        Row(
                          children: [
                            const Icon(
                              Icons.admin_panel_settings,
                              size: 18,
                              color: Colors.grey,
                            ),

                            const SizedBox(width: 8),

                            const Text(
                              "Role:",
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: role,

                                decoration: InputDecoration(
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),

                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 8,
                                  ),
                                ),

                                items: const [
                                  DropdownMenuItem(
                                    value: 'student',
                                    child: Text("Student"),
                                  ),

                                  DropdownMenuItem(
                                    value: 'admin',
                                    child: Text("Admin"),
                                  ),
                                ],

                                onChanged: (value) {
                                  if (value == null) return;

                                  updateRole(safeText(user['id']), value);
                                },
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 30),

                        /// DELETE
                        Align(
                          alignment: Alignment.centerRight,

                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),

                            onPressed: () {
                              showDeleteDialog(
                                safeText(user['id']),
                                safeText(user['name']),
                              );
                            },

                            icon: const Icon(Icons.delete),

                            label: const Text("Delete User"),
                          ),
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

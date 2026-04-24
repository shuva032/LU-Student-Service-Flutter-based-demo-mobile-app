import 'package:flutter/material.dart';
import 'package:lums/services/supabase_client.dart';

class UserManagementPage extends StatefulWidget {
  const UserManagementPage({super.key});

  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {

  List<dynamic> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  /// 🔥 FETCH STUDENTS
  Future<void> loadUsers() async {
    try {
      final res = await SupabaseConfig.client
          .from('profiles')
          .select()
          .eq('role', 'student');

      users = res;
    } catch (e) {
      print("USER LOAD ERROR: $e");
    }

    setState(() => loading = false);
  }

  /// ❌ DELETE USER (optional)
  Future<void> deleteUser(String id) async {
    await SupabaseConfig.client
        .from('profiles')
        .delete()
        .eq('id', id);

    loadUsers();
  }

  @override
  Widget build(BuildContext context) {

    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text("User Management")),

      body: ListView.builder(
        itemCount: users.length,
        itemBuilder: (context, index) {

          final user = users[index];

          return ListTile(
            title: Text(user['name'] ?? ''),
            subtitle: Text(
                "${user['email']} • ${user['department'] ?? ''}"),

            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => deleteUser(user['id']),
            ),
          );
        },
      ),
    );
  }
}
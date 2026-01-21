import 'package:flutter/material.dart';
import '../services/api_service.dart';

class UserManagementPage extends StatefulWidget {
  @override
  State<UserManagementPage> createState() => _UserManagementPageState();
}

class _UserManagementPageState extends State<UserManagementPage> {
  final TextEditingController usernameCtrl = TextEditingController();
  final TextEditingController passwordCtrl = TextEditingController();

  List users = [];
  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  // ================= LOAD USERS =================
  Future<void> loadUsers() async {
    loading = true;
    setState(() {});
    users = await ApiService.getUsers();
    loading = false;
    setState(() {});
  }

  // ================= ADD EMPLOYEE =================
  Future<void> addEmployee() async {
    if (usernameCtrl.text.isEmpty || passwordCtrl.text.isEmpty) {
      _toast('Enter username and password');
      return;
    }

    final success = await ApiService.addEmployee({
      'username': usernameCtrl.text,
      'password': passwordCtrl.text,
    });

    if (success) {
      usernameCtrl.clear();
      passwordCtrl.clear();
      _toast('Employee added');
      loadUsers();
    } else {
      _toast('Failed to add employee');
    }
  }

  // ================= UPDATE STATUS =================
  Future<void> updateStatus(int userId, String status) async {
    await ApiService.updateUserStatus(userId, status);
    loadUsers();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('User Management')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            // -------- ADD EMPLOYEE --------
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Add Employee',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 10),

                    TextField(
                      controller: usernameCtrl,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),

                    TextField(
                      controller: passwordCtrl,
                      obscureText: true,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),

                    Text('Role: Employee',
                        style: TextStyle(color: Colors.grey)),

                    SizedBox(height: 10),

                    ElevatedButton(
                      onPressed: addEmployee,
                      child: Text('Save Employee'),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // -------- USER LIST --------
            Expanded(
              child: loading
                  ? Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, i) {
                        final u = users[i];

                        return Card(
                          child: ListTile(
                            title: Text(u['username']),
                            subtitle: Text(
                                'Role: ${u['role']} | Status: ${u['status']}'),
                            trailing: Switch(
                              value: u['status'] == 'Active',
                              onChanged: (v) {
                                updateStatus(
                                  u['user_id'],
                                  v ? 'Active' : 'Inactive',
                                );
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }
}

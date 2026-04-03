import 'package:flutter/material.dart';
import 'package:project2/pages/admin/admin_login_page.dart';
void main() {
  runApp(AdminApp());
}

class AdminApp extends StatelessWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Admin App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.red),
      home: AdminLoginPage(),
    );
  }
}
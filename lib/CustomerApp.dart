import 'package:flutter/material.dart';
import 'package:project2/pages/customer/customer_login_page.dart';
void main() {
  runApp(CustomerApp());
}

class CustomerApp extends StatelessWidget {
  const CustomerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Customer App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: CustomerLoginPage(),
    );
  }
}
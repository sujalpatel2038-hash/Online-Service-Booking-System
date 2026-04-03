import 'package:flutter/material.dart';
import '../../services/admin_api.dart';
import '../../utils_helper/toast_helper.dart';
import 'admin_reset_password_page.dart';

class AdminForgotPasswordPage extends StatefulWidget {
  const AdminForgotPasswordPage({super.key});

  @override
  State<AdminForgotPasswordPage> createState() =>
      _AdminForgotPasswordPageState();
}

class _AdminForgotPasswordPageState extends State<AdminForgotPasswordPage> {
  final emailController = TextEditingController();
  final AdminApi api = AdminApi();
  bool isLoading = false;

  void sendOtp() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      ToastHelper.showWarning("Enter email");
      return;
    }

    setState(() => isLoading = true);

    try {
      final result = await api.sendForgotPasswordOtp(email);

      if (result['success'] == true) {
        ToastHelper.showSuccess("Reset OTP sent");

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdminResetPasswordPage(email: email),
          ),
        );
      } else {
        ToastHelper.showError(result['message'] ?? "Failed to send OTP");
      }
    } catch (e) {
      ToastHelper.showError("Server error: $e");
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Forgot Password")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Enter Email"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isLoading ? null : sendOtp,
              child: isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Send Reset OTP"),
            ),
          ],
        ),
      ),
    );
  }
}
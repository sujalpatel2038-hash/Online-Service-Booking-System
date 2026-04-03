import 'package:flutter/material.dart';
import '../../services/admin_api.dart';
import '../../utils_helper/toast_helper.dart';

class AdminResetPasswordPage extends StatefulWidget {
  final String email;
  const AdminResetPasswordPage({super.key, required this.email});

  @override
  State<AdminResetPasswordPage> createState() => _AdminResetPasswordPageState();
}

class _AdminResetPasswordPageState extends State<AdminResetPasswordPage> {
  final otpController = TextEditingController();
  final passwordController = TextEditingController();
  final AdminApi api = AdminApi();

  void resetPassword() async {
    final otp = otpController.text.trim();
    final password = passwordController.text.trim();

    if (otp.isEmpty || password.isEmpty) {
      ToastHelper.showWarning("Enter OTP and password");
      return;
    }

    final result = await api.resetPassword(email: widget.email, newPassword: password);

    if (result['success']) {
      ToastHelper.showSuccess("Password reset successful");
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      ToastHelper.showError(result['message']);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Reset Password")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: otpController,
              decoration: InputDecoration(
                labelText: "OTP Code",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.security),
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "New Password",
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                prefixIcon: const Icon(Icons.lock_reset),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1A237E)),
                onPressed: resetPassword,
                child: const Text("RESET PASSWORD", style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
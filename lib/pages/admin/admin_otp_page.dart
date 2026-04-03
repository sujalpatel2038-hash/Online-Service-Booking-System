import 'package:flutter/material.dart';
import '../../services/admin_api.dart';
import '../../utils_helper/toast_helper.dart';
import 'admin_dashboard.dart';

class AdminOtpPage extends StatefulWidget {
  final String email;
  const AdminOtpPage({super.key, required this.email});

  @override
  State<AdminOtpPage> createState() => _AdminOtpPageState();
}

class _AdminOtpPageState extends State<AdminOtpPage> {
  // Use a single controller for all 6 digits
  final TextEditingController _otpController = TextEditingController();
  final AdminApi api = AdminApi();
  bool loading = false;

  // Theme Color (Matching your Admin Portal style)
  final Color primaryColor = const Color(0xFF1A237E);

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> verifyOtp() async {
    String otp = _otpController.text.trim();

    if (otp.length != 6) {
      ToastHelper.showWarning("Please enter the full 6-digit code");
      return;
    }

    setState(() => loading = true);

    try {
      final result = await api.verifyOtp(email: widget.email, otp: otp);

      if (!mounted) return;

      if (result['success'] == true) {
        final user = result['user'];

        ToastHelper.showSuccess("Verification Successful!");

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => AdminDashboard(
              userId: user['userId'] ?? 0,
              email: user['email'] ?? widget.email,
              name: user['userName'] ?? "Admin",
              profile: user['userProfile'] ?? "",
            ),
          ),
              (route) => false,
        );
      } else {
        ToastHelper.showError(result['message'] ?? "Invalid OTP code");
      }
    } catch (e) {
      ToastHelper.showError("Server error: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Logic for the custom visual boxes
  Widget _buildOtpBox(int index) {
    String char = "";
    if (_otpController.text.length > index) {
      char = _otpController.text[index];
    }

    bool isFocused = _otpController.text.length == index;

    return Container(
      width: 45,
      height: 55,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          // Change border color if digit is entered or box is "focused"
          color: char.isNotEmpty || isFocused ? primaryColor : Colors.grey.shade300,
          width: 2,
        ),
        boxShadow: [
          if (char.isNotEmpty || isFocused)
            BoxShadow(
              color: primaryColor.withOpacity(0.1),
              blurRadius: 4,
              spreadRadius: 1,
            )
        ],
      ),
      child: Text(
        char,
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // Icon Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.05),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.security_rounded, size: 70, color: primaryColor),
              ),
              const SizedBox(height: 32),

              const Text(
                "Security Verification",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
              const SizedBox(height: 12),

              Text(
                "We've sent a 6-digit verification code to\n${widget.email}",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 40),

              // The Hidden Input + Visual Boxes
              Stack(
                alignment: Alignment.center,
                children: [
                  Opacity(
                    opacity: 0,
                    child: TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      autofocus: true,
                      onChanged: (value) => setState(() {}),
                      decoration: const InputDecoration(counterText: ""),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(6, (index) => _buildOtpBox(index)),
                  ),
                ],
              ),

              const SizedBox(height: 50),

              // Action Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: loading
                    ? Center(child: CircularProgressIndicator(color: primaryColor))
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  onPressed: verifyOtp,
                  child: const Text(
                    'VERIFY & ACCESS',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Resend Option
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Didn't receive the code? "),
                  GestureDetector(
                    onTap: () {
                      // Add resend logic here
                      ToastHelper.showSuccess("New code sent to email");
                    },
                    child: Text(
                      "Resend",
                      style: TextStyle(
                          color: primaryColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../services/customer_api.dart';
import 'customer_dashboard.dart';

class CustomerOtpPage extends StatefulWidget {
  final String email;
  const CustomerOtpPage({super.key, required this.email});

  @override
  State<CustomerOtpPage> createState() => _CustomerOtpPageState();
}

class _CustomerOtpPageState extends State<CustomerOtpPage> {
  final _otpController = TextEditingController();
  final CustomerApi _api = CustomerApi();
  bool loading = false;

  /// Updated Helper: Professional Dark Blue/Indigo Top Toast
  void _showTopToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).clearSnackBars(); // Clears existing toasts
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        // Using a deep Indigo-Grey for a professional look
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF2C3E50),
        behavior: SnackBarBehavior.floating,
        elevation: 4,
        margin: EdgeInsets.only(
          // Adjusts position to the top of the screen
          bottom: MediaQuery.of(context).size.height - 140,
          left: 25,
          right: 25,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void verifyOtp() async {
    final otp = _otpController.text.trim();

    if (otp.length < 6) {
      _showTopToast('Please enter 6-digit code', isError: true);
      return;
    }

    setState(() => loading = true);

    try {
      final result = await _api.verifyOtp(
        email: widget.email,
        otp: otp,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final userData = result['user'];
        int customerId = userData['userId'];
        String name = userData['userName'] ?? "Customer";
        String email = userData['email'] ?? widget.email;
        String profile = userData['userProfile'] ?? "";

        _showTopToast('Verification Successful!');

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => CustomerDashboard(
              customerId: customerId,
              name: name,
              email: email,
              profile: profile,
            ),
          ),
              (route) => false,
        );
      } else {
        _showTopToast(result['message'] ?? 'Invalid OTP code', isError: true);
      }
    } catch (e) {
      if (!mounted) return;
      _showTopToast('Error: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Widget _buildOtpBox(int index) {
    String char = "";
    if (_otpController.text.length > index) {
      char = _otpController.text[index];
    }

    return Container(
      width: 45,
      height: 55,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: char.isNotEmpty ? Colors.blueAccent : Colors.grey.shade300,
          width: 2,
        ),
        boxShadow: [
          if (char.isNotEmpty)
            BoxShadow(
              color: Colors.blueAccent.withValues(alpha: 0.1),
              blurRadius: 4,
              spreadRadius: 1,
            )
        ],
      ),
      child: Text(
        char,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.blueAccent,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Security Verification'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.mark_email_read_outlined,
                  size: 80, color: Colors.blueAccent),
              const SizedBox(height: 24),
              const Text(
                "Verify your Account",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "We've sent a 6-digit verification code to\n${widget.email}",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 15, height: 1.5),
              ),
              const SizedBox(height: 40),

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

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: loading
                    ? const Center(child: CircularProgressIndicator())
                    : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 2,
                  ),
                  onPressed: verifyOtp,
                  child: const Text(
                    'CONFIRM & LOG IN',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Didn't receive the code? "),
                  GestureDetector(
                    onTap: () {
                      _showTopToast('Code resent to email');
                    },
                    child: const Text(
                      "Resend",
                      style: TextStyle(
                          color: Colors.blueAccent,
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
import 'package:flutter/material.dart';
import '../../services/admin_api.dart';
import '../../model/user/user_login_model.dart';
import '../../utils_helper/toast_helper.dart';
import 'admin_otp_page.dart';
import 'admin_forgot_password_page.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final AdminApi api = AdminApi();

  bool loading = false;
  bool _isPasswordVisible = false; // Added for professional UX

  // Define theme colors
  final Color primaryColor = const Color(0xFF1A237E);
  final Color scaffoldBg = const Color(0xFFF8F9FD);

  Future<void> login() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      ToastHelper.showWarning("Enter email and password");
      return;
    }

    setState(() => loading = true);

    try {
      final result = await api.login(
        UserLoginDto(
          email: email,
          password: password,
          role: "Admin",
        ),
      );

      if (!mounted) return;

      if (result['success'] == true) {
        ToastHelper.showSuccess("OTP sent to email");
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AdminOtpPage(email: email),
          ),
        );
      } else {
        ToastHelper.showError(result['message'] ?? "Login failed");
      }
    } catch (e) {
      ToastHelper.showError("Email And Password Wrong");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  // Custom Input Decoration helper for consistency
  InputDecoration _inputStyle(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.black54, fontSize: 14),
      prefixIcon: Icon(icon, color: primaryColor, size: 22),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.transparent),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Section
                Container(
                  height: 100,
                  width: 100,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      )
                    ],
                  ),
                  child: Icon(Icons.admin_panel_settings_rounded, size: 60, color: primaryColor),
                ),
                const SizedBox(height: 24),

                // Text Section
                Text(
                  "Admin Portal",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: primaryColor, letterSpacing: 0.5),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Enter your credentials to manage the system",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black45, fontSize: 15),
                ),
                const SizedBox(height: 40),

                // Form Section
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      )
                    ],
                  ),
                  child: Column(
                    children: [
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: _inputStyle("Email Address", Icons.alternate_email_rounded),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: passwordController,
                        obscureText: !_isPasswordVisible,
                        decoration: _inputStyle(
                          "Password",
                          Icons.lock_outline_rounded,
                          suffix: IconButton(
                            icon: Icon(
                              _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                              color: Colors.black38,
                            ),
                            onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AdminForgotPasswordPage()),
                      );
                    },
                    child: Text(
                      "Forgot Password?",
                      style: TextStyle(color: primaryColor, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 32),

                // Button Section
                loading
                    ? CircularProgressIndicator(color: primaryColor)
                    : SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: primaryColor.withOpacity(0.4),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    onPressed: login,
                    child: const Text(
                      "Login",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 40),

                // Footer (Optional)
                const Text(
                  "Secured by AES-256 Encryption",
                  style: TextStyle(color: Colors.black26, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
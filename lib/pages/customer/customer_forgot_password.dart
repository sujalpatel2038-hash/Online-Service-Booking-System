import 'package:flutter/material.dart';
import '../customer/ResetPasswordPage.dart';
import '../../services/customer_api.dart'; // ✅ ADD THIS

class CustomerForgotPasswordPage extends StatefulWidget {
  const CustomerForgotPasswordPage({super.key});

  @override
  State<CustomerForgotPasswordPage> createState() =>
      _CustomerForgotPasswordPageState();
}

class _CustomerForgotPasswordPageState
    extends State<CustomerForgotPasswordPage> {
  final TextEditingController emailController = TextEditingController();

  void sendResetLink() async {
    if (emailController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter your email")),
      );
      return;
    }

    try {
      final response =
      await CustomerApi().sendForgotPasswordOtp(emailController.text);

      if (response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP sent to your email")),
        );

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ResetPasswordPage(email: emailController.text),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? "Error")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Forgot Password"),
        backgroundColor: Colors.blueAccent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 30),

            const Text(
              "Enter your email to receive OTP",
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 30),

            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: "Email",
                prefixIcon: const Icon(Icons.email),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: sendResetLink,
                child: const Text("Send OTP"), // ✅ FIXED
              ),
            )
          ],
        ),
      ),
    );
  }
}
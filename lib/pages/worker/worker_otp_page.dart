import 'package:flutter/material.dart';
import '../../services/worker_api.dart';
import 'worker_dashboard.dart';

class WorkerOtpPage extends StatefulWidget {
  final String email;

  const WorkerOtpPage({super.key, required this.email});

  @override
  State<WorkerOtpPage> createState() => _WorkerOtpPageState();
}

class _WorkerOtpPageState extends State<WorkerOtpPage> {

  final TextEditingController _otpController = TextEditingController();
  final WorkerApi _api = WorkerApi();

  bool loading = false;

  void verifyOtp() async {

    if (_otpController.text.length < 6) return;

    setState(() {
      loading = true;
    });

    try {

      final result = await _api.verifyOtp(
        email: widget.email,
        otp: _otpController.text.trim(),
      );

      if (!mounted) return;

      if (result['success'] == true) {

        final user = result["user"];

        final workerId = user["workerId"];
        final name = user["userName"] ?? "";
        final email = user["email"] ?? "";
        final profile = user["userProfile"] ?? "";

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("OTP verified successfully")),
        );

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => WorkerDashboard(
              workerId: workerId,
              name: name,
              email: email,
              profile: profile,
            ),
          ),
              (route) => false,
        );

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? "Invalid OTP"),
          ),
        );

      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("OTP verification failed")),
      );

    } finally {

      if (mounted) {
        setState(() {
          loading = false;
        });
      }

    }
  }

  Widget _buildOtpBox(int index) {

    String char =
    _otpController.text.length > index ? _otpController.text[index] : "";

    return Container(
      width: 45,
      height: 55,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: char.isNotEmpty
              ? Colors.orangeAccent
              : Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: Text(
        char,
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.orangeAccent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Worker Verification'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),

      body: Padding(
        padding: const EdgeInsets.all(24.0),

        child: Column(
          children: [

            const Icon(
              Icons.engineering_outlined,
              size: 80,
              color: Colors.orangeAccent,
            ),

            const SizedBox(height: 24),

            const Text(
              "Worker Authentication",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              "Enter the 6-digit code sent to\n${widget.email}",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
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
                    onChanged: (v) {
                      setState(() {});
                    },
                  ),
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: List.generate(
                    6,
                        (index) => _buildOtpBox(index),
                  ),
                ),

              ],
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: loading
                  ? const Center(
                child: CircularProgressIndicator(
                  color: Colors.orangeAccent,
                ),
              )
                  : ElevatedButton(

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orangeAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                onPressed: verifyOtp,

                child: const Text(
                  'VERIFY & OPEN DASHBOARD',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

              ),
            ),

          ],
        ),
      ),
    );
  }
}
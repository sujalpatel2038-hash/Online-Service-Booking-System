import 'package:flutter/material.dart';
import '../../services/booking_api.dart';

class WorkerVerifyOtpPage extends StatefulWidget {

  final int bookingId;

  const WorkerVerifyOtpPage({super.key, required this.bookingId});

  @override
  State<WorkerVerifyOtpPage> createState() => _WorkerVerifyOtpPageState();
}

class _WorkerVerifyOtpPageState extends State<WorkerVerifyOtpPage> {

  TextEditingController otpController = TextEditingController();

  bool loading = false;

  Future<void> verifyOtp() async {

    setState(() {
      loading = true;
    });

    bool success = await BookingApi.verifyOtp(
      widget.bookingId,
      otpController.text,
    );

    setState(() {
      loading = false;
    });

    if (success) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Job Completed")),
      );

      Navigator.pop(context, true);

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP")),
      );

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Verify OTP"),
      ),

      body: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            const SizedBox(height: 30),

            const Text(
              "Enter OTP received by customer",
              style: TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 20),

            TextField(
              controller: otpController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "OTP",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 30),

            loading
                ? const CircularProgressIndicator()
                : ElevatedButton(

              onPressed: verifyOtp,

              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),

              child: const Text("Verify OTP"),

            ),

          ],
        ),
      ),
    );
  }
}
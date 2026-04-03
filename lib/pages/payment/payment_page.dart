import 'package:flutter/material.dart';
import '../../model/booking_model.dart';
import '../../services/payment_api.dart';

class PaymentPage extends StatefulWidget {
  final Booking booking;

  const PaymentPage({super.key, required this.booking});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  String selectedMethod = "UPI";
  bool loading = false;

  Future<void> payNow() async {
    setState(() => loading = true);

    int? paymentId = await PaymentApi.createPayment(
      widget.booking.bookingId,
      selectedMethod,
      widget.booking.totalAmount,
    );

    if (paymentId != null) {
      bool success = await PaymentApi.completePayment(
        widget.booking.bookingId,
        "TXN${DateTime.now().millisecondsSinceEpoch}",
        "Manual",
      );

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment Successful")),
        );

        /// ✅ VERY IMPORTANT
        Navigator.pop(context, true);
        return;
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Payment Failed")),
    );

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Payment")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: ListTile(
                title: Text(widget.booking.serviceName ?? ""),
                subtitle: Text("Worker: ${widget.booking.workerName}"),
                trailing: Text(
                  "₹${widget.booking.totalAmount}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 20),

            RadioListTile(
              value: "UPI",
              groupValue: selectedMethod,
              onChanged: (v) => setState(() => selectedMethod = v!),
              title: const Text("UPI"),
            ),
            RadioListTile(
              value: "Card",
              groupValue: selectedMethod,
              onChanged: (v) => setState(() => selectedMethod = v!),
              title: const Text("Card"),
            ),
            RadioListTile(
              value: "Cash",
              groupValue: selectedMethod,
              onChanged: (v) => setState(() => selectedMethod = v!),
              title: const Text("Cash"),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: loading ? null : payNow,
                child: loading
                    ? const CircularProgressIndicator()
                    : Text("Pay ₹${widget.booking.totalAmount}"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
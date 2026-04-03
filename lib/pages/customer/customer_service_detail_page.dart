import 'package:flutter/material.dart';
import '../../model/service_model.dart';
import '../../model/booking_model.dart';
import '../../utils_helper/toast_helper.dart';
import '../booking/booking_page.dart'; // make sure this path is correct

class CustomerServiceDetailPage extends StatefulWidget {
  final Service service;
  final int customerId; // pass logged-in customer ID


  const CustomerServiceDetailPage({
    super.key,
    required this.service,
    required this.customerId,
  });

  @override
  State<CustomerServiceDetailPage> createState() =>
      _CustomerServiceDetailPageState();
}

class _CustomerServiceDetailPageState extends State<CustomerServiceDetailPage> {
  bool loading = false;
  final String baseUrl = "http://10.0.2.2:5240/services"; // your service image base url

  void _navigateToBooking() async {
    setState(() => loading = true);

    final booking = await Navigator.push<Booking>(
      context,
      MaterialPageRoute(
        builder: (context) => BookingPage(
          serviceId: widget.service.serviceId,
          categoryId: widget.service.categoryId,
          customerId: widget.customerId,
        ),
      ),
    );

    setState(() => loading = false);

    if (booking != null) {
      ToastHelper.showSuccess(
          "Booking confirmed! ID: ${booking.bookingId}");
    } else {
      // User canceled or booking failed
      ToastHelper.showSuccess("Booking was not completed."); // fixed
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.service;

    return Scaffold(
      appBar: AppBar(
        title: Text(s.serviceName),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service Image
            if (s.serviceImage.isNotEmpty)
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    "$baseUrl/${s.serviceImage}",
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                    const Icon(Icons.broken_image, size: 100),
                  ),
                ),
              ),
            const SizedBox(height: 16),

            // Service Name
            Text(
              s.serviceName,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Category
            Text(
              "Category: ${s.categoryName}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),

            // Status
            Text(
              "Status: ${s.status}",
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),

            // Price
            Text(
              "Price: ₹${s.price.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 4),

            // Duration
            Text(
              "Duration: ${s.durationMinutes} minutes",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 12),

            // Description
            Text(
              s.description.isNotEmpty
                  ? s.description
                  : "No description available",
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),

            // Book Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: loading ? null : _navigateToBooking,
                child: loading
                    ? const CircularProgressIndicator(
                  color: Colors.white,
                )
                    : const Text(
                  "Book Service",
                  style: TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
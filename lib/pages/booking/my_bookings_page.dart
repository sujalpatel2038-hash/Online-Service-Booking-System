import 'package:flutter/material.dart';
import '../../services/booking_api.dart';
import '../../services/payment_api.dart';
import '../../model/booking_model.dart';
import '../payment/payment_page.dart';

class MyBookingsPage extends StatefulWidget {
  final int customerId;
  const MyBookingsPage({super.key, required this.customerId});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  List<Booking> bookings = [];
  bool loading = true;
  final String baseUrl = "http://10.0.2.2:5240/services/";

  @override
  void initState() {
    super.initState();
    loadBookings();
  }

  /// Professional Top Toast
  void _showTopToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF1E293B),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 140,
          left: 20,
          right: 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> loadBookings() async {
    setState(() => loading = true);
    try {
      bookings = await BookingApi.getCustomerBookings(widget.customerId);
    } catch (e) {
      _showTopToast("Failed to load bookings", isError: true);
    }
    setState(() => loading = false);
  }

  Future<void> cancelBooking(int bookingId) async {
    bool success = await BookingApi.updateBookingStatus(
      bookingId: bookingId,
      status: "Cancelled",
      message: "Cancelled by customer",
    );
    if (success) {
      _showTopToast("Booking Cancelled Successfully");
      loadBookings();
    }
  }

  Color getStatusColor(String? status) {
    switch (status) {
      case "Pending": return Colors.orange;
      case "Approved": return Colors.blue;
      case "InProgress": return Colors.purple;
      case "Completed": return Colors.green;
      case "Cancelled": return Colors.red;
      default: return Colors.grey;
    }
  }

  void payNow(Booking booking) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => PaymentPage(booking: booking)),
    ).then((value) {
      if (value == true) loadBookings();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          title: const Text("My Bookings",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
          bottom: const TabBar(
            indicatorColor: Colors.blueAccent,
            labelColor: Colors.blueAccent,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: "Active"),
              Tab(text: "History"),
            ],
          ),
        ),
        body: loading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
          children: [
            _buildBookingList(true),  // Active (Pending, Approved, InProgress)
            _buildBookingList(false), // History (Completed, Cancelled)
          ],
        ),
      ),
    );
  }

  Widget _buildBookingList(bool isActive) {
    final filtered = bookings.where((b) {
      if (isActive) {
        return b.status == "Pending" || b.status == "Approved" || b.status == "InProgress";
      } else {
        return b.status == "Completed" || b.status == "Cancelled" || b.status == "Rejected";
      }
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text("No ${isActive ? 'active' : 'past'} bookings",
                style: TextStyle(color: Colors.grey[500], fontSize: 16)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 12),
        itemCount: filtered.length,
        itemBuilder: (context, index) => _bookingItem(filtered[index]),
      ),
    );
  }

  Widget _bookingItem(Booking b) {
    Color statusCol = getStatusColor(b.status);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image Section
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.grey[100],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: b.serviceImage != null
                        ? Image.network("$baseUrl${b.serviceImage}", fit: BoxFit.cover)
                        : const Icon(Icons.handyman_outlined, color: Colors.blueAccent),
                  ),
                ),
                const SizedBox(width: 16),
                // Text Section
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(b.serviceName ?? "Service",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                          Text("₹${b.totalAmount}",
                              style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 17)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.person_outline, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(b.workerName ?? "Not Assigned", style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.calendar_today_outlined, size: 14, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text("${b.bookingDate.toString().split(' ')[0]} • ${b.timeSlot}",
                              style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statusCol.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(radius: 4, backgroundColor: statusCol),
                      const SizedBox(width: 6),
                      Text(b.status ?? "",
                          style: TextStyle(color: statusCol, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                ),
                // Action Buttons
                Row(
                  children: [
                    if (b.status == "Pending")
                      TextButton(
                        onPressed: () => cancelBooking(b.bookingId),
                        child: const Text("Cancel", style: TextStyle(color: Colors.redAccent)),
                      ),
                    if (b.paymentStatus == "Paid")
                      _actionBtn("Receipt", Colors.blueAccent, () => PaymentApi.openReceipt(b.bookingId))
                    else if (b.status == "Completed")
                      _actionBtn("Pay Now", Colors.green, () => payNow(b)),
                  ],
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _actionBtn(String label, Color color, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
    );
  }
}
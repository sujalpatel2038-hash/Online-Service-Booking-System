import 'dart:async';
import 'package:flutter/material.dart';

import '../../services/booking_api.dart';
import '../../model/booking_model.dart';
import '../worker/worker_location_page.dart';
import '../worker/worker_verify_otp_page.dart';

class MyJobsPage extends StatefulWidget {

  final int workerId;

  const MyJobsPage({super.key, required this.workerId});

  @override
  State<MyJobsPage> createState() => _MyJobsPageState();
}

class _MyJobsPageState extends State<MyJobsPage> {

  List<Booking> jobs = [];
  bool loading = true;

  Timer? timer;
  int seconds = 0;

  int? activeBookingId;

  final String imageBaseUrl = "http://10.0.2.2:5240/services/";

  @override
  void initState() {
    super.initState();
    loadJobs();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  /// LOAD JOBS
  Future<void> loadJobs() async {

    setState(() {
      loading = true;
    });

    print("Loading jobs for WorkerId: ${widget.workerId}");

    jobs = await BookingApi.getWorkerBookings(widget.workerId);

    print("Jobs count: ${jobs.length}");

    setState(() {
      loading = false;
    });
  }

  /// UPDATE STATUS
  Future<void> updateStatus(
      int bookingId,
      String status,
      {String message = ""}) async {

    bool success = await BookingApi.updateBookingStatus(
      bookingId: bookingId,
      status: status,
      message: message,
      workerId: widget.workerId,
    );
    if (success) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Status Updated : $status")),
      );

      await loadJobs();

    } else {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Update failed")),
      );
    }
  }

  /// TIMER
  void startTimer(int bookingId) {

    seconds = 0;
    activeBookingId = bookingId;

    timer?.cancel();

    timer = Timer.periodic(const Duration(seconds: 1), (t) {

      setState(() {
        seconds++;
      });

    });
  }

  void stopTimer() {

    timer?.cancel();
    activeBookingId = null;

  }

  /// JOB CARD
  Widget jobCard(Booking job) {

    String status = job.status ?? "";

    return Card(

      margin: const EdgeInsets.all(12),

      elevation: 4,

      child: Padding(

        padding: const EdgeInsets.all(14),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            /// IMAGE
            if (job.serviceImage != null && job.serviceImage!.isNotEmpty)
              ClipRRect(

                borderRadius: BorderRadius.circular(10),

                child: Image.network(

                  imageBaseUrl + job.serviceImage!,

                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,

                  loadingBuilder: (context, child, progress) {

                    if (progress == null) return child;

                    return const SizedBox(
                      height: 160,
                      child: Center(
                        child: CircularProgressIndicator(),
                      ),
                    );

                  },

                  errorBuilder: (context, error, stackTrace) {

                    return const SizedBox(
                      height: 160,
                      child: Center(
                        child: Icon(Icons.broken_image),
                      ),
                    );

                  },

                ),
              ),

            const SizedBox(height: 10),

            Text(
              job.serviceName ?? "",
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 6),

            Text("Customer : ${job.customerName}"),

            Text(
                "Address : ${job.fullAddress}, ${job.area} - ${job.pincode}"
            ),

            const SizedBox(height: 10),

            /// LOCATION BUTTON
            ElevatedButton.icon(

              icon: const Icon(Icons.location_on),

              label: const Text("View Location"),

              onPressed: () {

                Navigator.push(

                  context,

                  MaterialPageRoute(

                    builder: (context) => WorkerLocationMap(

                      latitude: job.latitude,
                      longitude: job.longitude,

                    ),

                  ),

                );

              },

            ),

            const SizedBox(height: 10),

            Text(
              "Status : $status",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            /// PENDING
            if (status == "Pending")
              Row(
                children: [

                  ElevatedButton(
                    onPressed: () {
                      updateStatus(
                        job.bookingId,
                        "Approved",
                        message: "Worker Approved",
                      );
                    },
                    child: const Text("Approve"),
                  ),

                  const SizedBox(width: 10),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red),
                    onPressed: () {
                      updateStatus(
                        job.bookingId,
                        "Rejected",
                        message: "Worker rejected job",
                      );
                    },
                    child: const Text("Reject"),
                  )

                ],
              ),

            /// APPROVED
            if (status == "Approved")
              ElevatedButton(

                onPressed: () {

                  updateStatus(
                    job.bookingId,
                    "InProgress",
                    message: "Worker started work",
                  );

                  startTimer(job.bookingId);

                },

                child: const Text("Start Work"),

              ),

            /// IN PROGRESS
            if (status == "InProgress")
              Column(

                crossAxisAlignment: CrossAxisAlignment.start,

                children: [

                  Text(
                    "Timer : ${seconds ~/ 60}m ${seconds % 60}s",
                  ),

                  const SizedBox(height: 8),

                  ElevatedButton(

                    onPressed: () async {

                      stopTimer();

                      /// GENERATE OTP
                      await BookingApi.generateOtp(job.bookingId);

                      /// OPEN OTP PAGE
                      final result = await Navigator.push(

                        context,

                        MaterialPageRoute(

                          builder: (_) => WorkerVerifyOtpPage(
                            bookingId: job.bookingId,
                          ),

                        ),

                      );

                      /// AFTER VERIFY
                      if (result == true) {

                        await loadJobs();

                      }

                    },

                    child: const Text("End Work"),

                  )

                ],
              ),

            /// COMPLETED
            if (status == "Completed")
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const Text(
                    "Job Completed",
                    style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "Total Amount : ₹${job.totalAmount}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold),
                  ),

                  if (job.totalMinutes != null)
                    Text(
                      "Work Time : ${job.totalMinutes} minutes",
                    ),

                ],
              ),

            if (status == "Rejected")
              const Text(
                "Job Rejected",
                style: TextStyle(
                    color: Colors.red,
                    fontWeight: FontWeight.bold),
              ),

          ],
        ),
      ),
    );
  }

  /// UI
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("My Jobs"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())

          : jobs.isEmpty
          ? const Center(child: Text("No Jobs"))

          : RefreshIndicator(

        onRefresh: loadJobs,

        child: ListView.builder(

          itemCount: jobs.length,

          itemBuilder: (context, index) {

            return jobCard(jobs[index]);

          },

        ),

      ),
    );
  }
}
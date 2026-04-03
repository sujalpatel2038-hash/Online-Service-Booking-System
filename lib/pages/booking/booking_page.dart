import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../services/booking_api.dart';
import '../../services/worker_api.dart';
import '../../model/booking_model.dart';
import '../../model/worker_model.dart';
import '../booking/select_location_page.dart';
import '../booking/my_bookings_page.dart';

class BookingPage extends StatefulWidget {
  final int serviceId;
  final int categoryId;
  final int customerId;

  const BookingPage({
    super.key,
    required this.serviceId,
    required this.categoryId,
    required this.customerId,
  });

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  int currentStep = 0;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  LatLng? selectedLatLng;
  Worker? selectedWorker;

  final addressController = TextEditingController();
  final areaController = TextEditingController();
  final pincodeController = TextEditingController();

  List<Worker> workers = [];
  bool loadingWorkers = false;
  bool bookingLoading = false;

  @override
  void initState() {
    super.initState();
    fetchWorkers();
  }

  /// Professional Top Toast Helper
  void _showTopToast(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
        backgroundColor: isError ? Colors.redAccent : const Color(0xFF2C3E50),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 140,
          left: 20,
          right: 20,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> fetchWorkers() async {
    setState(() => loadingWorkers = true);
    try {
      List<Worker> data = await WorkerApi.getWorkersByCategory(widget.categoryId);
      setState(() => workers = data);
    } catch (e) {
      _showTopToast("Failed to load workers", isError: true);
    }
    setState(() => loadingWorkers = false);
  }

  /// ================= UI COMPONENTS =================

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blueAccent, size: 20),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget buildDateTimeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Schedule Appointment", Icons.calendar_month),
        const SizedBox(height: 20),
        _selectionTile(
          icon: Icons.calendar_today,
          title: selectedDate == null ? "Select Date" : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
          onTap: () async {
            DateTime? date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) setState(() => selectedDate = date);
          },
        ),
        const SizedBox(height: 15),
        _selectionTile(
          icon: Icons.access_time,
          title: selectedTime == null ? "Select Time" : selectedTime!.format(context),
          onTap: () async {
            TimeOfDay? time = await showTimePicker(context: context, initialTime: TimeOfDay.now());
            if (time != null) setState(() => selectedTime = time);
          },
        ),
      ],
    );
  }

  Widget buildLocationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Service Location", Icons.location_on),
        const SizedBox(height: 20),
        _customTextField(addressController, "Full Address", Icons.home_outlined),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _customTextField(areaController, "Area", Icons.map_outlined)),
            const SizedBox(width: 12),
            Expanded(child: _customTextField(pincodeController, "Pincode", Icons.pin_drop_outlined)),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
              side: const BorderSide(color: Colors.blueAccent),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            icon: const Icon(Icons.map_rounded),
            label: const Text("Select On Map"),
            onPressed: () async {
              final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const MapPickerScreen()));
              if (result != null) {
                setState(() {
                  addressController.text = result["address"] ?? "";
                  areaController.text = result["area"] ?? "";
                  pincodeController.text = result["pincode"] ?? "";
                  selectedLatLng = LatLng(result["lat"] ?? 0.0, result["lng"] ?? 0.0);
                });
              }
            },
          ),
        ),
      ],
    );
  }

  Widget buildWorkerStep() {
    if (loadingWorkers) {
      return const Center(child: CircularProgressIndicator());
    }

    if (workers.isEmpty) {
      return const Center(child: Text("No workers available in this category."));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle("Select Expert", Icons.engineering),
        const SizedBox(height: 15),

        ...workers.map((worker) {

          bool selected = selectedWorker?.workerId == worker.workerId;

          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: selected ? Colors.blueAccent : Colors.transparent,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),

            child: ListTile(
              contentPadding: const EdgeInsets.all(12),

              /// ✅ IMAGE FIX
              leading: CircleAvatar(
                radius: 30,
                backgroundColor: Colors.blue.shade50,

                backgroundImage: (worker.userProfile != null &&
                    worker.userProfile!.isNotEmpty)
                    ? NetworkImage("http://10.0.2.2:5240${worker.userProfile}")
                    : null,

                onBackgroundImageError: (_, __) {
                  debugPrint("Image failed: http://10.0.2.2:5240${worker.userProfile}");
                },

                child: (worker.userProfile == null ||
                    worker.userProfile!.isEmpty)
                    ? const Icon(Icons.person,
                    color: Colors.blueAccent, size: 30)
                    : null,
              ),

              title: Text(
                worker.userName ?? "Expert",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              subtitle: Text(
                // ignore: dead_null_aware_expression
                "${worker.experienceYears ?? 0} Years Experience",
              ),

              trailing: selected
                  ? const Icon(Icons.check_circle, color: Colors.blueAccent)
                  : const Icon(Icons.circle_outlined),

              onTap: () => setState(() => selectedWorker = worker),
            ),
          );
        }),
      ],
    );
  }
  /// ================= HELPERS =================

  Widget _selectionTile({required IconData icon, required String title, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.blueAccent),
            const SizedBox(width: 15),
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _customTextField(TextEditingController ctrl, String label, IconData icon) {
    return TextField(
      controller: ctrl,
      readOnly: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.blueAccent),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade300)),
      ),
    );
  }

  Future<void> confirmBooking() async {
    if (selectedDate == null || selectedTime == null ||
        selectedLatLng == null || selectedWorker == null) {
      _showTopToast("Please complete all steps", isError: true);
      return;
    }

    setState(() => bookingLoading = true);
    DateTime bookingDateTime = DateTime(
        selectedDate!.year, selectedDate!.month, selectedDate!.day,
        selectedTime!.hour, selectedTime!.minute);

    Booking booking = Booking(
      bookingId: 0,
      customerId: widget.customerId,
      serviceId: widget.serviceId,
      workerId: selectedWorker!.workerId,
      bookingDate: bookingDateTime,
      timeSlot: selectedTime!.format(context),
      fullAddress: addressController.text,
      area: areaController.text,
      pincode: pincodeController.text,
      latitude: selectedLatLng!.latitude,
      longitude: selectedLatLng!.longitude,
      totalAmount: 500,
      status: "Pending",
      createdAt: DateTime.now(),
    );

    String message = await BookingApi.createBooking(booking);
    setState(() => bookingLoading = false);
    _showTopToast(message);

    if (message == "success") {
      _showTopToast("Booking created successfully");

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => MyBookingsPage(customerId: widget.customerId),
        ),
      );
    } else {
      _showTopToast(message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: bookingLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.only(top: 60, bottom: 30, left: 20, right: 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xFF2193b0), Color(0xFF6dd5ed)]),
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
            ),
            child: Row(
              children: [
                IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back, color: Colors.white)),
                const Text("Book Your Service", style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          // Custom Step Indicator
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _stepDot(0), _line(), _stepDot(1), _line(), _stepDot(2),
              ],
            ),
          ),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: currentStep == 0 ? buildDateTimeStep() : currentStep == 1 ? buildLocationStep() : buildWorkerStep(),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _stepDot(int index) {
    bool active = currentStep >= index;
    return CircleAvatar(
      radius: 12,
      backgroundColor: active ? Colors.blueAccent : Colors.grey.shade300,
      child: Text("${index + 1}", style: const TextStyle(color: Colors.white, fontSize: 12)),
    );
  }

  Widget _line() => Container(width: 40, height: 2, color: Colors.grey.shade300);

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
      child: Row(
        children: [
          if (currentStep > 0)
            Expanded(
              child: TextButton(onPressed: () => setState(() => currentStep--), child: const Text("Back", style: TextStyle(color: Colors.grey))),
            ),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () {
                if (currentStep == 0 && (selectedDate == null || selectedTime == null)) {
                  _showTopToast("Select date & time", isError: true);
                } else if (currentStep == 1 && selectedLatLng == null) {
                  _showTopToast("Select location", isError: true);
                } else if (currentStep == 2) {
                  confirmBooking();
                } else {
                  setState(() => currentStep++);
                }
              },
              child: Text(currentStep == 2 ? "Confirm Booking" : "Continue", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
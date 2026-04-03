import 'package:flutter/material.dart';

import '../../model/worker_model.dart';
import '../../model/service_category/service_category_model.dart';
import '../../services/service_category_api.dart';
import '../../services/worker_api.dart';

class UpdateWorkerPage extends StatefulWidget {
  final Worker worker;

  const UpdateWorkerPage({super.key, required this.worker});

  @override
  State<UpdateWorkerPage> createState() => _UpdateWorkerPageState();
}

class _UpdateWorkerPageState extends State<UpdateWorkerPage> {
  // Controllers
  final cityController = TextEditingController();
  final areaController = TextEditingController();
  final addressController = TextEditingController();
  final pincodeController = TextEditingController();
  final expController = TextEditingController();
  final rateController = TextEditingController();

  List<ServiceCategory> categories = [];
  int? selectedCategoryId;
  String selectedAvailability = "Available";
  bool _isLoading = false;

  // Styling Constants
  final Color primarySlate = const Color(0xFF2D3436);
  final List<String> availabilityList = ["Available", "Busy", "Offline"];

  @override
  void initState() {
    super.initState();
    _initializeData();
    loadCategories();
  }

  void _initializeData() {
    cityController.text = widget.worker.city ?? "";
    areaController.text = widget.worker.area ?? "";
    addressController.text = widget.worker.address ?? "";
    pincodeController.text = widget.worker.pincode ?? "";
    expController.text = widget.worker.experienceYears.toString();
    rateController.text = widget.worker.hourlyRate.toString();
    selectedCategoryId = widget.worker.categoryId;
    selectedAvailability = widget.worker.availabilityStatus ?? "Available";
  }

  Future<void> loadCategories() async {
    final fetchedCategories = await ServiceCategoryApi.getAllCategories();
    setState(() {
      categories = fetchedCategories;
    });
  }

  Future<void> updateWorker() async {
    setState(() => _isLoading = true);

    bool success = await WorkerApi().updateWorker(
      workerId: widget.worker.workerId,
      categoryId: selectedCategoryId ?? 0,
      city: cityController.text,
      area: areaController.text,
      address: addressController.text,
      pincode: pincodeController.text,
      experienceYears: int.tryParse(expController.text) ?? 0,
      hourlyRate: double.tryParse(rateController.text) ?? 0,
      availabilityStatus: selectedAvailability,
    );

    setState(() => _isLoading = false);

    if (success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Professional profile updated"), behavior: SnackBarBehavior.floating),
        );
        Navigator.pop(context, true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: primarySlate,
        centerTitle: true,
        title: const Text(
          "Edit Professional Info",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: categories.isEmpty
          ? Center(child: CircularProgressIndicator(color: primarySlate, strokeWidth: 2))
          : SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle("SERVICE DETAILS"),
            const SizedBox(height: 12),
            _buildCategoryDropdown(),
            const SizedBox(height: 16),
            _buildAvailabilityDropdown(),

            const SizedBox(height: 30),
            _sectionTitle("LOCATION & ADDRESS"),
            const SizedBox(height: 12),
            _buildTextField(cityController, "City", Icons.location_city_outlined),
            const SizedBox(height: 16),
            _buildTextField(areaController, "Area", Icons.map_outlined),
            const SizedBox(height: 16),
            _buildTextField(addressController, "Full Address", Icons.home_outlined, maxLines: 2),
            const SizedBox(height: 16),
            _buildTextField(pincodeController, "Pincode", Icons.pin_drop_outlined, keyboardType: TextInputType.number),

            const SizedBox(height: 30),
            _sectionTitle("EXPERIENCE & PRICING"),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(expController, "Exp. (Years)", Icons.history_outlined, keyboardType: TextInputType.number),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(rateController, "Hourly Rate (₹)", Icons.payments_outlined, keyboardType: TextInputType.number),
                ),
              ],
            ),

            const SizedBox(height: 40),

            // --- Action Button ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : updateWorker,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primarySlate,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: _isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text(
                  "Update Professional Profile",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey.shade400, letterSpacing: 1.1),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
        prefixIcon: Icon(icon, color: Colors.grey[400], size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          // ignore: deprecated_member_use
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primarySlate, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<int>(
      initialValue: selectedCategoryId,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black),
      decoration: _dropdownDecoration("Service Category", Icons.category_outlined),
      items: categories.map((cat) {
        return DropdownMenuItem<int>(
          value: cat.categoryId,
          child: Text(cat.categoryName ?? ""),
        );
      }).toList(),
      onChanged: (value) => setState(() => selectedCategoryId = value),
    );
  }

  Widget _buildAvailabilityDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: selectedAvailability,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.black),
      decoration: _dropdownDecoration("Availability Status", Icons.bolt_outlined),
      items: availabilityList.map((status) {
        return DropdownMenuItem(value: status, child: Text(status));
      }).toList(),
      onChanged: (value) => setState(() => selectedAvailability = value!),
    );
  }

  InputDecoration _dropdownDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: Colors.grey.shade500, fontSize: 14),
      prefixIcon: Icon(icon, color: Colors.grey[400], size: 20),
      filled: true,
      fillColor: Colors.white,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        // ignore: deprecated_member_use
        borderSide: BorderSide(color: Colors.grey.withOpacity(0.1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: primarySlate, width: 1.5),
      ),
    );
  }
}
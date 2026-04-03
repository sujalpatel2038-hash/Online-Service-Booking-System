import 'package:flutter/material.dart';
import '../../services/worker_api.dart';
import '../../services/service_category_api.dart';
import '../../model/service_category/service_category_model.dart';

class InsertWorkerPage extends StatefulWidget {
  const InsertWorkerPage({super.key});

  @override
  State<InsertWorkerPage> createState() => _InsertWorkerPageState();
}

class _InsertWorkerPageState extends State<InsertWorkerPage> {

  final userIdController = TextEditingController();
  final cityController = TextEditingController();
  final areaController = TextEditingController();
  final addressController = TextEditingController();
  final pincodeController = TextEditingController();
  final expController = TextEditingController();
  final rateController = TextEditingController();

  List<ServiceCategory> categories = [];
  int? selectedCategoryId;

  String selectedAvailability = "Available";

  final List<String> availabilityList = [
    "Available",
    "Busy",
    "Offline"
  ];

  final WorkerApi workerApi = WorkerApi();

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  /// LOAD CATEGORY FROM API
  Future<void> loadCategories() async {

    try {

      categories = await ServiceCategoryApi.getAllCategories();

      if (categories.isNotEmpty) {
        selectedCategoryId = categories.first.categoryId;
      }

      setState(() {});

    } catch (e) {

      print("Category load error: $e");

    }

  }

  /// INSERT WORKER
  Future<void> insertWorker() async {

    try {

      bool success = await workerApi.insertWorker(

        userId: int.tryParse(userIdController.text) ?? 0,
        categoryId: selectedCategoryId ?? 0,
        city: cityController.text,
        area: areaController.text,
        address: addressController.text,
        pincode: pincodeController.text,
        experienceYears: int.tryParse(expController.text) ?? 0,
        hourlyRate: double.tryParse(rateController.text) ?? 0,
        availabilityStatus: selectedAvailability,

      );

      if (success) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Worker inserted successfully")),
        );

        Navigator.pop(context);

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Insert failed")),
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
        title: const Text("Insert Worker"),
      ),

      body: categories.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            /// USER ID
            TextField(
              controller: userIdController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "User Id",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height:15),

            /// CATEGORY DROPDOWN
            DropdownButtonFormField<int>(
              initialValue: selectedCategoryId,
              decoration: const InputDecoration(
                labelText: "Service Category",
                border: OutlineInputBorder(),
              ),
              items: categories.map((cat) {
                return DropdownMenuItem<int>(
                  value: cat.categoryId,
                  child: Text(cat.categoryName ?? ""),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedCategoryId = value;
                });
              },
            ),
            const SizedBox(height:15),

            /// AVAILABILITY DROPDOWN
            DropdownButtonFormField<String>(
              initialValue: selectedAvailability,
              decoration: const InputDecoration(
                labelText: "Availability Status",
                border: OutlineInputBorder(),
              ),
              items: availabilityList.map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(status),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedAvailability = value!;
                });
              },
            ),

            const SizedBox(height:15),

            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                labelText: "City",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height:10),

            TextField(
              controller: areaController,
              decoration: const InputDecoration(
                labelText: "Area",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height:10),

            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: "Address",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height:10),

            TextField(
              controller: pincodeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Pincode",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height:10),

            TextField(
              controller: expController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Experience Years",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height:10),

            TextField(
              controller: rateController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Hourly Rate",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height:25),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: insertWorker,
                child: const Text("Insert Worker"),
              ),
            )

          ],
        ),
      ),
    );
  }
}
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/service_category_api.dart';

class ServiceCategoryInsertPage extends StatefulWidget {
  const ServiceCategoryInsertPage({super.key});

  @override
  State<ServiceCategoryInsertPage> createState() =>
      _ServiceCategoryInsertPageState();
}

class _ServiceCategoryInsertPageState extends State<ServiceCategoryInsertPage> {
  final nameController = TextEditingController();
  String status = "Active";
  File? image;

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => image = File(picked.path));
    }
  }

  Future<void> insert() async {
    await ServiceCategoryApi.insertCategory(
      categoryName: nameController.text,
      status: status,
      imageFile: image,
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Category")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Category Name"),
            ),
            const SizedBox(height: 10),

            DropdownButtonFormField(
              initialValue: status,
              items: const [
                DropdownMenuItem(value: "Active", child: Text("Active")),
                DropdownMenuItem(value: "Inactive", child: Text("Inactive")),
              ],
              onChanged: (v) => status = v!,
            ),

            const SizedBox(height: 10),

            image == null
                ? const Text("No Image Selected")
                : Image.file(image!, height: 120),

            ElevatedButton(
              onPressed: pickImage,
              child: const Text("Pick Image"),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: insert,
              child: const Text("Insert Category"),
            )
          ],
        ),
      ),
    );
  }
}
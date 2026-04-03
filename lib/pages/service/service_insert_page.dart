import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/service_api.dart';
import '../../utils_helper/toast_helper.dart';

class ServiceInsertPage extends StatefulWidget {
  const ServiceInsertPage({super.key});

  @override
  State<ServiceInsertPage> createState() => _ServiceInsertPageState();
}

class _ServiceInsertPageState extends State<ServiceInsertPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _durationController = TextEditingController();
  final _descController = TextEditingController();
  final _categoryController = TextEditingController();
  String _status = "Active";
  File? _image;

  final picker = ImagePicker();

  Future pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  void submit() async {
    if (_formKey.currentState!.validate()) {
      bool res = await ServiceApi.insertService({
        "CategoryId": int.parse(_categoryController.text),
        "ServiceName": _nameController.text,
        "Price": double.parse(_priceController.text),
        "DurationMinutes": int.parse(_durationController.text),
        "Description": _descController.text,
        "Status": _status
      }, _image);

      if (res) {
        ToastHelper.showSuccess("Inserted successfully");
        Navigator.pop(context, true);
      } else {
        ToastHelper.showError("Insert failed");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Insert Service")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: "Category Id"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Service Name"),
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: "Price"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _durationController,
                decoration: const InputDecoration(labelText: "Duration Minutes"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Required" : null,
              ),
              TextFormField(
                controller: _descController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              DropdownButtonFormField(
                initialValue: _status,
                items: const [
                  DropdownMenuItem(value: "Active", child: Text("Active")),
                  DropdownMenuItem(value: "Inactive", child: Text("Inactive")),
                ],
                onChanged: (v) => setState(() => _status = v as String),
                decoration: const InputDecoration(labelText: "Status"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                  onPressed: pickImage,
                  child: Text(_image == null ? "Pick Image" : "Change Image")),
              if (_image != null)
                Image.file(_image!, width: 100, height: 100, fit: BoxFit.cover),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: submit, child: const Text("Submit")),
            ],
          ),
        ),
      ),
    );
  }
}
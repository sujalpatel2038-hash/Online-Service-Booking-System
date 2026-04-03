import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../model/service_category/service_category_model.dart';

class ServiceCategoryApi {
  static const String baseUrl = "http://10.0.2.2:5240/api/ServiceCategory";

  // ================= GET ALL CATEGORIES =================
  static Future<List<ServiceCategory>> getAllCategories() async {
    final response = await http.get(Uri.parse("$baseUrl/GetAll"));

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((e) => ServiceCategory.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load categories");
    }
  }

  // ================= INSERT CATEGORY =================
  static Future<bool> insertCategory({
    required String categoryName,
    required String status,
    File? imageFile,
  }) async {
    var request = http.MultipartRequest('POST', Uri.parse("$baseUrl/Insert"));

    request.fields['CategoryName'] = categoryName;
    request.fields['Status'] = status;

    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'ImageFile', // Must match the controller parameter name
        imageFile.path,
      ));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      var body = json.decode(response.body);
      return body['success'] == true;
    } else {
      throw Exception("Failed to insert category: ${response.body}");
    }
  }

  // ================= UPDATE CATEGORY =================
  static Future<bool> updateCategory({
    required int categoryId,
    required String categoryName,
    required String status,
    String? categoryImage,
    File? imageFile,
  }) async {
    var request = http.MultipartRequest('PUT', Uri.parse("$baseUrl/Update"));

    request.fields['CategoryId'] = categoryId.toString();
    request.fields['CategoryName'] = categoryName;
    request.fields['Status'] = status;

    if (categoryImage != null) {
      request.fields['CategoryImage'] = categoryImage;
    }

    if (imageFile != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'ImageFile', // Must match controller
        imageFile.path,
      ));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      var body = json.decode(response.body);
      return body['success'] != false; // some responses may not include 'success'
    } else {
      throw Exception("Failed to update category: ${response.body}");
    }
  }

  // ================= DELETE CATEGORY =================
  static Future<bool> deleteCategory(int id) async {
    final response = await http.delete(Uri.parse("$baseUrl/Delete/$id"));

    if (response.statusCode == 200) {
      var body = json.decode(response.body);
      return body['success'] != false;
    } else {
      throw Exception("Failed to delete category: ${response.body}");
    }
  }

  // ================= SEARCH CATEGORY =================
  static Future<List<ServiceCategory>> searchCategory(String name) async {
    final response = await http.get(Uri.parse("$baseUrl/Search?name=$name"));

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((e) => ServiceCategory.fromJson(e)).toList();
    } else {
      throw Exception("Search failed: ${response.body}");
    }
  }
}
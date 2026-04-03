import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../model/service_model.dart';

class ServiceApi {
  static const String baseUrl = "http://10.0.2.2:5240/api/Services";

  // GET ALL SERVICES
  static Future<List<Service>> getAllServices() async {
    final res = await http.get(Uri.parse("$baseUrl/GetAll"));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      return data.map((e) => Service.fromJson(e)).toList();
    }
    return [];
  }

  // GET SERVICE BY ID
  static Future<Service?> getServiceById(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/$id"));
    if (res.statusCode == 200) {
      return Service.fromJson(json.decode(res.body));
    }
    return null;
  }

  // INSERT SERVICE
  static Future<bool> insertService(Map<String, dynamic> data, File? image) async {
    var request = http.MultipartRequest('POST', Uri.parse("$baseUrl/Insert"));

    // Required fields
    request.fields['CategoryId'] = data['CategoryId'].toString();
    request.fields['ServiceName'] = data['ServiceName'] ?? '';
    request.fields['Price'] = data['Price'].toString();
    request.fields['DurationMinutes'] = data['DurationMinutes'].toString();
    request.fields['Description'] = data['Description'] ?? '';
    request.fields['Status'] = data['Status'] ?? 'Active';

    // Optional image
    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'ServiceImage',
        image.path,
        contentType: MediaType('image', 'jpeg'),
      ));
    }

    var res = await request.send();
    return res.statusCode == 200;
  }

  // UPDATE SERVICE
  static Future<bool> updateService(Map<String, dynamic> data, File? image) async {
    var request = http.MultipartRequest('PUT', Uri.parse("$baseUrl/Update"));

    request.fields['ServiceId'] = data['ServiceId'].toString();
    request.fields['CategoryId'] = data['CategoryId'].toString();
    request.fields['ServiceName'] = data['ServiceName'] ?? '';
    request.fields['Price'] = data['Price'].toString();
    request.fields['DurationMinutes'] = data['DurationMinutes'].toString();
    request.fields['Description'] = data['Description'] ?? '';
    request.fields['Status'] = data['Status'] ?? 'Active';

    if (image != null) {
      request.files.add(await http.MultipartFile.fromPath(
        'ServiceImage',
        image.path,
        contentType: MediaType('image', 'jpeg'),
      ));
    }

    var res = await request.send();
    return res.statusCode == 200;
  }

  // DELETE SERVICE
  static Future<bool> deleteService(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/Delete/$id"));
    return res.statusCode == 200;
  }

  // GET SERVICES BY CATEGORY
  static Future<List<Service>> getServicesByCategory(int categoryId) async {
    final res = await http.get(Uri.parse("$baseUrl/ByCategory/$categoryId"));
    if (res.statusCode == 200) {
      final List data = json.decode(res.body);
      return data.map((e) => Service.fromJson(e)).toList();
    }
    return [];
  }
}
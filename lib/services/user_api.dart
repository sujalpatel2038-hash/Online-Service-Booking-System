import 'dart:convert';
import 'package:http/http.dart' as http;

class UserApi {
  static const String baseUrl = 'http://10.0.2.2:5240/api/Users';

  // ---------------- UPDATE USER ----------------
  Future<Map<String, dynamic>> updateUser({
    required int userId,
    String? userName,
    String? email,
    String? password,
    String? phone,
    String? status,
    String? imagePath,
  }) async {
    final url = Uri.parse('$baseUrl/Update');

    var request = http.MultipartRequest('PUT', url);

    request.fields['UserId'] = userId.toString();

    if (userName != null) request.fields['UserName'] = userName;
    if (email != null) request.fields['Email'] = email;
    if (password != null) request.fields['Password'] = password;
    if (phone != null) request.fields['Phone'] = phone;
    if (status != null) request.fields['Status'] = status;

    if (imagePath != null) {
      request.files.add(await http.MultipartFile.fromPath('UserProfile', imagePath));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('User update failed: ${response.statusCode} ${response.body}');
  }

  // ---------------- DELETE USER ----------------
  Future<Map<String, dynamic>> deleteUser(int userId) async {
    final url = Uri.parse('$baseUrl/Delete/$userId');

    final response = await http.delete(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Delete failed: ${response.statusCode} ${response.body}');
  }

  // ---------------- SEARCH USER BY NAME ----------------
  Future<List<dynamic>> searchUserByName(String name) async {
    final url = Uri.parse('$baseUrl/Search').replace(queryParameters: {
      'name': name,
    });

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Search failed: ${response.statusCode}');
  }

  Future<List<dynamic>> getAllUsers() async {
    final url = Uri.parse('$baseUrl/All');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Failed to load users');
  }
}
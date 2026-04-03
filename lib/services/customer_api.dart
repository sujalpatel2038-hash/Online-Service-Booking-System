import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/user/user_login_model.dart';
import '../model/user/user_model.dart';

class CustomerApi {
  static const String baseUrl = "http://10.0.2.2:5240/api/Users";

  // ================= LOGIN =================
  Future<Map<String, dynamic>> login(UserLoginDto dto) async {
    final url = Uri.parse("$baseUrl/Customer/Login");

    var request = http.MultipartRequest("POST", url);
    request.fields['Email'] = dto.email;
    request.fields['Password'] = dto.password;
    request.fields['Role'] = "Customer"; // Required by SQL Procedure

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Customer login failed: ${response.statusCode} ${response.body}");
  }

  // ================= VERIFY OTP =================
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {

    final url = Uri.parse("$baseUrl/Customer/VerifyOtp");

    var request = http.MultipartRequest("POST", url);

    request.fields['Email'] = email;
    request.fields['OTP'] = otp;

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {

      final data = jsonDecode(response.body);

      return data;

    } else {

      throw Exception(
          "Customer OTP verification failed: ${response.statusCode} ${response.body}");

    }
  }
  // ================= REGISTER =================
  Future<Map<String, dynamic>> register({
    required String userName,
    required String email,
    required String password,
    required String phone,
    String? imagePath,
  }) async {
    final url = Uri.parse("$baseUrl/Customer/Register");

    var request = http.MultipartRequest("POST", url);
    request.fields['UserName'] = userName;
    request.fields['Email'] = email;
    request.fields['Password'] = password;
    request.fields['Phone'] = phone;

    if (imagePath != null && imagePath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath("UserProfile", imagePath));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Customer registration failed: ${response.statusCode} ${response.body}");
  }

  // ================= FORGOT PASSWORD (SEND OTP) =================
  Future<Map<String, dynamic>> sendForgotPasswordOtp(String email) async {
    final url = Uri.parse("$baseUrl/ForgotPassword");

    var request = http.MultipartRequest("POST", url);
    request.fields['Email'] = email;

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          "Send forgot password OTP failed: ${response.statusCode} ${response.body}");
    }
  }
  // ================= RESET PASSWORD =================
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,          // ✅ ADD THIS
    required String newPassword,
  }) async {
    final url = Uri.parse("$baseUrl/ResetPassword");

    var request = http.MultipartRequest("POST", url);
    request.fields['Email'] = email;
    request.fields['OTP'] = otp;                  // ✅ IMPORTANT
    request.fields['NewPassword'] = newPassword;

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception(
          "Reset password failed: ${response.statusCode} ${response.body}");
    }
  }
  // ================= LOGOUT =================
  Future<Map<String, dynamic>> logout({
    required int userId,
  }) async {
    final url = Uri.parse("$baseUrl/Logout");

    var request = http.MultipartRequest("POST", url);
    request.fields['UserId'] = userId.toString();

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Logout failed: ${response.statusCode} ${response.body}");
  }

  // ================= GET ALL CUSTOMERS =================
  Future<List<User>> getCustomers() async {
    final url = Uri.parse("$baseUrl/GetByRole/Customer");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((e) => User.fromJson(e)).toList();
    }
    throw Exception("Failed to fetch customers: ${response.statusCode}");
  }

  // ================= GET CUSTOMER BY ID =================
  Future<User> getCustomerById(int userId) async {
    final url = Uri.parse("$baseUrl/$userId");

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    }
    throw Exception("Failed to fetch customer: ${response.statusCode}");
  }
}
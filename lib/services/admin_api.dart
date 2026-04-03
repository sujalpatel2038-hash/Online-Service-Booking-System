import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/user/user_login_model.dart';

class AdminApi {
  static const String baseUrl = "http://10.0.2.2:5240/api/Users";

  // ================= LOGIN =================
  Future<Map<String, dynamic>> login(UserLoginDto dto) async {
    final url = Uri.parse("$baseUrl/Admin/Login");

    var request = http.MultipartRequest("POST", url);
    request.fields['Email'] = dto.email;
    request.fields['Password'] = dto.password;
    request.fields['Role'] = "Admin"; // Required by controller

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Admin login failed: ${response.statusCode} ${response.body}");
  }

  // ================= VERIFY OTP =================
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    final url = Uri.parse("$baseUrl/Admin/VerifyOtp");

    var request = http.MultipartRequest("POST", url);
    request.fields['Email'] = email;
    request.fields['OTP'] = otp;

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Admin OTP verification failed: ${response.statusCode} ${response.body}");
  }

  // ================= FORGOT PASSWORD (SEND OTP) =================
  Future<Map<String, dynamic>> sendForgotPasswordOtp(String email) async {
    final url = Uri.parse("$baseUrl/ForgotPassword"); // Controller endpoint

    var request = http.MultipartRequest("POST", url);
    request.fields['Email'] = email;

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Send forgot password OTP failed: ${response.statusCode} ${response.body}");
  }

  // ================= RESET PASSWORD =================
  Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final url = Uri.parse("$baseUrl/ResetPassword"); // Controller endpoint

    var request = http.MultipartRequest("POST", url);
    request.fields['Email'] = email;
    request.fields['NewPassword'] = newPassword;

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    throw Exception("Reset password failed: ${response.statusCode} ${response.body}");
  }

  // ================= LOGOUT =================
  Future<Map<String, dynamic>> logout({
    required int userId, // Controller expects UserId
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
}
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/user/user_login_model.dart';
import '../model/worker_model.dart';

class WorkerApi {
  static const String userBaseUrl = "http://10.0.2.2:5240/api/Users";
  static const String workerBaseUrl = "http://10.0.2.2:5240/api/Workers";

  // ================= LOGIN =================
  Future<Map<String, dynamic>> login(UserLoginDto dto) async {
    final url = Uri.parse("$userBaseUrl/Worker/Login");
    var request = http.MultipartRequest("POST", url);
    request.fields['Email'] = dto.email;
    request.fields['Password'] = dto.password;
    request.fields['Role'] = "Worker";

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
        "Worker login failed: ${response.statusCode} ${response.body}");
  }

  // ================= REGISTER =================
  Future<Map<String, dynamic>> register({
    required String userName,
    required String email,
    required String password,
    required String phone,
    String? imagePath,
  }) async {
    final url = Uri.parse("$userBaseUrl/Worker/Register");
    var request = http.MultipartRequest("POST", url);
    request.fields['UserName'] = userName;
    request.fields['Email'] = email;
    request.fields['Password'] = password;
    request.fields['Phone'] = phone;
    request.fields['Role'] = "Worker";

    if (imagePath != null && imagePath.isNotEmpty) {
      request.files.add(await http.MultipartFile.fromPath("UserProfile", imagePath));
    }

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception(
        "Worker registration failed: ${response.statusCode} ${response.body}");
  }

  // ================= GET ALL WORKERS =================
  static Future<List<Worker>> getAllWorkers() async {
    final response = await http.get(Uri.parse("$workerBaseUrl/GetAll"));

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      List data = jsonData['data'] ?? [];
      return data.map((e) => Worker.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load workers: ${response.statusCode}");
    }
  }

  // ================= GET WORKER BY ID =================
  static Future<Worker?> getWorkerById(int workerId) async {
    final response = await http.get(Uri.parse("$workerBaseUrl/GetById/$workerId"));

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return Worker.fromJson(jsonData['data']);
    } else if (response.statusCode == 404) {
      return null;
    } else {
      throw Exception("Failed to load worker: ${response.statusCode}");
    }
  }


  // ================= GET WORKERS BY CATEGORY =================
  static Future<List<Worker>> getWorkersByCategory(int categoryId) async {
    final response = await http.get(Uri.parse("$workerBaseUrl/ByCategory/$categoryId"));

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      List data = jsonData['data'] ?? [];
      return data.map((e) => Worker.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load workers by category: ${response.statusCode}");
    }
  }


  // ================= DELETE WORKER =================
  static Future<bool> deleteWorker(int workerId) async {
    final response = await http.delete(
      Uri.parse("$workerBaseUrl/DeleteWorker/$workerId"),
    );
    return response.statusCode == 200;
  }

  // ================= APPROVE/REJECT/COMPLETE WORKER =================
  static Future<bool> approveWorker(int workerId) async {
    final response = await http.put(Uri.parse("$workerBaseUrl/ApproveWorker/$workerId"));
    return response.statusCode == 200;
  }

  static Future<bool> rejectWorker(int workerId) async {
    final response = await http.put(Uri.parse("$workerBaseUrl/RejectWorker/$workerId"));
    return response.statusCode == 200;
  }

  static Future<bool> completeWorker(int workerId) async {
    final response = await http.put(Uri.parse("$workerBaseUrl/CompleteWorker/$workerId"));
    return response.statusCode == 200;
  }

  // ================= VERIFY OTP =================
  Future<Map<String, dynamic>> verifyOtp({
    required String email,
    required String otp,
  }) async {

    final url = Uri.parse("$userBaseUrl/Worker/VerifyOtp");

    var request = http.MultipartRequest("POST", url);

    request.fields['Email'] = email;
    request.fields['Otp'] = otp;

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception("OTP verification failed: ${response.statusCode}");
  }


// ================= INSERT WORKER =================
  Future<bool> insertWorker({
    required int userId,
    required int categoryId,
    String? address,
    String? area,
    String? city,
    String? pincode,
    int experienceYears = 0,
    required double hourlyRate,
    String availabilityStatus = "Available",
  }) async {
    final response = await http.post(
      Uri.parse("$workerBaseUrl/Insert"),
      body: {
        'UserId': userId.toString(),
        'CategoryId': categoryId.toString(),
        'Address': address ?? "",
        'Area': area ?? "",
        'City': city ?? "",
        'Pincode': pincode ?? "",
        'ExperienceYears': experienceYears.toString(),
        'HourlyRate': hourlyRate.toString(),
        'AvailabilityStatus': availabilityStatus,
      },
    );

    return response.statusCode == 200;
  }

// ================= UPDATE WORKER =================
  Future<bool> updateWorker({
    required int workerId,
    required int categoryId,
    String? address,
    String? area,
    String? city,
    String? pincode,
    int experienceYears = 0,
    required double hourlyRate,
    String availabilityStatus = "Available",
    String status = "Active",
  }) async {
    final response = await http.put(
      Uri.parse("$workerBaseUrl/Update"),
      body: {
        'WorkerId': workerId.toString(),
        'CategoryId': categoryId.toString(),
        'Address': address ?? "",
        'Area': area ?? "",
        'City': city ?? "",
        'Pincode': pincode ?? "",
        'ExperienceYears': experienceYears.toString(),
        'HourlyRate': hourlyRate.toString(),
        'AvailabilityStatus': availabilityStatus,
        'Status': status,
      },
    );

    return response.statusCode == 200;
  }

}
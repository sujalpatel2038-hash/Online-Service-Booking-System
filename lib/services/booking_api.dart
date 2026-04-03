import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/booking_model.dart';
import '../model/worker_dashboard_model.dart';

class BookingApi {

  static const String baseUrl = "http://10.0.2.2:5240/api/Booking";

  /// ================= CREATE BOOKING =================

  static Future<String> createBooking(Booking booking) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/Create"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "customerId": booking.customerId,
          "serviceId": booking.serviceId,
          "workerId": booking.workerId,
          "bookingDate": booking.bookingDate.toIso8601String(),
          "timeSlot": booking.timeSlot,
          "fullAddress": booking.fullAddress,
          "area": booking.area,
          "pincode": booking.pincode,
          "latitude": booking.latitude,
          "longitude": booking.longitude,
          "totalAmount": 0
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        return "success";
      }

      return data["message"] ?? "Booking failed";

    } catch (e) {
      print("Create booking error: $e");
      return "error";
    }
  }

  /// ================= GET CUSTOMER BOOKINGS =================

  static Future<List<Booking>> getCustomerBookings(int customerId) async {

    try {

      final response =
      await http.get(Uri.parse("$baseUrl/Customer/$customerId"));

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        List list = data["data"] ?? [];

        return list.map((e) => Booking.fromJson(e)).toList();
      }

      return [];

    } catch (e) {

      print("Customer booking error: $e");

      return [];
    }
  }

  /// ================= GET WORKER BOOKINGS ================= ///
  static Future<List<Booking>> getWorkerBookings(int workerId) async {
    try {
      final response =
      await http.get(Uri.parse("$baseUrl/Worker/$workerId"));

      print("WorkerId Sent: $workerId");
      print("API Response: ${response.body}");

      if (response.statusCode == 200) {
        final jsonData = jsonDecode(response.body);

        List data = jsonData["data"] ?? [];

        print("Total Jobs Found: ${data.length}");

        return data.map((e) => Booking.fromJson(e)).toList();
      }

      return [];
    } catch (e) {
      print("Worker booking error: $e");
      return [];
    }
  }

  /// ================= UPDATE STATUS =================
  ///
  static Future<bool> updateBookingStatus({
    required int bookingId,
    required String status,
    required String message,
    int? workerId,
  }) async {

    final url = Uri.parse(
        "$baseUrl/UpdateStatus"
            "?bookingId=$bookingId"
            "&status=$status"
            "&statusMessage=$message"
            "${workerId != null ? "&workerId=$workerId" : ""}"
    );

    final response = await http.put(url);

    print("Request URL: $url");
    print("Status Code: ${response.statusCode}");
    print("Response: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data["success"] == true;
    }

    return false;
  }


  /// ================= GENERATE OTP =================

  static Future<bool> generateOtp(int bookingId) async {

    try {

      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/end-work"),
      );

      request.fields["BookingId"] = bookingId.toString();

      var response = await request.send();

      var resBody = await response.stream.bytesToString();

      var data = jsonDecode(resBody);

      return data["success"] == true;

    } catch (e) {

      print("OTP error: $e");

      return false;
    }
  }

  /// ================= VERIFY OTP =================

  static Future<bool> verifyOtp(int bookingId, String otp) async {

    try {

      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/verify-otp"),
      );

      request.fields["BookingId"] = bookingId.toString();

      request.fields["Otp"] = otp;

      var response = await request.send();

      var resBody = await response.stream.bytesToString();

      var data = jsonDecode(resBody);

      return data["success"] == true;

    } catch (e) {

      print("Verify OTP error: $e");

      return false;
    }
  }

  /// ================= WORKER DASHBOARD =================

  static Future<WorkerDashboardModel?> getDashboard(int workerId) async {

    try {

      final url = Uri.parse("$baseUrl/Dashboard?workerId=$workerId");

      final response = await http.get(url);

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        if (data["success"] == true) {

          return WorkerDashboardModel.fromJson(data["data"]);
        }
      }

    } catch (e) {

      print("Dashboard API Error: $e");
    }

    return null;
  }
}
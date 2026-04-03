import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class PaymentApi {

  static const String baseUrl = "http://10.0.2.2:5240/api/payment";

  /// CREATE PAYMENT
  static Future<int?> createPayment(int bookingId,
      String paymentMethod,
      double amount) async {
    final response = await http.post(
      Uri.parse("$baseUrl/CreatePayment"),
      body: {
        "BookingId": bookingId.toString(),
        "PaymentMethod": paymentMethod,
        "Amount": amount.toString(),
      },
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      if (data["success"] == true) {
        return data["paymentId"];
      }
    }

    return null;
  }

  /// COMPLETE PAYMENT
  static Future<bool> completePayment(int bookingId,
      String transactionId,
      String gateway) async {
    final response = await http.post(
      Uri.parse("$baseUrl/CompletePayment"),
      body: {
        "BookingId": bookingId.toString(),
        "TransactionId": transactionId,
        "PaymentGateway": gateway,
      },
    );

    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);

      return data["success"] == true;
    }

    return false;
  }

  /// RECEIPT DOWNLOAD URL
  static Future<void> openReceipt(int bookingId) async {
    final Uri url = Uri.parse(
        "http://10.0.2.2:5240/api/Payment/DownloadReceipt/$bookingId");

    try {
      bool launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        throw "Could not launch URL";
      }
    } catch (e) {
      print("ERROR: $e");
    }
  }
}
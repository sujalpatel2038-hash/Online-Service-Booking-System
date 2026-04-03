class CreatePaymentRequest {
  int bookingId;
  String paymentMethod;
  double amount;

  CreatePaymentRequest({
    required this.bookingId,
    required this.paymentMethod,
    required this.amount,
  });

  Map<String, dynamic> toJson() {
    return {
      "BookingId": bookingId,
      "PaymentMethod": paymentMethod,
      "Amount": amount,
    };
  }
}

class CompletePaymentRequest {
  int bookingId;
  String transactionId;
  String paymentGateway;

  CompletePaymentRequest({
    required this.bookingId,
    required this.transactionId,
    required this.paymentGateway,
  });

  Map<String, dynamic> toJson() {
    return {
      "BookingId": bookingId,
      "TransactionId": transactionId,
      "PaymentGateway": paymentGateway,
    };
  }
}
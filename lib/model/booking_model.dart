class Booking {

  int bookingId;
  int customerId;
  int serviceId;
  int? workerId;

  DateTime bookingDate;
  String? timeSlot;

  String? fullAddress;
  String? area;
  String? pincode;

  double latitude;
  double longitude;

  double totalAmount;

  String? status;
  String? statusMessage;

  String? paymentStatus; // ✅ ADD THIS

  String? customerName;
  String? workerName;
  String? workerPhone;

  String? serviceName;
  String? serviceImage;

  int? totalMinutes;

  DateTime createdAt;

  Booking({
    required this.bookingId,
    required this.customerId,
    required this.serviceId,
    this.workerId,
    required this.bookingDate,
    this.timeSlot,
    this.fullAddress,
    this.area,
    this.pincode,
    required this.latitude,
    required this.longitude,
    required this.totalAmount,
    this.status,
    this.statusMessage,
    this.paymentStatus,
    this.customerName,
    this.workerName,
    this.workerPhone,
    this.serviceName,
    this.serviceImage,
    this.totalMinutes,
    required this.createdAt,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      bookingId: json["bookingId"] ?? 0,
      customerId: json["customerId"] ?? 0,
      serviceId: json["serviceId"] ?? 0,
      workerId: json["workerId"],

      bookingDate: json["bookingDate"] != null
          ? DateTime.parse(json["bookingDate"])
          : DateTime.now(),

      timeSlot: json["timeSlot"],

      fullAddress: json["fullAddress"],
      area: json["area"],
      pincode: json["pincode"],

      latitude: (json["latitude"] ?? 0).toDouble(),
      longitude: (json["longitude"] ?? 0).toDouble(),

      totalAmount: (json["totalAmount"] ?? 0).toDouble(),

      status: json["status"],

      // 🔥 FIXED
      statusMessage: json["statusMessage"]?.toString(),

      paymentStatus: json["paymentStatus"]?.toString(),

      customerName: json["customerName"],
      workerName: json["workerName"],
      workerPhone: json["workerPhone"],

      serviceName: json["serviceName"],
      serviceImage: json["serviceImage"],

      totalMinutes: json["totalMinutes"] != null
          ? int.tryParse(json["totalMinutes"].toString())
          : null,

      createdAt: json["createdAt"] != null
          ? DateTime.parse(json["createdAt"])
          : DateTime.now(),
    );
  }
}
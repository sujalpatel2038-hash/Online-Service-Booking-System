class Worker {
  int workerId;
  int userId;
  int categoryId;

  String? address;
  String? area;
  String? city;
  String? pincode;

  int experienceYears;
  double hourlyRate;

  String? availabilityStatus;
  String? approvalStatus;
  String? status;

  DateTime? createdAt;

  String? userName;
  String? email;
  String? phone;
  String? userProfile;

  String? categoryName;

  Worker({
    required this.workerId,
    required this.userId,
    required this.categoryId,
    this.address,
    this.area,
    this.city,
    this.pincode,
    required this.experienceYears,
    required this.hourlyRate,
    this.availabilityStatus,
    this.approvalStatus,
    this.status,
    this.createdAt,
    this.userName,
    this.email,
    this.phone,
    this.userProfile,
    this.categoryName,
  });

  factory Worker.fromJson(Map<String, dynamic> json) {
    return Worker(
      workerId: json['workerId'] ?? 0,
      userId: json['userId'] ?? 0,
      categoryId: json['categoryId'] ?? 0,

      address: json['address'],
      area: json['area'],
      city: json['city'],
      pincode: json['pincode'],

      experienceYears: json['experienceYears'] ?? 0,
      hourlyRate: (json['hourlyRate'] ?? 0).toDouble(),

      availabilityStatus: json['availabilityStatus'],
      approvalStatus: json['approvalStatus'],
      status: json['status'],

      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,

      userName: json['userName'],
      email: json['email'],
      phone: json['phone'],
      userProfile: json['userProfile'],

      categoryName: json['categoryName'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "workerId": workerId,
      "userId": userId,
      "categoryId": categoryId,
      "address": address,
      "area": area,
      "city": city,
      "pincode": pincode,
      "experienceYears": experienceYears,
      "hourlyRate": hourlyRate,
      "availabilityStatus": availabilityStatus,
      "approvalStatus": approvalStatus,
      "status": status,
      "createdAt": createdAt?.toIso8601String(),
      "userName": userName,
      "email": email,
      "phone": phone,
      "userProfile": userProfile,
      "categoryName": categoryName,
    };
  }
}
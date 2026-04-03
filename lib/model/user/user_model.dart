class User {
  final int userId;
  final String? userProfile;
  final String? userName;
  final String? email;
  final String? phone;
  final String? role;
  final String? status;

  User({
    required this.userId,
    this.userProfile,
    this.userName,
    this.email,
    this.phone,
    this.role,
    this.status,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'] ?? 0,
      userName: json['userName'] ?? "",
      email: json['email'] ?? "",
      phone: json['phone'] ?? "",
      status: json['status'] ?? "",
      userProfile: json['userProfile'] ?? "",
    );
  }
}
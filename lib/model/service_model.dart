class Service {
  final int serviceId;
  final int categoryId;
  final String categoryName;
  final String serviceName;
  final String serviceImage;
  final double price;
  final int durationMinutes;
  final String description;
  final String status;

  Service({
    required this.serviceId,
    required this.categoryId,
    required this.categoryName,
    required this.serviceName,
    required this.serviceImage,
    required this.price,
    required this.durationMinutes,
    required this.description,
    required this.status,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      serviceId: json['serviceId'],
      categoryId: json['categoryId'],
      categoryName: json['categoryName'] ?? '',
      serviceName: json['serviceName'] ?? '',
      serviceImage: json['serviceImage'] ?? '',
      price: (json['price'] is int)
          ? (json['price'] as int).toDouble()
          : json['price'] ?? 0.0,
      durationMinutes: json['durationMinutes'] ?? 0,
      description: json['description'] ?? '',
      status: json['status'] ?? '',
    );
  }
}
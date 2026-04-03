class ServiceCategory {
  int? categoryId;
  String? categoryName;
  String? status;
  String? categoryImage;

  ServiceCategory({
    this.categoryId,
    this.categoryName,
    this.status,
    this.categoryImage,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      categoryId: json['categoryId'],
      categoryName: json['categoryName'],
      status: json['status'],
      categoryImage: json['categoryImage'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "categoryId": categoryId,
      "categoryName": categoryName,
      "status": status,
      "categoryImage": categoryImage,
    };
  }
}
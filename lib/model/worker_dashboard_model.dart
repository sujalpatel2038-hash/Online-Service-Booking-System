class WorkerDashboardModel {

  final int todayJobs;
  final int completedJobs;
  final int pendingJobs;
  final List<WorkerJob> jobs;

  WorkerDashboardModel({
    required this.todayJobs,
    required this.completedJobs,
    required this.pendingJobs,
    required this.jobs,
  });

  factory WorkerDashboardModel.fromJson(Map<String, dynamic> json) {

    return WorkerDashboardModel(
      todayJobs: json["todayJobs"] ?? 0,
      completedJobs: json["completedJobs"] ?? 0,
      pendingJobs: json["pendingJobs"] ?? 0,
      jobs: (json["jobs"] as List<dynamic>? ?? [])
          .map((e) => WorkerJob.fromJson(e))
          .toList(),
    );
  }
}

class WorkerJob {

  final int bookingId;
  final String customerName;
  final String serviceName;
  final String serviceImage;
  final String fullAddress;
  final String timeSlot;
  final String status;

  WorkerJob({
    required this.bookingId,
    required this.customerName,
    required this.serviceName,
    required this.serviceImage,
    required this.fullAddress,
    required this.timeSlot,
    required this.status,
  });

  factory WorkerJob.fromJson(Map<String, dynamic> json) {

    return WorkerJob(
      bookingId: json["bookingId"] ?? 0,
      customerName: json["customerName"] ?? "",
      serviceName: json["serviceName"] ?? "",
      serviceImage: json["serviceImage"] ?? "",
      fullAddress: json["fullAddress"] ?? "",
      timeSlot: json["timeSlot"] ?? "",
      status: json["status"] ?? "",
    );
  }
}
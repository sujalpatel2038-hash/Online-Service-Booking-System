import 'package:flutter/material.dart';
import '../../model/worker_model.dart';
import '../../services/worker_api.dart';
import 'worker_update_page.dart';

class WorkerDetailPage extends StatelessWidget {
  final Worker worker;

  const WorkerDetailPage({super.key, required this.worker});

  // Modern Slate Palette & Base URL
  final Color primarySlate = const Color(0xFF2D3436);
  final String imageBaseUrl = "http://10.0.2.2:5240";

  @override
  Widget build(BuildContext context) {
    String imageUrl = "";
    if (worker.userProfile != null && worker.userProfile!.isNotEmpty) {
      imageUrl = imageBaseUrl + worker.userProfile!;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: primarySlate,
        centerTitle: true,
        title: const Text(
          "Worker Profile",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- Top Header Section ---
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              padding: const EdgeInsets.only(bottom: 35, top: 10),
              child: Column(
                children: [
                  // --- Profile Image ---
                  Container(
                    width: 130,
                    height: 130,
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        )
                      ],
                    ),
                    child: CircleAvatar(
                      radius: 60,
                      backgroundColor: const Color(0xFFF8F9FA),
                      backgroundImage: imageUrl.isNotEmpty ? NetworkImage(imageUrl) : null,
                      child: imageUrl.isEmpty
                          ? Icon(Icons.person_outline_rounded, size: 50, color: Colors.grey.shade400)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    worker.userName ?? "Unnamed Worker",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: primarySlate,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    worker.categoryName?.toUpperCase() ?? "GENERAL PROFESSIONAL",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // --- Details Card ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    _buildDetailRow(Icons.email_outlined, "Email", worker.email ?? "N/A"),
                    _divider(),
                    _buildDetailRow(Icons.phone_android_outlined, "Phone", worker.phone ?? "N/A"),
                    _divider(),
                    _buildDetailRow(Icons.location_on_outlined, "City", worker.city ?? "N/A"),
                    _divider(),
                    _buildDetailRow(Icons.history_outlined, "Experience", "${worker.experienceYears} Years"),
                    _divider(),
                    _buildDetailRow(Icons.payments_outlined, "Hourly Rate", "₹${worker.hourlyRate}/hr"),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 35),

            // --- Action Buttons ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: _buildActionButton(
                      label: "Remove",
                      icon: Icons.delete_forever_outlined,
                      color: const Color(0xFFFFF1F0),
                      textColor: const Color(0xFFF5222D),
                      onPressed: () => _confirmDelete(context),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildActionButton(
                      label: "Edit Profile",
                      icon: Icons.edit_note_rounded,
                      color: primarySlate,
                      textColor: Colors.white,
                      onPressed: () async {
                        var result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UpdateWorkerPage(worker: worker),
                          ),
                        );
                        if (result == true) Navigator.pop(context, true);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: primarySlate),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _divider() => Divider(height: 1, color: Colors.grey.shade100);

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color textColor,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 15)),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Confirm Delete", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Are you sure you want to remove this worker permanently?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await WorkerApi.deleteWorker(worker.workerId);
              if (context.mounted) {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context, true); // Return to list
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
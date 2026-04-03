import 'package:flutter/material.dart';
import '../../model/service_model.dart';
import '../../services/service_api.dart';
import '../../utils_helper/toast_helper.dart';
import 'service_update_page.dart';

class ServiceDetailPage extends StatefulWidget {
  final int serviceId;
  const ServiceDetailPage({super.key, required this.serviceId});

  @override
  State<ServiceDetailPage> createState() => _ServiceDetailPageState();
}

class _ServiceDetailPageState extends State<ServiceDetailPage> {
  Service? service;
  bool loading = true;
  final String baseUrl = "http://10.0.2.2:5240/services";
  final Color primarySlate = const Color(0xFF2D3436);

  @override
  void initState() {
    super.initState();
    fetchService();
  }

  void fetchService() async {
    setState(() => loading = true);
    try {
      service = await ServiceApi.getServiceById(widget.serviceId);
    } catch (e) {
      ToastHelper.showError("Failed to fetch service details");
    }
    setState(() => loading = false);
  }

  void _confirmDelete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Service?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("Are you sure you want to remove this service from the catalog?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              bool res = await ServiceApi.deleteService(widget.serviceId);
              if (res) {
                ToastHelper.showSuccess("Deleted successfully");
                if (mounted) Navigator.pop(context, true);
              } else {
                ToastHelper.showError("Delete failed");
              }
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: primarySlate,
        centerTitle: true,
        title: const Text(
          "Service Overview",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: loading
          ? Center(child: CircularProgressIndicator(color: primarySlate, strokeWidth: 2))
          : service == null
          ? const Center(child: Text("Service not found"))
          : SingleChildScrollView(
        child: Column(
          children: [
            // --- Header Section ---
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
                  // --- Modern Service Image ---
                  Container(
                    width: 140,
                    height: 140,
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
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(70),
                      child: service!.serviceImage.isNotEmpty
                          ? Image.network(
                        "$baseUrl/${service!.serviceImage}",
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image_outlined, size: 60, color: Colors.grey),
                      )
                          : const Icon(Icons.image_outlined, size: 60, color: Colors.grey),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    service!.serviceName,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primarySlate),
                  ),
                  const SizedBox(height: 10),
                  // Status Badge
                  _buildStatusBadge(service!.status),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- Pricing & Duration Card ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 15, offset: const Offset(0, 5)),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _infoColumn(Icons.payments_outlined, "Price", "₹${service!.price}"),
                    Container(height: 30, width: 1, color: Colors.grey.shade200),
                    _infoColumn(Icons.schedule_outlined, "Duration", "${service!.durationMinutes} min"),
                  ],
                ),
              ),
            ),

            // --- Description Section ---
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("DESCRIPTION",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.1)),
                  const SizedBox(height: 12),
                  Text(
                    service!.description.isNotEmpty ? service!.description : "No description provided for this service.",
                    style: TextStyle(fontSize: 15, color: Colors.grey.shade700, height: 1.5),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // --- Action Buttons ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: _actionButton(
                      label: "Remove",
                      icon: Icons.delete_forever_outlined,
                      color: const Color(0xFFFFF1F0),
                      textColor: const Color(0xFFF5222D),
                      onPressed: _confirmDelete,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _actionButton(
                      label: "Edit Service",
                      icon: Icons.edit_note_rounded,
                      color: primarySlate,
                      textColor: Colors.white,
                      onPressed: () async {
                        bool? updated = await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => ServiceUpdatePage(service: service!)));
                        if (updated == true) fetchService();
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

  Widget _buildStatusBadge(String status) {
    bool isActive = status.toLowerCase() == "active";
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: isActive ? Colors.green.shade700 : Colors.red.shade700,
          letterSpacing: 1.0,
        ),
      ),
    );
  }

  Widget _infoColumn(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: primarySlate, size: 20),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _actionButton({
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
}
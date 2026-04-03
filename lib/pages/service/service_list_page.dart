import 'package:flutter/material.dart';
import '../../model/service_model.dart';
import '../../services/service_api.dart';
import '../../utils_helper/toast_helper.dart';
import 'service_insert_page.dart';
import 'service_detail_page.dart';

class ServiceListPage extends StatefulWidget {
  const ServiceListPage({super.key});

  @override
  State<ServiceListPage> createState() => _ServiceListPageState();
}

class _ServiceListPageState extends State<ServiceListPage> {
  List<Service> services = [];
  List<Service> filteredServices = [];
  bool loading = true;

  // Modern Slate Palette
  final Color primarySlate = const Color(0xFF2D3436);
  final String baseUrl = "http://10.0.2.2:5240/services";
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchServices();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    String query = searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredServices = List.from(services);
      } else {
        filteredServices = services
            .where((s) => s.serviceName.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  Future<void> fetchServices() async {
    setState(() => loading = true);
    try {
      services = await ServiceApi.getAllServices();
      _onSearchChanged();
    } catch (e) {
      ToastHelper.showError("Failed to fetch services");
    }
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA), // Soft background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: primarySlate,
        centerTitle: true,
        title: const Text(
          "Our Services",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: searchController,
              style: const TextStyle(fontSize: 15),
              decoration: InputDecoration(
                hintText: "Search services...",
                prefixIcon: Icon(Icons.search_rounded, color: Colors.grey.shade400),
                filled: true,
                fillColor: const Color(0xFFF8F9FA),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.withOpacity(0.1)),
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primarySlate,
        elevation: 4,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
        onPressed: () async {
          bool? inserted = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ServiceInsertPage()),
          );
          if (inserted == true) fetchServices();
        },
      ),
      body: loading
          ? Center(child: CircularProgressIndicator(color: primarySlate, strokeWidth: 2))
          : RefreshIndicator(
        color: primarySlate,
        onRefresh: fetchServices,
        child: filteredServices.isEmpty
            ? _buildEmptyState()
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: filteredServices.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildServiceCard(filteredServices[index]);
          },
        ),
      ),
    );
  }

  Widget _buildServiceCard(Service s) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            bool? updatedOrDeleted = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ServiceDetailPage(serviceId: s.serviceId),
              ),
            );
            if (updatedOrDeleted == true) fetchServices();
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // --- Image Container ---
                Container(
                  width: 65,
                  height: 65,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: s.serviceImage.isNotEmpty
                        ? Image.network(
                      "$baseUrl/${s.serviceImage}",
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                          Icon(Icons.broken_image_outlined, color: Colors.grey.shade300),
                    )
                        : Icon(Icons.image_outlined, color: Colors.grey.shade300),
                  ),
                ),
                const SizedBox(width: 16),
                // --- Details ---
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.serviceName,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: primarySlate,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Tap to view details",
                        style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade300),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "No services found",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../model/service_model.dart';
import '../../services/service_api.dart';
import 'customer_service_detail_page.dart';

class CustomerServiceListPage extends StatefulWidget {
  final int categoryId;
  final String categoryName;
  final int customerId; // Add customerId

  const CustomerServiceListPage({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.customerId, // required
  });

  @override
  State<CustomerServiceListPage> createState() =>
      _CustomerServiceListPageState();
}

class _CustomerServiceListPageState extends State<CustomerServiceListPage> {
  List<Service> services = [];
  List<Service> filteredServices = [];
  bool loading = true;
  final TextEditingController searchController = TextEditingController();

  // Base URL for service images
  final String imageBaseUrl = "http://10.0.2.2:5240/services";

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

  /// Fetch services from API for the selected category
  Future<void> fetchServices() async {
    setState(() => loading = true);
    try {
      services = await ServiceApi.getServicesByCategory(widget.categoryId);
      filteredServices = List.from(services); // copy for filtering
    } catch (e) {
      debugPrint("Error fetching services: $e");
      filteredServices = [];
    } finally {
      setState(() => loading = false);
    }
  }

  /// Filter services based on search input
  void _onSearchChanged() {
    String query = searchController.text.toLowerCase();
    setState(() {
      filteredServices = query.isEmpty
          ? List.from(services)
          : services
          .where(
              (s) => s.serviceName.toLowerCase().contains(query.trim()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.categoryName} Services"),
        backgroundColor: Colors.blueAccent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search service...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : filteredServices.isEmpty
          ? const Center(child: Text("No services available"))
          : RefreshIndicator(
        onRefresh: fetchServices,
        child: ListView.builder(
          itemCount: filteredServices.length,
          itemBuilder: (context, index) {
            final service = filteredServices[index];
            return Card(
              margin: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 6),
              child: ListTile(
                leading: service.serviceImage.isNotEmpty
                    ? Image.network(
                  "$imageBaseUrl/${service.serviceImage}",
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image),
                )
                    : const Icon(Icons.image),
                title: Text(service.serviceName),
                subtitle: Text(
                    "₹${service.price.toStringAsFixed(2)} | ${service.durationMinutes} mins"),
                onTap: () async {
                  // Navigate to service detail page
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CustomerServiceDetailPage(
                        service: service,
                        customerId: widget.customerId, // pass customerId
                      ),
                    ),
                  );
                  fetchServices(); // auto-refresh after returning
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
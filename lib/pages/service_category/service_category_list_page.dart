import 'package:flutter/material.dart';
import '../../services/service_category_api.dart';
import '../../model/service_category/service_category_model.dart';
import 'service_category_insert_page.dart';
import 'service_category_details_page.dart';

class ServiceCategoryListPage extends StatefulWidget {
  const ServiceCategoryListPage({super.key});

  @override
  State<ServiceCategoryListPage> createState() =>
      _ServiceCategoryListPageState();
}

class _ServiceCategoryListPageState extends State<ServiceCategoryListPage> {
  List<ServiceCategory> categories = [];
  bool loading = true;

  // Use the same Slate/Charcoal palette as the Dashboard
  final Color primarySlate = const Color(0xFF2D3436);
  final String baseUrl = "http://10.0.2.2:5240";

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future loadCategories() async {
    try {
      categories = await ServiceCategoryApi.getAllCategories();
    } catch (e) {
      debugPrint("Error loading categories: $e");
    }
    if (mounted) {
      setState(() => loading = false);
    }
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
          "Service Categories",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              setState(() => loading = true);
              loadCategories();
            },
          )
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: primarySlate,
        elevation: 4,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ServiceCategoryInsertPage()),
          );
          loadCategories();
        },
      ),
      body: loading
          ? Center(child: CircularProgressIndicator(color: primarySlate, strokeWidth: 2))
          : categories.isEmpty
          ? _buildEmptyState()
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          return _buildCategoryCard(categories[index]);
        },
      ),
    );
  }

  Widget _buildCategoryCard(ServiceCategory cat) {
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
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ServiceCategoryDetailsPage(category: cat),
              ),
            );
            loadCategories();
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // --- Category Image Container ---
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: _getCategoryImage(cat.categoryImage),
                  ),
                ),
                const SizedBox(width: 16),
                // --- Category Name ---
                Expanded(
                  child: Text(
                    cat.categoryName ?? "Unnamed Category",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: primarySlate,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.grey.shade400),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _getCategoryImage(String? img) {
    if (img == null || img.isEmpty) {
      return Icon(Icons.category_outlined, color: Colors.grey.shade400);
    }
    return Image.network(
      "$baseUrl/servicecategory/$img",
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          Icon(Icons.broken_image_outlined, color: Colors.red.shade200),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.category_outlined, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "No categories available",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
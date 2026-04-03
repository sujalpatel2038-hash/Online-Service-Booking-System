import 'package:flutter/material.dart';
import '../../services/service_category_api.dart';
import '../../model/service_category/service_category_model.dart';
import 'service_category_update_page.dart';

class ServiceCategoryDetailsPage extends StatelessWidget {
  final ServiceCategory category;

  const ServiceCategoryDetailsPage({super.key, required this.category});

  // Base URL for your images
  static const String baseUrl = "http://10.0.2.2:5240/servicecategory/";

  Future<void> _confirmDelete(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Category?", style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text("This will permanently remove this category. This action cannot be undone."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              await ServiceCategoryApi.deleteCategory(category.categoryId!);
              if (context.mounted) {
                Navigator.pop(context); // Close Dialog
                Navigator.pop(context); // Return to List
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Category Deleted Successfully")),
                );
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
    const Color primarySlate = Color(0xFF2D3436);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: primarySlate,
        centerTitle: true,
        title: const Text(
          "Category Overview",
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
              padding: const EdgeInsets.only(bottom: 40, top: 10),
              child: Column(
                children: [
                  // --- Image Container ---
                  Container(
                    width: 140,
                    height: 140,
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
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(70),
                      child: (category.categoryImage != null && category.categoryImage!.isNotEmpty)
                          ? Image.network(
                        "$baseUrl${category.categoryImage}",
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image_outlined, size: 60, color: Colors.grey),
                      )
                          : Icon(Icons.image_outlined, size: 60, color: Colors.grey.shade400),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    category.categoryName ?? "Unnamed Category",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: primarySlate,
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: (category.status?.toLowerCase() == "active")
                          ? Colors.green.withOpacity(0.1)
                          : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      category.status?.toUpperCase() ?? "UNKNOWN",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                        color: (category.status?.toLowerCase() == "active")
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 60), // Space before actions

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
                      label: "Edit Category",
                      icon: Icons.edit_note_rounded,
                      color: primarySlate,
                      textColor: Colors.white,
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ServiceCategoryUpdatePage(category: category),
                          ),
                        );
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
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: textColor, size: 20),
            const SizedBox(width: 10),
            Text(
              label,
              style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 16
              ),
            ),
          ],
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../model/service_category/service_category_model.dart';
import '../../services/service_category_api.dart';
import 'customer_service_list_page.dart';

class CustomerServiceCategoryListPage extends StatefulWidget {
  final int customerId; // Add customerId

  const CustomerServiceCategoryListPage({super.key, required this.customerId});

  @override
  State<CustomerServiceCategoryListPage> createState() =>
      _CustomerServiceCategoryListPageState();
}

class _CustomerServiceCategoryListPageState
    extends State<CustomerServiceCategoryListPage> {
  List<ServiceCategory> categories = [];
  List<ServiceCategory> filteredCategories = [];
  bool loading = true;
  final TextEditingController searchController = TextEditingController();

  final String baseUrl = "http://10.0.2.2:5240"; // API host

  @override
  void initState() {
    super.initState();
    loadCategories();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  Future loadCategories() async {
    setState(() => loading = true);
    try {
      categories = await ServiceCategoryApi.getAllCategories();
      filteredCategories = List.from(categories);
    } catch (e) {
      debugPrint("Error loading categories: $e");
    }
    setState(() => loading = false);
  }

  void _onSearchChanged() {
    String query = searchController.text.toLowerCase();
    setState(() {
      if (query.isEmpty) {
        filteredCategories = List.from(categories);
      } else {
        filteredCategories = categories
            .where((c) => c.categoryName!.toLowerCase().contains(query))
            .toList();
      }
    });
  }

  Widget categoryImage(String? img) {
    if (img == null || img.isEmpty) {
      return const Icon(Icons.image, size: 50);
    }

    return Image.network(
      "$baseUrl/servicecategory/$img",
      width: 50,
      height: 50,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.broken_image, size: 50);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Service Category"),
        backgroundColor: Colors.blueAccent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: TextField(
              controller: searchController,
              decoration: InputDecoration(
                hintText: "Search category...",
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
          : filteredCategories.isEmpty
          ? const Center(child: Text("No categories found"))
          : RefreshIndicator(
        onRefresh: loadCategories,
        child: ListView.builder(
          itemCount: filteredCategories.length,
          itemBuilder: (context, index) {
            var cat = filteredCategories[index];
            return Card(
              margin: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 6),
              child: ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: categoryImage(cat.categoryImage),
                ),
                title: Text(
                  cat.categoryName ?? "",
                  style:
                  const TextStyle(fontWeight: FontWeight.bold),
                ),
                onTap: () async {
                  // Navigate to services page and pass customerId
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CustomerServiceListPage(
                        categoryId: cat.categoryId!,
                        categoryName: cat.categoryName!,
                        customerId: widget.customerId, // pass it
                      ),
                    ),
                  );
                  loadCategories(); // auto-refresh when back
                },
              ),
            );
          },
        ),
      ),
    );
  }
}
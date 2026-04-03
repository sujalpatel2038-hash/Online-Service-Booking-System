import 'package:flutter/material.dart';
import '../../services/admin_api.dart';
import '../../utils_helper/toast_helper.dart';
import '../admin/admin_login_page.dart';
import '../service/service_list_page.dart';
import '../service_category/service_category_list_page.dart';
import '../worker/worker_list_page.dart';
import '../customer/customer_list_page.dart';

class AdminDashboard extends StatefulWidget {
  final int userId;
  final String email;
  final String name;
  final String profile;

  const AdminDashboard({
    super.key,
    required this.userId,
    required this.email,
    required this.name,
    required this.profile,
  });

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  // Brand Colors
  final Color primaryDark = const Color(0xFF1A237E);
  final Color accentColor = const Color(0xFF3949AB);
  final Color backgroundColor = const Color(0xFFF8F9FE);

  void logout() async {
    try {
      await AdminApi().logout(userId: widget.userId);
      if (!mounted) return;
      ToastHelper.showSuccess("Logged out successfully");
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const AdminLoginPage()),
            (route) => false,
      );
    } catch (_) {
      if (!mounted) return;
      ToastHelper.showError("Server error. Logging out...");
    }
  }

  Widget _drawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Icon(icon, color: primaryDark.withOpacity(0.8), size: 22),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Colors.black87,
        ),
      ),
      onTap: onTap,
    );
  }

  Widget _buildAdminDrawer() {
    const String baseUrl = "http://10.0.2.2:5240";

    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.only(top: 60, bottom: 20, left: 20, right: 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [primaryDark, accentColor],
              ),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  backgroundImage: (widget.profile.isNotEmpty)
                      ? NetworkImage("$baseUrl${widget.profile}")
                      : null,
                  child: (widget.profile.isEmpty)
                      ? const Icon(Icons.person, color: Colors.white, size: 30)
                      : null,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.email,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _drawerItem(Icons.analytics_outlined, "Global Analytics", () {}),
          _drawerItem(Icons.people_outline, "User Management", () {
            Navigator.pop(context);
            Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminUserList()));
          }),
          _drawerItem(Icons.category_outlined, "Service Categories", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ServiceCategoryListPage()));
          }),
          _drawerItem(Icons.settings_suggest_outlined, "Service Management", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const ServiceListPage()));
          }),
          _drawerItem(Icons.engineering_outlined, "Worker Management", () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const WorkerListPage()));
          }),
          const Spacer(),
          const Divider(indent: 20, endIndent: 20),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
            onTap: logout,
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 15,
            offset: const Offset(0, 8),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        centerTitle: true,
        title: const Text(
          "Admin Console",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      drawer: _buildAdminDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Dashboard Overview",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.9,
              children: [
                _buildStatCard("Total Users", "1,200", Icons.people_rounded, Colors.blue),
                _buildStatCard("Services", "45", Icons.handyman_rounded, Colors.orange),
                _buildStatCard("Revenue", "\$12k", Icons.payments_rounded, Colors.green),
                _buildStatCard("Pending", "18", Icons.hourglass_empty_rounded, Colors.redAccent),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
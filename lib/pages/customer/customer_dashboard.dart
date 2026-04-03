import 'package:flutter/material.dart';
import '../customer/customer_login_page.dart';
import '../customer/customer_service_category_list_page.dart';
import '../booking/my_bookings_page.dart';

class CustomerDashboard extends StatelessWidget {

  final int customerId;
  final String name;
  final String email;
  final String profile;

  const CustomerDashboard({
    super.key,
    required this.customerId,
    required this.name,
    required this.email,
    required this.profile,
  });

  @override
  Widget build(BuildContext context) {

    const String baseUrl = "http://10.0.2.2:5240";

    return Scaffold(

      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text("Customer Dashboard"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      /// Drawer
      drawer: Drawer(
        child: Column(
          children: [

            /// PROFILE HEADER
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.blueAccent,
              ),

              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                backgroundImage: profile.isNotEmpty
                    ? NetworkImage("$baseUrl$profile")
                    : null,
                child: profile.isEmpty
                    ? const Icon(
                  Icons.person,
                  size: 40,
                  color: Colors.blueAccent,
                )
                    : null,
              ),

              accountName: Text(
                name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.white,
                ),
              ),

              accountEmail: Text(
                email,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white70,
                ),
              ),
            ), // ✅ VERY IMPORTANT (YOU MISSED THIS)

            /// BOOK SERVICE
            ListTile(
              leading: const Icon(Icons.add_box_outlined),
              title: const Text("Book a Service"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CustomerServiceCategoryListPage(
                      customerId: customerId,
                    ),
                  ),
                );
              },
            ),

            /// HOME
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text("Home"),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            /// MY BOOKINGS
            ListTile(
              leading: const Icon(Icons.history),
              title: const Text("My Bookings"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyBookingsPage(
                      customerId: customerId,
                    ),
                  ),
                );
              },
            ),

            /// SETTINGS
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text("Settings"),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            const Spacer(),
            const Divider(),

            /// LOGOUT
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.redAccent),
              title: const Text(
                "Logout",
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                ),
              ),
              onTap: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CustomerLoginPage(),
                  ),
                      (route) => false,
                );
              },
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),

      /// DASHBOARD BODY
      body: SingleChildScrollView(

        padding: const EdgeInsets.all(16),

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            /// Welcome Text
            Text(
              "Welcome back, $name 👋",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 25),

            /// Statistics Grid
            GridView.count(

              shrinkWrap: true,

              physics: const NeverScrollableScrollPhysics(),

              crossAxisCount: 2,

              crossAxisSpacing: 16,

              mainAxisSpacing: 16,

              children: [

                _buildStatCard(
                  "Active Bookings",
                  "3",
                  Icons.calendar_today,
                  Colors.blue,
                ),

                _buildStatCard(
                  "Total Spent",
                  "₹450",
                  Icons.currency_rupee,
                  Colors.green,
                ),

                _buildStatCard(
                  "Completed Jobs",
                  "5",
                  Icons.check_circle,
                  Colors.orange,
                ),

                _buildStatCard(
                  "Cancelled",
                  "1",
                  Icons.cancel,
                  Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Stat Card Widget
  static Widget _buildStatCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {

    return Card(

      elevation: 4,

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Icon(icon, color: color, size: 30),

            const SizedBox(height: 10),

            Text(
              title,
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 6),

            Text(

              value,

              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
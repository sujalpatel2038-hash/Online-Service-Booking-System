import 'package:flutter/material.dart';
import '../../services/booking_api.dart';
import '../../model/worker_dashboard_model.dart';
import 'my_job_page.dart';
import '../worker/worker_login_page.dart';

class WorkerDashboard extends StatefulWidget {

  final int workerId;
  final String name;
  final String email;
  final String profile;

  const WorkerDashboard({
    super.key,
    required this.workerId,
    required this.name,
    required this.email,
    required this.profile,
  });

  @override
  State<WorkerDashboard> createState() => _WorkerDashboardState();
}

class _WorkerDashboardState extends State<WorkerDashboard> {

  WorkerDashboardModel? dashboard;
  bool isLoading = true;

  final String imageBase = "http://10.0.2.2:5240/";

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  Future<void> loadDashboard() async {

    final result = await BookingApi.getDashboard(widget.workerId);

    if (!mounted) return;

    setState(() {
      dashboard = result;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    final profileUrl = "$imageBase${widget.profile}";

    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (dashboard == null) {
      return const Scaffold(
        body: Center(child: Text("No dashboard data found")),
      );
    }

    return Scaffold(

      appBar: AppBar(
        title: const Text('Worker Dashboard'),
        backgroundColor: Colors.orangeAccent,
      ),

      drawer: _buildDrawer(context, profileUrl),

      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              const Text(
                "Welcome Back 👋",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 5),

              Text(
                widget.name,
                style: const TextStyle(fontSize: 18, color: Colors.grey),
              ),

              const SizedBox(height: 20),

              Row(
                children: [

                  Expanded(
                    child: dashboardCard(
                      "Today's Jobs",
                      dashboard!.todayJobs.toString(),
                      Icons.work,
                      Colors.orange,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: dashboardCard(
                      "Completed",
                      dashboard!.completedJobs.toString(),
                      Icons.check_circle,
                      Colors.green,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [

                  Expanded(
                    child: dashboardCard(
                      "Pending",
                      dashboard!.pendingJobs.toString(),
                      Icons.pending,
                      Colors.blue,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: dashboardCard(
                      "Rating",
                      "4.8 ⭐",
                      Icons.star,
                      Colors.amber,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 25),

              const Text(
                "Today's Schedule",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: ListView.builder(
                  itemCount: dashboard!.jobs.length,
                  itemBuilder: (context, index) {

                    final job = dashboard!.jobs[index];

                    return Card(
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(vertical: 6),

                      child: ListTile(

                        leading: CircleAvatar(
                          radius: 25,
                          backgroundColor: Colors.grey.shade200,
                          backgroundImage: job.serviceImage.isNotEmpty
                              ? NetworkImage("$imageBase${job.serviceImage}")
                              : null,
                          child: job.serviceImage.isEmpty
                              ? const Icon(Icons.cleaning_services)
                              : null,
                        ),

                        title: Text(
                          job.serviceName.isNotEmpty
                              ? job.serviceName
                              : "Service",
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),

                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            Text(job.customerName),

                            Text(
                              job.fullAddress,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),

                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [

                            Text(job.timeSlot),

                            const SizedBox(height: 4),

                            Text(
                              job.status,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: job.status == "Completed"
                                    ? Colors.green
                                    : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer(BuildContext context, String imageUrl) {

    return Drawer(
      child: Column(
        children: [

          UserAccountsDrawerHeader(
            decoration: const BoxDecoration(color: Colors.orangeAccent),
            accountName: Text(widget.name),
            accountEmail: Text(widget.email),

            currentAccountPicture: CircleAvatar(
              backgroundImage:
              widget.profile.isNotEmpty ? NetworkImage(imageUrl) : null,
              child: widget.profile.isEmpty
                  ? const Icon(Icons.engineering)
                  : null,
            ),
          ),

          ListTile(
            leading: const Icon(Icons.home),
            title: const Text("Home"),
            onTap: () => Navigator.pop(context),
          ),

          ListTile(
            leading: const Icon(Icons.work),
            title: const Text("My Jobs"),
            onTap: () async {

              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      MyJobsPage(workerId: widget.workerId),
                ),
              );

              loadDashboard();
            },
          ),

          const Spacer(),

          const Divider(),

          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text(
              "Logout",
              style: TextStyle(color: Colors.red),
            ),
            onTap: () {

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (_) => const WorkerLoginPage()),
                    (route) => false,
              );
            },
          ),

          const SizedBox(height: 20)
        ],
      ),
    );
  }
}

Widget dashboardCard(
    String title,
    String value,
    IconData icon,
    Color color,
    ) {

  return Card(
    elevation: 3,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [

          Icon(icon, size: 35, color: color),

          const SizedBox(height: 10),

          Text(
            value,
            style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 5),

          Text(
            title,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    ),
  );
}
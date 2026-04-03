import 'package:flutter/material.dart';
import '../../model/worker_model.dart';
import '../../services/worker_api.dart';
import 'worker_detail_page.dart';
import 'worker_insert_page.dart';

class WorkerListPage extends StatefulWidget {
  const WorkerListPage({super.key});

  @override
  State<WorkerListPage> createState() => _WorkerListPageState();
}

class _WorkerListPageState extends State<WorkerListPage> {
  List<Worker> workers = [];
  bool isLoading = true;

  // Modern Slate Palette & Base URL
  final Color primarySlate = const Color(0xFF2D3436);
  final String baseUrl = "http://10.0.2.2:5240";

  @override
  void initState() {
    super.initState();
    loadWorkers();
  }

  /// Load workers from API
  Future<void> loadWorkers() async {
    if (!mounted) return;
    setState(() => isLoading = true);
    try {
      final data = await WorkerApi.getAllWorkers();
      setState(() {
        workers = data;
      });
    } catch (e) {
      debugPrint("Worker load error: $e");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA), // Soft modern background
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: primarySlate,
        centerTitle: true,
        title: const Text(
          "Service Professionals",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: loadWorkers,
          )
        ],
      ),

      /// ➕ Add Worker (Consistent Style)
      floatingActionButton: FloatingActionButton(
        backgroundColor: primarySlate,
        elevation: 4,
        child: const Icon(Icons.add_rounded, color: Colors.white, size: 30),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const InsertWorkerPage()),
          );
          loadWorkers();
        },
      ),

      body: isLoading
          ? Center(child: CircularProgressIndicator(color: primarySlate, strokeWidth: 2))
          : RefreshIndicator(
        color: primarySlate,
        onRefresh: loadWorkers,
        child: workers.isEmpty
            ? _buildEmptyState()
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: workers.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildWorkerCard(workers[index]);
          },
        ),
      ),
    );
  }

  Widget _buildWorkerCard(Worker worker) {
    final bool hasProfile = worker.userProfile != null && worker.userProfile!.isNotEmpty;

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
              MaterialPageRoute(builder: (_) => WorkerDetailPage(worker: worker)),
            );
            loadWorkers();
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // --- 👤 Profile Image Container ---
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade100, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 30,
                    backgroundColor: const Color(0xFFF8F9FA),
                    backgroundImage: hasProfile ? NetworkImage("$baseUrl${worker.userProfile}") : null,
                    onBackgroundImageError: hasProfile ? (_, __) => debugPrint("Profile load error") : null,
                    child: !hasProfile ? Icon(Icons.person_rounded, color: Colors.grey.shade400, size: 30) : null,
                  ),
                ),

                const SizedBox(width: 16),

                // --- 📄 Worker Info ---
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        worker.userName ?? "Unknown Worker",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: primarySlate,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.work_outline_rounded, size: 14, color: Colors.grey.shade500),
                          const SizedBox(width: 4),
                          Text(
                            worker.categoryName ?? "General Professional",
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                          ),
                        ],
                      ),
                      if (worker.city != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade400),
                              const SizedBox(width: 4),
                              Text(
                                worker.city!,
                                style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),

                // --- Arrow Indicator ---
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
          Icon(Icons.group_off_rounded, size: 80, color: Colors.grey.shade200),
          const SizedBox(height: 16),
          Text(
            "No Workers Found",
            style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/worker_model.dart';
import '../../models/booking_model.dart';
import '../../services/firestore_service.dart';
import '../../providers/auth_provider.dart';
import '../splash/splash_screen.dart';

class WorkerDashboardScreen extends StatefulWidget {
  const WorkerDashboardScreen({super.key});

  @override
  State<WorkerDashboardScreen> createState() => _WorkerDashboardScreenState();
}

class _WorkerDashboardScreenState extends State<WorkerDashboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirestoreService _firestoreService = FirestoreService();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final uid = authProvider.firebaseUser?.uid ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();
              if (!mounted) return;
              Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const SplashScreen()), (route) => false);
            },
          ),
        ],
      ),
      body: FutureBuilder<WorkerModel?>(
        future: _firestoreService.getWorkerById(uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data == null) return const Center(child: Text('Worker profile not found'));

          final worker = snapshot.data!;
          return Column(
            children: [
              _buildHeader(worker),
              _buildStatsRow(worker),
              TabBar(
                controller: _tabController,
                labelColor: const Color(0xFFFF6B35),
                unselectedLabelColor: Colors.grey,
                indicatorColor: const Color(0xFFFF6B35),
                tabs: const [
                  Tab(text: 'Pending'),
                  Tab(text: 'Active'),
                  Tab(text: 'Completed'),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBookingList(uid, 'pending'),
                    _buildBookingList(uid, 'confirmed'),
                    _buildBookingList(uid, 'completed'),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(WorkerModel worker) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(radius: 30, backgroundColor: const Color(0xFFFF6B35), child: Text(worker.fullName[0], style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold))),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(worker.fullName, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(worker.categoryName, style: const TextStyle(color: Colors.grey)),
                        Row(
                          children: List.generate(5, (index) => Icon(Icons.star, size: 16, color: index < worker.rating.floor() ? const Color(0xFFFF6B35) : Colors.grey[300])),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const Divider(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Available for work', style: TextStyle(fontWeight: FontWeight.w600)),
                  Switch(
                    value: worker.isAvailable,
                    activeColor: const Color(0xFFFF6B35),
                    onChanged: (val) async {
                      await _firestoreService.updateWorkerAvailability(worker.uid, val);
                      setState(() {});
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(WorkerModel worker) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _statBox('Total Jobs', '${worker.totalJobs}'),
          _statBox('Rating', worker.rating.toStringAsFixed(1)),
          _statBox('Reviews', '${worker.totalReviews}'),
        ],
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildBookingList(String workerId, String status) {
    return StreamBuilder<List<BookingModel>>(
      stream: _firestoreService.getWorkerBookings(workerId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        final bookings = snapshot.data?.where((b) => b.status == status).toList() ?? [];
        if (bookings.isEmpty) return Center(child: Text('No $status bookings', style: const TextStyle(color: Colors.grey)));

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: bookings.length,
          itemBuilder: (context, index) {
            final booking = bookings[index];
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(booking.customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('\$${booking.totalAmount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFFF6B35))),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(booking.jobDescription, style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text('${booking.scheduledDate} at ${booking.scheduledTime}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (status == 'pending') ...[
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => _firestoreService.updateBookingStatus(booking.id, 'cancelled'),
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red, side: const BorderSide(color: Colors.red)),
                              child: const Text('Decline'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _firestoreService.updateBookingStatus(booking.id, 'confirmed'),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              child: const Text('Accept'),
                            ),
                          ),
                        ],
                      ),
                    ] else if (status == 'confirmed') ...[
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _firestoreService.updateBookingStatus(booking.id, 'completed'),
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF6B35)),
                          child: const Text('Mark Complete'),
                        ),
                      ),
                    ] else if (status == 'completed') ...[
                      const Align(
                        alignment: Alignment.centerRight,
                        child: Text('Completed', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

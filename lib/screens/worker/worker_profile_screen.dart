import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/worker_model.dart';
import '../../models/review_model.dart';
import '../../services/firestore_service.dart';
import '../booking/booking_screen.dart';

class WorkerProfileScreen extends StatelessWidget {
  final WorkerModel worker;

  const WorkerProfileScreen({super.key, required this.worker});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildStatsRow(),
                  const SizedBox(height: 24),
                  _buildRateCard(),
                  const SizedBox(height: 24),
                  const Text('Skills & Tags', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildTags(),
                  const SizedBox(height: 24),
                  const Text('About', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  Text(worker.bio, style: const TextStyle(color: Colors.black87, height: 1.5)),
                  const SizedBox(height: 24),
                  const Text('Reviews', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _buildReviewsList(),
                  const SizedBox(height: 100), // Space for sticky bottom
                ],
              ),
            ),
          ),
        ],
      ),
      bottomSheet: _buildBottomSticky(context),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      backgroundColor: const Color(0xFFFF6B35),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFF6B35), Color(0xFFE85A2A)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Text(
                  worker.fullName.isNotEmpty ? worker.fullName[0].toUpperCase() : '?',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFFFF6B35)),
                ),
              ),
              const SizedBox(height: 12),
              Text(worker.fullName, style: GoogleFonts.poppins(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              Text('${worker.categoryIcon} ${worker.categoryName}', style: const TextStyle(color: Colors.white, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _statItem('⭐', '${worker.rating.toStringAsFixed(1)}', 'Rating'),
            _vDivider(),
            _statItem('💼', '${worker.totalJobs}', 'Jobs'),
            _vDivider(),
            _statItem('📝', '${worker.totalReviews}', 'Reviews'),
          ],
        ),
      ),
    );
  }

  Widget _vDivider() => Container(height: 30, width: 1, color: Colors.grey[300]);

  Widget _statItem(String emoji, String value, String label) {
    return Column(
      children: [
        Row(children: [Text(emoji), const SizedBox(width: 4), Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))]),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildRateCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: const Color(0xFFFF6B35).withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
      child: Center(
        child: Text(
          '\$${worker.hourlyRate.toStringAsFixed(2)} per hour',
          style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: worker.tags.map((tag) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFFFF6B35)),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(tag, style: const TextStyle(color: Color(0xFFFF6B35), fontSize: 12, fontWeight: FontWeight.w600)),
      )).toList(),
    );
  }

  Widget _buildReviewsList() {
    return StreamBuilder<List<ReviewModel>>(
      stream: FirestoreService().getWorkerReviews(worker.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const Text('No reviews yet', style: TextStyle(color: Colors.grey));

        return ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, __) => const Divider(),
          itemBuilder: (context, index) {
            final review = snapshot.data![index];
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: Colors.grey[200],
                child: Text(review.customerName[0]),
              ),
              title: Row(
                children: [
                  Text(review.customerName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const Spacer(),
                  ...List.generate(5, (i) => Icon(Icons.star, size: 12, color: i < review.rating ? const Color(0xFFFF6B35) : Colors.grey[300])),
                ],
              ),
              subtitle: Text(review.comment, style: const TextStyle(fontSize: 13)),
            );
          },
        );
      },
    );
  }

  Widget _buildBottomSticky(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: Row(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total Rate', style: TextStyle(color: Colors.grey, fontSize: 12)),
              Text('\$${worker.hourlyRate.toStringAsFixed(0)}/hr', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => BookingScreen(worker: worker))),
              child: const Text('Book Now'),
            ),
          ),
        ],
      ),
    );
  }
}

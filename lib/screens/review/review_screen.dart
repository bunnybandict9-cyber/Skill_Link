import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/worker_model.dart';
import '../../models/review_model.dart';
import '../../services/firestore_service.dart';
import '../../providers/auth_provider.dart';
import '../home/home_screen.dart';

class ReviewScreen extends StatefulWidget {
  final String bookingId;
  final WorkerModel worker;

  const ReviewScreen({
    super.key,
    required this.bookingId,
    required this.worker,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  int _rating = 0;
  final _commentController = TextEditingController();

  final List<String> _ratingLabels = [
    '',
    'Poor',
    'Fair',
    'Good',
    'Very Good',
    'Excellent'
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitReview() async {
    if (_rating == 0) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final review = ReviewModel(
      id: '',
      workerId: widget.worker.uid,
      customerId: authProvider.firebaseUser?.uid ?? '',
      customerName: authProvider.userModel?.fullName ?? 'Anonymous',
      rating: _rating.toDouble(),
      comment: _commentController.text.trim(),
    );

    await FirestoreService().saveReview(review);

    // Calculate new average rating
    double newAvg = (widget.worker.rating * widget.worker.totalReviews + _rating) / (widget.worker.totalReviews + 1);
    await FirestoreService().updateWorkerRating(widget.worker.uid, newAvg, widget.worker.totalReviews + 1);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Thank you for your review!')));
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const HomeScreen()), (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rate Service'), automaticallyImplyLeading: false),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const CircleAvatar(radius: 40, backgroundColor: Colors.green, child: Icon(Icons.check, color: Colors.white, size: 50)),
            const SizedBox(height: 16),
            const Text('Job Complete!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text('Payment released to ${widget.worker.fullName}', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 32),
            _buildWorkerMiniCard(),
            const SizedBox(height: 40),
            const Text('How was your experience?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            _buildStarRating(),
            const SizedBox(height: 8),
            Text(_ratingLabels[_rating], style: const TextStyle(color: Color(0xFFFF6B35), fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 32),
            TextField(
              controller: _commentController,
              maxLines: 4,
              decoration: const InputDecoration(hintText: 'Add a comment (optional)', alignLabelWithHint: true),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _rating > 0 ? _submitReview : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _rating > 0 ? const Color(0xFFFF6B35) : Colors.grey,
                ),
                child: const Text('Submit Review'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkerMiniCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: Colors.grey[200]!), borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          CircleAvatar(backgroundColor: const Color(0xFFFF6B35), child: Text(widget.worker.fullName[0], style: const TextStyle(color: Colors.white))),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.worker.fullName, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(widget.worker.categoryName, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStarRating() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        int starValue = index + 1;
        return IconButton(
          iconSize: 48,
          icon: Icon(
            starValue <= _rating ? Icons.star : Icons.star_border,
            color: starValue <= _rating ? const Color(0xFFFF6B35) : Colors.grey[300],
          ),
          onPressed: () => setState(() => _rating = starValue),
        );
      }),
    );
  }
}

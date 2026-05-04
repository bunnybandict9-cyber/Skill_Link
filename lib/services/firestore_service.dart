import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/worker_model.dart';
import '../models/user_model.dart';
import '../models/booking_model.dart';
import '../models/review_model.dart';

class FirestoreService {
    final FirebaseFirestore _db = FirebaseFirestore.instance;

    // Save user
    Future<void> saveUser(UserModel user) async {
        await _db.collection('users').doc(user.uid).set(user.toMap());
    }

    // Get user
    Future<UserModel?> getUser(String uid) async {
        final doc = await _db.collection('users').doc(uid).get();
        if (doc.exists) return UserModel.fromMap(doc.data()!, uid);
        return null;
    }

    // Save worker
    Future<void> saveWorker(WorkerModel worker) async {
        await _db.collection('workers').doc(worker.uid).set(worker.toMap());
    }

    // Get top rated workers (Workers of the Week)
    Stream<List<WorkerModel>> getTopRatedWorkers() {
        return _db
            .collection('workers')
            .where('isAvailable', isEqualTo: true)
        .where('rating', isGreaterThanOrEqualTo: 4.0)
        .orderBy('rating', descending: true)
        .limit(10)
            .snapshots()
            .map((snap) => snap.docs
                .map((d) => WorkerModel.fromMap(d.data(), d.id))
        .toList());
    }

    // Get all available workers
    Stream<List<WorkerModel>> getAvailableWorkers() {
        return _db
            .collection('workers')
            .where('isAvailable', isEqualTo: true)
        .limit(20)
            .snapshots()
            .map((snap) => snap.docs
                .map((d) => WorkerModel.fromMap(d.data(), d.id))
        .toList());
    }

    // Get workers by category
    Stream<List<WorkerModel>> getWorkersByCategory(String category) {
        return _db
            .collection('workers')
            .where('category', isEqualTo: category)
            .where('isAvailable', isEqualTo: true)
        .orderBy('rating', descending: true)
        .snapshots()
            .map((snap) => snap.docs
                .map((d) => WorkerModel.fromMap(d.data(), d.id))
        .toList());
    }

    // Get single worker
    Future<WorkerModel?> getWorkerById(String workerId) async {
        final doc = await _db.collection('workers').doc(workerId).get();
        if (doc.exists) return WorkerModel.fromMap(doc.data()!, doc.id);
        return null;
    }

    // Save booking
    Future<String> saveBooking(BookingModel booking) async {
        final ref = await _db.collection('bookings').add(booking.toMap());
        return ref.id;
    }

    // Get customer bookings
    Stream<List<BookingModel>> getCustomerBookings(String customerId) {
        return _db
            .collection('bookings')
            .where('customerId', isEqualTo: customerId)
            .orderBy('createdAt', descending: true)
        .snapshots()
            .map((snap) => snap.docs
                .map((d) => BookingModel.fromMap(d.data(), d.id))
        .toList());
    }

    // Get worker bookings
    Stream<List<BookingModel>> getWorkerBookings(String workerId) {
        return _db
            .collection('bookings')
            .where('workerId', isEqualTo: workerId)
            .orderBy('createdAt', descending: true)
        .snapshots()
            .map((snap) => snap.docs
                .map((d) => BookingModel.fromMap(d.data(), d.id))
        .toList());
    }

    // Update booking status
    Future<void> updateBookingStatus(String bookingId, String status) async {
        await _db.collection('bookings').doc(bookingId).update({'status': status});
    }

    // Save review
    Future<void> saveReview(ReviewModel review) async {
        await _db.collection('reviews').add(review.toMap());
    }

    // Get worker reviews
    Stream<List<ReviewModel>> getWorkerReviews(String workerId) {
        return _db
            .collection('reviews')
            .where('workerId', isEqualTo: workerId)
            .orderBy('createdAt', descending: true)
        .limit(10)
            .snapshots()
            .map((snap) => snap.docs
                .map((d) => ReviewModel.fromMap(d.data(), d.id))
        .toList());
    }

    // Update worker rating
    Future<void> updateWorkerRating(String workerId, double newRating, int newTotal) async {
        await _db.collection('workers').doc(workerId).update({
            'rating': newRating,
            'totalReviews': newTotal,
        });
    }

    // Update worker availability
    Future<void> updateWorkerAvailability(String workerId, bool isAvailable) async {
        await _db.collection('workers').doc(workerId).update({
            'isAvailable': isAvailable,
        });
    }

    // Search workers
    Future<List<WorkerModel>> searchWorkers(String query) async {
        final snap = await _db.collection('workers').get();
        final all = snap.docs.map((d) => WorkerModel.fromMap(d.data(), d.id)).toList();
        return all.where((w) =>
        w.fullName.toLowerCase().contains(query.toLowerCase()) ||
                w.categoryName.toLowerCase().contains(query.toLowerCase()) ||
                w.tags.any((t) => t.toLowerCase().contains(query.toLowerCase()))
        ).toList();
    }
}
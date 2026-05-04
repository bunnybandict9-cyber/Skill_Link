class ReviewModel {
    final String id;
    final String workerId;
    final String customerId;
    final String customerName;
    final double rating;
    final String comment;

    ReviewModel({
        required this.id,
        required this.workerId,
        required this.customerId,
        required this.customerName,
        required this.rating,
        required this.comment,
    });

    factory ReviewModel.fromMap(Map<String, dynamic> map, String id) {
        return ReviewModel(
            id: id,
            workerId: map['workerId'] ?? '',
        customerId: map['customerId'] ?? '',
        customerName: map['customerName'] ?? '',
        rating: (map['rating'] ?? 0).toDouble(),
        comment: map['comment'] ?? '',
        );
    }

    Map<String, dynamic> toMap() {
        return {
            'workerId': workerId,
            'customerId': customerId,
            'customerName': customerName,
            'rating': rating,
            'comment': comment,
            'createdAt': DateTime.now().millisecondsSinceEpoch,
        };
    }
}
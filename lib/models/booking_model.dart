class BookingModel {
    final String id;
    final String customerId;
    final String customerName;
    final String workerId;
    final String workerName;
    final String category;
    final String scheduledDate;
    final String scheduledTime;
    final String jobDescription;
    final String address;
    final String status;
    final double totalAmount;
    final String paymentStatus;

    BookingModel({
        required this.id,
        required this.customerId,
        required this.customerName,
        required this.workerId,
        required this.workerName,
        required this.category,
        required this.scheduledDate,
        required this.scheduledTime,
        required this.jobDescription,
        required this.address,
        required this.status,
        required this.totalAmount,
        required this.paymentStatus,
    });

    factory BookingModel.fromMap(Map<String, dynamic> map, String id) {
        return BookingModel(
            id: id,
            customerId: map['customerId'] ?? '',
        customerName: map['customerName'] ?? '',
        workerId: map['workerId'] ?? '',
        workerName: map['workerName'] ?? '',
        category: map['category'] ?? '',
        scheduledDate: map['scheduledDate'] ?? '',
        scheduledTime: map['scheduledTime'] ?? '',
        jobDescription: map['jobDescription'] ?? '',
        address: map['address'] ?? '',
        status: map['status'] ?? 'pending',
        totalAmount: (map['totalAmount'] ?? 0).toDouble(),
        paymentStatus: map['paymentStatus'] ?? 'pending',
        );
    }

    Map<String, dynamic> toMap() {
        return {
            'customerId': customerId,
            'customerName': customerName,
            'workerId': workerId,
            'workerName': workerName,
            'category': category,
            'scheduledDate': scheduledDate,
            'scheduledTime': scheduledTime,
            'jobDescription': jobDescription,
            'address': address,
            'status': status,
            'totalAmount': totalAmount,
            'paymentStatus': paymentStatus,
            'createdAt': DateTime.now().millisecondsSinceEpoch,
        };
    }
}
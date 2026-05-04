import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/worker_model.dart';
import '../../models/booking_model.dart';
import '../../services/firestore_service.dart';
import '../../providers/auth_provider.dart';
import '../payment/payment_screen.dart';

class BookingScreen extends StatefulWidget {
  final WorkerModel worker;

  const BookingScreen({super.key, required this.worker});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime? _selectedDate;
  String? _selectedTime;
  final _descriptionController = TextEditingController();
  final _addressController = TextEditingController();
  final List<DateTime> _dates = List.generate(7, (i) => DateTime.now().add(Duration(days: i)));
  final List<String> _times = ["8:00 AM", "9:00 AM", "10:00 AM", "11:00 AM", "12:00 PM", "1:00 PM", "2:00 PM", "3:00 PM", "4:00 PM", "5:00 PM"];

  @override
  void dispose() {
    _descriptionController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _handleConfirm() async {
    if (_selectedDate == null || _selectedTime == null || _descriptionController.text.isEmpty || _addressController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final booking = BookingModel(
      id: '', // Will be set by Firestore
      workerId: widget.worker.uid,
      workerName: widget.worker.fullName,
      customerId: authProvider.firebaseUser?.uid ?? '',
      customerName: authProvider.userModel?.fullName ?? 'Anonymous',
      category: widget.worker.category,
      scheduledDate: DateFormat('EEE, MMM d').format(_selectedDate!),
      scheduledTime: _selectedTime!,
      status: 'pending',
      totalAmount: widget.worker.hourlyRate + 5.0,
      jobDescription: _descriptionController.text.trim(),
      address: _addressController.text.trim(),
      paymentStatus: 'pending',
    );

    String bookingId = await FirestoreService().saveBooking(booking);
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentScreen(
      bookingId: bookingId,
      amount: booking.totalAmount,
      workerName: booking.workerName,
    )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Schedule Booking', style: TextStyle(fontSize: 16)),
            Text('Booking with Worker', style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _buildDatePicker(),
            const SizedBox(height: 24),
            const Text('Select Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            _buildTimePicker(),
            const SizedBox(height: 24),
            const Text('Job Description', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            TextField(controller: _descriptionController, maxLines: 3, decoration: const InputDecoration(hintText: 'What needs to be done?')),
            const SizedBox(height: 20),
            const Text('Work Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            TextField(controller: _addressController, decoration: const InputDecoration(hintText: 'Enter complete address', prefixIcon: Icon(Icons.location_on_outlined))),
            const SizedBox(height: 24),
            _buildPriceSummary(),
            const SizedBox(height: 100),
          ],
        ),
      ),
      bottomSheet: _buildBottomBar(),
    );
  }

  Widget _buildDatePicker() {
    return SizedBox(
      height: 80,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _dates.length,
        itemBuilder: (context, index) {
          final date = _dates[index];
          final isSelected = _selectedDate != null && DateUtils.isSameDay(_selectedDate, date);
          return GestureDetector(
            onTap: () => setState(() => _selectedDate = date),
            child: Container(
              width: 65,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFF6B35) : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(DateFormat('EEE').format(date), style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 12)),
                  Text(DateFormat('d').format(date), style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimePicker() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 2.5, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemCount: _times.length,
      itemBuilder: (context, index) {
        final time = _times[index];
        final isSelected = _selectedTime == time;
        return InkWell(
          onTap: () => setState(() => _selectedTime = time),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFFF6B35) : Colors.white,
              border: Border.all(color: isSelected ? const Color(0xFFFF6B35) : Colors.grey[300]!),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Text(time, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          ),
        );
      },
    );
  }

  Widget _buildPriceSummary() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _priceRow('Worker Rate', '\$${widget.worker.hourlyRate.toStringAsFixed(2)}/hr'),
            const SizedBox(height: 8),
            _priceRow('Platform Fee', '\$5.00'),
            const Divider(height: 24),
            _priceRow('Total', '\$${(widget.worker.hourlyRate + 5).toStringAsFixed(2)}', isBold: true),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: isBold ? Colors.black : Colors.grey[600], fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(value, style: TextStyle(color: isBold ? const Color(0xFFFF6B35) : Colors.black, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))]),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(onPressed: _handleConfirm, child: const Text('Confirm & Pay')),
      ),
    );
  }
}

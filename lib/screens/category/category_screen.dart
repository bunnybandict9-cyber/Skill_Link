import 'package:flutter/material.dart';
import '../../services/firestore_service.dart';
import '../../models/worker_model.dart';
import '../../widgets/worker_card.dart';
import '../worker/worker_profile_screen.dart';

class CategoryScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final String categoryIcon;

  const CategoryScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  String _activeFilter = 'All';
  final List<String> _filters = ['All', 'Top Rated', 'Lowest Price', 'Most Reviews'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.categoryIcon} ${widget.categoryName}'),
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(
            child: StreamBuilder<List<WorkerModel>>(
              stream: FirestoreService().getWorkersByCategory(widget.categoryId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                if (!snapshot.hasData || snapshot.data!.isEmpty) return _buildEmptyState();

                List<WorkerModel> workers = snapshot.data!;
                workers = _applyFilter(workers);

                if (workers.isEmpty) return _buildEmptyState();

                return ListView.builder(
                  padding: const EdgeInsets.only(top: 8, bottom: 20),
                  itemCount: workers.length,
                  itemBuilder: (context, index) => WorkerCard(
                    worker: workers[index],
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WorkerProfileScreen(worker: workers[index]))),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isActive = _activeFilter == filter;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(filter),
              selected: isActive,
              onSelected: (selected) => setState(() => _activeFilter = filter),
              selectedColor: const Color(0xFFFF6B35),
              checkmarkColor: Colors.white,
              labelStyle: TextStyle(color: isActive ? Colors.white : Colors.black),
              backgroundColor: Colors.grey[200],
            ),
          );
        },
      ),
    );
  }

  List<WorkerModel> _applyFilter(List<WorkerModel> workers) {
    List<WorkerModel> filtered = List.from(workers);
    switch (_activeFilter) {
      case 'Top Rated':
        filtered = filtered.where((w) => w.rating >= 4.5).toList();
        break;
      case 'Lowest Price':
        filtered.sort((a, b) => a.hourlyRate.compareTo(b.hourlyRate));
        break;
      case 'Most Reviews':
        filtered.sort((a, b) => b.totalReviews.compareTo(a.totalReviews));
        break;
    }
    return filtered;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(widget.categoryIcon, style: const TextStyle(fontSize: 60)),
          const SizedBox(height: 16),
          Text('No workers in ${widget.categoryName} yet', style: const TextStyle(color: Colors.grey, fontSize: 16)),
        ],
      ),
    );
  }
}

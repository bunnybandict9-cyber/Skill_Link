import 'package:flutter/material.dart';
import '../models/worker_model.dart';
import '../services/firestore_service.dart';

class WorkerProvider extends ChangeNotifier {
    final FirestoreService _service = FirestoreService();
    List<WorkerModel> _searchResults = [];
    bool _isSearching = false;

    List<WorkerModel> get searchResults => _searchResults;
    bool get isSearching => _isSearching;

    Future<void> searchWorkers(String query) async {
        if (query.isEmpty) {
            _searchResults = [];
            _isSearching = false;
            notifyListeners();
            return;
        }
        _isSearching = true;
        notifyListeners();
        _searchResults = await _service.searchWorkers(query);
        _isSearching = false;
        notifyListeners();
    }
}
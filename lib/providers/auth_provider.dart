import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/firestore_service.dart';
import '../models/user_model.dart';
import '../models/worker_model.dart';

class AuthProvider extends ChangeNotifier {
    final FirebaseAuth _auth = FirebaseAuth.instance;
    final FirestoreService _firestoreService = FirestoreService();

    User? _firebaseUser;
    UserModel? _userModel;
    bool _isLoading = false;
    String _errorMessage = '';

    User? get firebaseUser => _firebaseUser;
    UserModel? get userModel => _userModel;
    bool get isLoading => _isLoading;
    String get errorMessage => _errorMessage;
    bool get isLoggedIn => _firebaseUser != null;
    String get userType => _userModel?.userType ?? 'customer';

    AuthProvider() {
        _auth.authStateChanges().listen((user) async {
            _firebaseUser = user;
            if (user != null) {
                _userModel = await _firestoreService.getUser(user.uid);
            } else {
                _userModel = null;
            }
            notifyListeners();
        });
    }

    Future<bool> registerCustomer({
        required String fullName,
        required String email,
        required String phone,
        required String password,
    }) async {
        _isLoading = true;
        _errorMessage = '';
        notifyListeners();
        try {
            final cred = await _auth.createUserWithEmailAndPassword(
                email: email, password: password);
            final user = UserModel(
                    uid: cred.user!.uid,
            fullName: fullName,
            email: email,
            phone: phone,
            userType: 'customer',
            );
            await _firestoreService.saveUser(user);
            _userModel = user;
            _isLoading = false;
            notifyListeners();
            return true;
        } catch (e) {
            _isLoading = false;
            _errorMessage = e.toString().replaceAll('Exception: ', '');
            notifyListeners();
            return false;
        }
    }

    Future<bool> registerWorker({
        required String fullName,
        required String email,
        required String phone,
        required String password,
        required String category,
        required double hourlyRate,
        required String city,
        required String bio,
        required List<String> tags,
    }) async {
        _isLoading = true;
        _errorMessage = '';
        notifyListeners();
        try {
            final cred = await _auth.createUserWithEmailAndPassword(
                email: email, password: password);
            final user = UserModel(
                    uid: cred.user!.uid,
            fullName: fullName,
            email: email,
            phone: phone,
            userType: 'worker',
            );
            await _firestoreService.saveUser(user);
            final worker = WorkerModel(
                    uid: cred.user!.uid,
            fullName: fullName,
            category: category,
            bio: bio,
            hourlyRate: hourlyRate,
            rating: 0.0,
            totalReviews: 0,
            totalJobs: 0,
            isVerified: false,
            isAvailable: true,
            locationCity: city,
            tags: tags,
            badges: [],
            );
            await _firestoreService.saveWorker(worker);
            _userModel = user;
            _isLoading = false;
            notifyListeners();
            return true;
        } catch (e) {
            _isLoading = false;
            _errorMessage = e.toString().replaceAll('Exception: ', '');
            notifyListeners();
            return false;
        }
    }

    Future<bool> login(String email, String password) async {
        _isLoading = true;
        _errorMessage = '';
        notifyListeners();
        try {
            final cred = await _auth.signInWithEmailAndPassword(
                email: email, password: password);
            _userModel = await _firestoreService.getUser(cred.user!.uid);
            _isLoading = false;
            notifyListeners();
            return true;
        } catch (e) {
            _isLoading = false;
            _errorMessage = 'Invalid email or password. Please try again.';
            notifyListeners();
            return false;
        }
    }

    Future<void> logout() async {
        await _auth.signOut();
        _userModel = null;
        notifyListeners();
    }
}

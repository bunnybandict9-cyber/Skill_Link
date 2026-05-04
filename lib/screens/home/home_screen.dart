import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/worker_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/worker_model.dart';
import '../../models/booking_model.dart';
import '../../widgets/worker_card.dart';
import '../../widgets/category_card.dart';
import '../category/category_screen.dart';
import '../worker/worker_profile_screen.dart';
import '../splash/splash_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeTab(),
          _buildBookingsTab(),
          _buildProfileTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        selectedItemColor: const Color(0xFFFF6B35),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_month_outlined), activeIcon: Icon(Icons.calendar_month), label: 'Bookings'),
          BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  Widget _buildHomeTab() {
    final workerProvider = Provider.of<WorkerProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final firstName = authProvider.userModel?.fullName.split(' ').first ?? 'User';

    String greeting() {
      var hour = DateTime.now().hour;
      if (hour < 12) return 'Good Morning';
      if (hour < 17) return 'Good Afternoon';
      return 'Good Evening';
    }

    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(greeting(), style: TextStyle(color: Colors.grey[600], fontSize: 14)),
                      Text(firstName, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: const Color(0xFFFF6B35),
                    child: Text(firstName[0], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => workerProvider.searchWorkers(value),
                decoration: InputDecoration(
                  hintText: 'Search for plumbers, electricans...',
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: Colors.grey[200],
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                ),
              ),
            ),

            if (_searchController.text.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Search Results', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              if (workerProvider.isSearching)
                const Center(child: CircularProgressIndicator())
              else if (workerProvider.searchResults.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(20), child: Text('No workers found')))
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: workerProvider.searchResults.length,
                  itemBuilder: (context, index) => WorkerCard(
                    worker: workerProvider.searchResults[index],
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WorkerProfileScreen(worker: workerProvider.searchResults[index]))),
                  ),
                ),
            ] else ...[
              // Categories
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Text('Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _catCard("🔧", "Plumbing", "plumbing"),
                    _catCard("⚡", "Electrical", "electrical"),
                    _catCard("🧹", "Cleaning", "cleaning"),
                    _catCard("🔨", "Carpentry", "carpentry"),
                    _catCard("🎨", "Painting", "painting"),
                    _catCard("❄️", "HVAC", "hvac"),
                    _catCard("🌿", "Gardening", "gardening"),
                    _catCard("🪟", "Windows", "window_cleaning"),
                  ],
                ),
              ),

              // Top Rated
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 4),
                child: Text('Workers of the Week ⭐', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0),
                child: Text('Top rated this week', style: TextStyle(color: Colors.grey, fontSize: 13)),
              ),
              StreamBuilder<List<WorkerModel>>(
                stream: FirestoreService().getTopRatedWorkers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.isEmpty) return const Padding(padding: EdgeInsets.all(16), child: Text("No top rated workers yet"));
                  return SizedBox(
                    height: 160,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: snapshot.data!.length,
                      itemBuilder: (context, index) => WorkerCard(
                        worker: snapshot.data![index],
                        isHorizontal: true,
                        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WorkerProfileScreen(worker: snapshot.data![index]))),
                      ),
                    ),
                  );
                },
              ),

              // Available Now
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Text('Available Now', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              StreamBuilder<List<WorkerModel>>(
                stream: FirestoreService().getAvailableWorkers(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                  if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text("No workers available"));
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) => WorkerCard(
                      worker: snapshot.data![index],
                      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => WorkerProfileScreen(worker: snapshot.data![index]))),
                    ),
                  );
                },
              ),
            ],
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _catCard(String icon, String name, String id) {
    return CategoryCard(
      icon: icon,
      name: name,
      categoryId: id,
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryScreen(categoryId: id, categoryName: name, categoryIcon: icon))),
    );
  }

  Widget _buildBookingsTab() {
    final authProvider = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('My Bookings')),
      body: StreamBuilder<List<BookingModel>>(
        stream: FirestoreService().getCustomerBookings(authProvider.firebaseUser?.uid ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.isEmpty) return const Center(child: Text('No bookings found'));
          
          return ListView.builder(
            itemCount: snapshot.data!.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final booking = snapshot.data![index];
              Color statusColor;
              switch (booking.status) {
                case 'pending': statusColor = const Color(0xFFFF6B35); break;
                case 'confirmed': statusColor = Colors.blue; break;
                case 'completed': statusColor = Colors.green; break;
                default: statusColor = Colors.grey;
              }
              
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(booking.workerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${booking.jobDescription}\n${booking.scheduledDate} at ${booking.scheduledTime}'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                    child: Text(booking.status.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildProfileTab() {
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.userModel;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            const CircleAvatar(radius: 50, backgroundColor: Color(0xFFFF6B35), child: Icon(Icons.person, size: 50, color: Colors.white)),
            const SizedBox(height: 20),
            Text(user?.fullName ?? 'N/A', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text(user?.email ?? 'N/A', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(20)),
              child: Text(user?.userType.toUpperCase() ?? 'CUSTOMER', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await authProvider.logout();
                  if (!mounted) return;
                  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const SplashScreen()), (route) => false);
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Logout'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

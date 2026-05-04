class WorkerModel {
    final String uid;
    final String fullName;
    final String category;
    final String bio;
    final double hourlyRate;
    final double rating;
    final int totalReviews;
    final int totalJobs;
    final bool isVerified;
    final bool isAvailable;
    final String locationCity;
    final List<String> tags;
    final List<String> badges;

    WorkerModel({
        required this.uid,
        required this.fullName,
        required this.category,
        required this.bio,
        required this.hourlyRate,
        required this.rating,
        required this.totalReviews,
        required this.totalJobs,
        required this.isVerified,
        required this.isAvailable,
        required this.locationCity,
        required this.tags,
        required this.badges,
    });

    String get categoryIcon {
        switch (category) {
            case 'plumbing': return '🔧';
            case 'electrical': return '⚡';
            case 'cleaning': return '🧹';
            case 'carpentry': return '🔨';
            case 'painting': return '🎨';
            case 'hvac': return '❄️';
            case 'gardening': return '🌿';
            case 'window_cleaning': return '🪟';
            default: return '🔧';
        }
    }

    String get categoryName {
        switch (category) {
            case 'plumbing': return 'Plumbing';
            case 'electrical': return 'Electrical';
            case 'cleaning': return 'Cleaning';
            case 'carpentry': return 'Carpentry';
            case 'painting': return 'Painting';
            case 'hvac': return 'HVAC';
            case 'gardening': return 'Gardening';
            case 'window_cleaning': return 'Window Cleaning';
            default: return category;
        }
    }

    factory WorkerModel.fromMap(Map<String, dynamic> map, String uid) {
        return WorkerModel(
            uid: uid,
            fullName: map['fullName'] ?? '',
        category: map['category'] ?? '',
        bio: map['bio'] ?? '',
        hourlyRate: (map['hourlyRate'] ?? 0).toDouble(),
        rating: (map['rating'] ?? 0).toDouble(),
        totalReviews: map['totalReviews'] ?? 0,
        totalJobs: map['totalJobs'] ?? 0,
        isVerified: map['isVerified'] ?? false,
        isAvailable: map['isAvailable'] ?? true,
        locationCity: map['locationCity'] ?? '',
        tags: List<String>.from(map['tags'] ?? []),
        badges: List<String>.from(map['badges'] ?? []),
        );
    }

    Map<String, dynamic> toMap() {
        return {
            'fullName': fullName,
            'category': category,
            'bio': bio,
            'hourlyRate': hourlyRate,
            'rating': rating,
            'totalReviews': totalReviews,
            'totalJobs': totalJobs,
            'isVerified': isVerified,
            'isAvailable': isAvailable,
            'locationCity': locationCity,
            'tags': tags,
            'badges': badges,
        };
    }
}
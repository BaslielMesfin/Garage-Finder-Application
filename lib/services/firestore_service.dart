import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/garage.dart';
import '../models/app_user.dart';

/// Firestore database service for garages and users
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _usersCollection => _firestore.collection('users');
  CollectionReference get _garagesCollection =>
      _firestore.collection('garages');

  // ============ GARAGE OPERATIONS ============

  /// Get all garages
  Future<List<Garage>> getGarages() async {
    try {
      final snapshot = await _garagesCollection.get();
      return snapshot.docs.map((doc) => Garage.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Get garage by ID
  Future<Garage?> getGarageById(String garageId) async {
    try {
      final doc = await _garagesCollection.doc(garageId).get();
      if (doc.exists) {
        return Garage.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Stream of all garages (real-time updates)
  Stream<List<Garage>> garagesStream() {
    return _garagesCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Garage.fromFirestore(doc)).toList();
    });
  }

  /// Search garages by name
  Future<List<Garage>> searchGarages(String query) async {
    try {
      final snapshot = await _garagesCollection.get();
      final garages = snapshot.docs
          .map((doc) => Garage.fromFirestore(doc))
          .toList();

      if (query.isEmpty) return garages;

      final lowerQuery = query.toLowerCase();
      return garages.where((garage) {
        return garage.name.toLowerCase().contains(lowerQuery) ||
            garage.services.any((s) => s.toLowerCase().contains(lowerQuery));
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  // ============ USER OPERATIONS ============

  /// Get user profile
  Future<AppUser?> getUserProfile(String uid) async {
    try {
      final doc = await _usersCollection.doc(uid).get();
      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  /// Stream of user profile (real-time updates)
  Stream<AppUser?> userProfileStream(String uid) {
    return _usersCollection.doc(uid).snapshots().map((doc) {
      if (doc.exists) {
        return AppUser.fromFirestore(doc);
      }
      return null;
    });
  }

  /// Update user profile
  Future<void> updateUserProfile({
    required String uid,
    String? name,
    String? phone,
    String? location,
    String? photoUrl,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (phone != null) updates['phone'] = phone;
      if (location != null) updates['location'] = location;
      if (photoUrl != null) updates['photoUrl'] = photoUrl;

      if (updates.isNotEmpty) {
        await _usersCollection.doc(uid).update(updates);
      }
    } catch (e) {
      rethrow;
    }
  }

  // ============ FAVORITES OPERATIONS ============

  /// Add garage to favorites
  Future<void> addToFavorites(String uid, String garageId) async {
    try {
      await _usersCollection.doc(uid).update({
        'favoriteGarageIds': FieldValue.arrayUnion([garageId]),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Remove garage from favorites
  Future<void> removeFromFavorites(String uid, String garageId) async {
    try {
      await _usersCollection.doc(uid).update({
        'favoriteGarageIds': FieldValue.arrayRemove([garageId]),
      });
    } catch (e) {
      rethrow;
    }
  }

  /// Get favorite garages for a user
  Future<List<Garage>> getFavoriteGarages(String uid) async {
    try {
      final userDoc = await _usersCollection.doc(uid).get();
      if (!userDoc.exists) return [];

      final user = AppUser.fromFirestore(userDoc);
      if (user.favoriteGarageIds.isEmpty) return [];

      final List<Garage> favorites = [];
      for (final garageId in user.favoriteGarageIds) {
        final garage = await getGarageById(garageId);
        if (garage != null) {
          favorites.add(garage);
        }
      }
      return favorites;
    } catch (e) {
      rethrow;
    }
  }

  // ============ RATING OPERATIONS ============

  /// Add or update a rating for a garage
  Future<void> addRating({
    required String garageId,
    required String userId,
    required String userName,
    required int stars,
  }) async {
    try {
      // Check if user already rated this garage
      final existingRating = await _garagesCollection
          .doc(garageId)
          .collection('ratings')
          .where('userId', isEqualTo: userId)
          .get();

      if (existingRating.docs.isNotEmpty) {
        // Update existing rating
        await existingRating.docs.first.reference.update({
          'stars': stars,
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Create new rating
        await _garagesCollection.doc(garageId).collection('ratings').add({
          'garageId': garageId,
          'userId': userId,
          'userName': userName,
          'stars': stars,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      // Update garage average rating
      await _updateGarageAverageRating(garageId);
    } catch (e) {
      rethrow;
    }
  }

  /// Get user's rating for a specific garage
  Future<int?> getUserRating(String garageId, String userId) async {
    try {
      final snapshot = await _garagesCollection
          .doc(garageId)
          .collection('ratings')
          .where('userId', isEqualTo: userId)
          .get();

      if (snapshot.docs.isEmpty) return null;

      return (snapshot.docs.first.data()['stars'] as num?)?.toInt();
    } catch (e) {
      rethrow;
    }
  }

  /// Get all ratings for a garage
  Future<List<Map<String, dynamic>>> getGarageRatings(String garageId) async {
    try {
      final snapshot = await _garagesCollection
          .doc(garageId)
          .collection('ratings')
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'userId': data['userId'] ?? '',
          'userName': data['userName'] ?? 'Anonymous',
          'stars': (data['stars'] as num?)?.toInt() ?? 0,
          'createdAt': (data['createdAt'] as Timestamp?)?.toDate(),
        };
      }).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Update garage's average rating (called internally after rating changes)
  Future<void> _updateGarageAverageRating(String garageId) async {
    try {
      final snapshot = await _garagesCollection
          .doc(garageId)
          .collection('ratings')
          .get();

      if (snapshot.docs.isEmpty) {
        await _garagesCollection.doc(garageId).update({
          'rating': 0.0,
          'ratingCount': 0,
        });
        return;
      }

      double totalStars = 0;
      for (final doc in snapshot.docs) {
        totalStars += (doc.data()['stars'] as num?)?.toDouble() ?? 0;
      }

      final averageRating = totalStars / snapshot.docs.length;

      await _garagesCollection.doc(garageId).update({
        'rating': double.parse(averageRating.toStringAsFixed(1)),
        'ratingCount': snapshot.docs.length,
      });
    } catch (e) {
      rethrow;
    }
  }

  // ============ SEED DATA ============

  /// Seed initial garage data (call once to populate database)
  Future<void> seedGarages() async {
    // Sample garages near AASTU, Tuludimtu, Addis Ababa
    final sampleGarages = [
      {
        'name': 'AutoCare Express',
        'imageUrl':
            'https://images.unsplash.com/photo-1625047509248-ec889cbff17f?w=400',
        'rating': 4.8,
        'latitude': 8.8872,
        'longitude': 38.8106,
        'services': ['Oil Change', 'Brakes', 'Tires'],
        'phone': '+251 91 234 5678',
        'address': 'Near AASTU Main Gate, Tuludimtu',
      },
      {
        'name': 'Quick Fix Garage',
        'imageUrl':
            'https://images.unsplash.com/photo-1619642751034-765dfdf7c58e?w=400',
        'rating': 4.6,
        'latitude': 8.8852,
        'longitude': 38.8126,
        'services': ['Diagnostics', 'Repairs', 'Maintenance'],
        'phone': '+251 91 345 6789',
        'address': 'Tuludimtu Road, Addis Ababa',
      },
      {
        'name': 'Pro Service Center',
        'imageUrl':
            'https://images.unsplash.com/photo-1580273916550-e323be2ae537?w=400',
        'rating': 4.9,
        'latitude': 8.8792,
        'longitude': 38.8046,
        'services': ['Full Service', 'Inspection', 'Parts'],
        'phone': '+251 91 456 7890',
        'address': 'Akaki Kality, Addis Ababa',
      },
      {
        'name': 'Ethio Auto Repair',
        'imageUrl':
            'https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?w=400',
        'rating': 4.5,
        'latitude': 8.8912,
        'longitude': 38.8166,
        'services': ['Engine', 'Transmission', 'AC Repair'],
        'phone': '+251 91 567 8901',
        'address': 'Kaliti Industrial Area',
      },
      {
        'name': 'Addis Motor Works',
        'imageUrl':
            'https://images.unsplash.com/photo-1530046339160-ce3e530c7d2f?w=400',
        'rating': 4.7,
        'latitude': 8.8832,
        'longitude': 38.7986,
        'services': ['Bodywork', 'Painting', 'Electrical'],
        'phone': '+251 91 678 9012',
        'address': 'Mekanissa Road, Addis Ababa',
      },
    ];

    for (final garage in sampleGarages) {
      await _garagesCollection.add(garage);
    }
  }
}

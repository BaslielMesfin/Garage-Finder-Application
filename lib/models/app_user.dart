import 'package:cloud_firestore/cloud_firestore.dart';

/// User model representing app user data
class AppUser {
  final String uid;
  final String name;
  final String email;
  final String? phone;
  final String? location;
  final String? photoUrl;
  final DateTime memberSince;
  final List<String> favoriteGarageIds;

  AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.phone,
    this.location,
    this.photoUrl,
    required this.memberSince,
    this.favoriteGarageIds = const [],
  });

  /// Create AppUser from Firestore document
  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'],
      location: data['location'],
      photoUrl: data['photoUrl'],
      memberSince:
          (data['memberSince'] as Timestamp?)?.toDate() ?? DateTime.now(),
      favoriteGarageIds: List<String>.from(data['favoriteGarageIds'] ?? []),
    );
  }

  /// Convert AppUser to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'location': location,
      'photoUrl': photoUrl,
      'memberSince': Timestamp.fromDate(memberSince),
      'favoriteGarageIds': favoriteGarageIds,
    };
  }

  /// Create a copy with updated fields
  AppUser copyWith({
    String? name,
    String? email,
    String? phone,
    String? location,
    String? photoUrl,
    List<String>? favoriteGarageIds,
  }) {
    return AppUser(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      location: location ?? this.location,
      photoUrl: photoUrl ?? this.photoUrl,
      memberSince: memberSince,
      favoriteGarageIds: favoriteGarageIds ?? this.favoriteGarageIds,
    );
  }

  /// Check if a garage is in favorites
  bool isFavorite(String garageId) {
    return favoriteGarageIds.contains(garageId);
  }

  /// Get formatted member since year
  String get memberSinceYear {
    return 'Member since ${memberSince.year}';
  }
}

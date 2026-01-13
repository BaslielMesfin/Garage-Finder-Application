import 'package:cloud_firestore/cloud_firestore.dart';

/// Rating model representing a user's star rating for a garage
class Rating {
  final String id;
  final String garageId;
  final String userId;
  final String userName;
  final int stars; // 1-5
  final DateTime createdAt;

  Rating({
    required this.id,
    required this.garageId,
    required this.userId,
    required this.userName,
    required this.stars,
    required this.createdAt,
  });

  /// Create Rating from Firestore document
  factory Rating.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Rating(
      id: doc.id,
      garageId: data['garageId'] ?? '',
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? 'Anonymous',
      stars: (data['stars'] as num?)?.toInt() ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert Rating to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'garageId': garageId,
      'userId': userId,
      'userName': userName,
      'stars': stars,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}

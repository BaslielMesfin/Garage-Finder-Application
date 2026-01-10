import 'package:cloud_firestore/cloud_firestore.dart';

/// Garage model representing a mechanic shop/garage
class Garage {
  final String id;
  final String name;
  final String imageUrl;
  final double rating;
  final double latitude;
  final double longitude;
  final List<String> services;
  final String phone;
  final String address;

  /// Distance from user's current location (calculated at runtime)
  double? distanceKm;

  Garage({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.rating,
    required this.latitude,
    required this.longitude,
    required this.services,
    required this.phone,
    required this.address,
    this.distanceKm,
  });

  /// Create Garage from Firestore document
  factory Garage.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Garage(
      id: doc.id,
      name: data['name'] ?? '',
      imageUrl: data['imageUrl'] ?? '',
      rating: (data['rating'] ?? 0).toDouble(),
      latitude: (data['latitude'] ?? 0).toDouble(),
      longitude: (data['longitude'] ?? 0).toDouble(),
      services: List<String>.from(data['services'] ?? []),
      phone: data['phone'] ?? '',
      address: data['address'] ?? '',
    );
  }

  /// Convert Garage to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'imageUrl': imageUrl,
      'rating': rating,
      'latitude': latitude,
      'longitude': longitude,
      'services': services,
      'phone': phone,
      'address': address,
    };
  }

  /// Create a copy with updated distance
  Garage copyWithDistance(double distance) {
    return Garage(
      id: id,
      name: name,
      imageUrl: imageUrl,
      rating: rating,
      latitude: latitude,
      longitude: longitude,
      services: services,
      phone: phone,
      address: address,
      distanceKm: distance,
    );
  }

  /// Get formatted distance string
  String get formattedDistance {
    if (distanceKm == null) return '';
    return '${distanceKm!.toStringAsFixed(1)} km';
  }

  /// Get services as comma-separated string
  String get servicesText {
    return services.join(', ');
  }
}

import 'package:geolocator/geolocator.dart';
import '../models/garage.dart';

/// Location service for GPS and distance calculations
class LocationService {
  /// Get current user location
  Future<Position?> getCurrentLocation() async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return null;
      }

      // Check and request permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return null;
      }

      // Get current position
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
    } catch (e) {
      return null;
    }
  }

  /// Calculate distance between two coordinates in kilometers
  double calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    return Geolocator.distanceBetween(lat1, lon1, lat2, lon2) / 1000;
  }

  /// Sort garages by distance from user location
  List<Garage> sortGaragesByDistance(
    List<Garage> garages,
    Position userLocation,
  ) {
    final garagesWithDistance = garages.map((garage) {
      final distance = calculateDistance(
        userLocation.latitude,
        userLocation.longitude,
        garage.latitude,
        garage.longitude,
      );
      return garage.copyWithDistance(distance);
    }).toList();

    garagesWithDistance.sort((a, b) {
      return (a.distanceKm ?? double.infinity).compareTo(
        b.distanceKm ?? double.infinity,
      );
    });

    return garagesWithDistance;
  }

  /// Update garages with distance from user location
  List<Garage> updateGaragesWithDistance(
    List<Garage> garages,
    Position userLocation,
  ) {
    return garages.map((garage) {
      final distance = calculateDistance(
        userLocation.latitude,
        userLocation.longitude,
        garage.latitude,
        garage.longitude,
      );
      return garage.copyWithDistance(distance);
    }).toList();
  }

  /// Get permission status
  Future<LocationPermission> getPermissionStatus() async {
    return await Geolocator.checkPermission();
  }

  /// Open app settings for location permission
  Future<bool> openLocationSettings() async {
    return await Geolocator.openAppSettings();
  }

  /// Open location settings
  Future<bool> openLocationServiceSettings() async {
    return await Geolocator.openLocationSettings();
  }
}

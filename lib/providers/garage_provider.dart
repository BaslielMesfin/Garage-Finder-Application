import 'package:flutter/material.dart';
import '../models/garage.dart';
import '../services/firestore_service.dart';

/// Garage data and favorites state provider
class GarageProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<Garage> _garages = [];
  List<Garage> _filteredGarages = [];
  List<String> _favoriteIds = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _searchQuery = '';

  // Getters
  List<Garage> get garages => _garages;
  List<Garage> get filteredGarages => _filteredGarages;
  List<String> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  /// Load all garages
  Future<void> loadGarages() async {
    _setLoading(true);
    _clearError();

    try {
      print('DEBUG GarageProvider: Loading garages from Firestore...');
      _garages = await _firestoreService.getGarages();
      print('DEBUG GarageProvider: Loaded ${_garages.length} garages');
      for (var g in _garages) {
        print(
          'DEBUG GarageProvider: - ${g.name} at (${g.latitude}, ${g.longitude})',
        );
      }
      _filteredGarages = List.from(_garages);
      _setLoading(false);
    } catch (e) {
      print('DEBUG GarageProvider: Error loading garages: $e');
      _setError('Failed to load garages');
      _setLoading(false);
    }
  }

  /// Update garages list (with distances calculated)
  void updateGarages(List<Garage> garages) {
    _garages = garages;
    _applySearch();
    notifyListeners();
  }

  /// Search garages by name or service
  void searchGarages(String query) {
    _searchQuery = query;
    _applySearch();
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.isEmpty) {
      _filteredGarages = List.from(_garages);
    } else {
      final lowerQuery = _searchQuery.toLowerCase();
      _filteredGarages = _garages.where((garage) {
        return garage.name.toLowerCase().contains(lowerQuery) ||
            garage.services.any((s) => s.toLowerCase().contains(lowerQuery));
      }).toList();
    }
  }

  /// Clear search
  void clearSearch() {
    _searchQuery = '';
    _filteredGarages = List.from(_garages);
    notifyListeners();
  }

  /// Set user's favorite garage IDs
  void setFavoriteIds(List<String> ids) {
    _favoriteIds = ids;
    notifyListeners();
  }

  /// Check if garage is favorite
  bool isFavorite(String garageId) {
    return _favoriteIds.contains(garageId);
  }

  /// Toggle favorite status
  Future<void> toggleFavorite(String uid, String garageId) async {
    try {
      if (_favoriteIds.contains(garageId)) {
        await _firestoreService.removeFromFavorites(uid, garageId);
        _favoriteIds.remove(garageId);
      } else {
        await _firestoreService.addToFavorites(uid, garageId);
        _favoriteIds.add(garageId);
      }
      notifyListeners();
    } catch (e) {
      _setError('Failed to update favorites');
    }
  }

  /// Get favorite garages
  List<Garage> get favoriteGarages {
    return _garages.where((g) => _favoriteIds.contains(g.id)).toList();
  }

  /// Get nearby garages (sorted by distance)
  List<Garage> get nearbyGarages {
    final sorted = List<Garage>.from(_garages);
    sorted.sort((a, b) {
      final distA = a.distanceKm ?? double.infinity;
      final distB = b.distanceKm ?? double.infinity;
      return distA.compareTo(distB);
    });
    return sorted;
  }

  /// Seed sample data (call once)
  Future<void> seedData() async {
    try {
      await _firestoreService.seedGarages();
      await loadGarages();
    } catch (e) {
      _setError('Failed to seed data');
    }
  }

  // ============ RATING OPERATIONS ============

  // Cache for garage ratings
  final Map<String, List<Map<String, dynamic>>> _garageRatings = {};
  final Map<String, int?> _userRatings = {}; // garageId -> user's rating

  /// Rate a garage (1-5 stars)
  Future<bool> rateGarage({
    required String userId,
    required String userName,
    required String garageId,
    required int stars,
  }) async {
    try {
      await _firestoreService.addRating(
        garageId: garageId,
        userId: userId,
        userName: userName,
        stars: stars,
      );

      // Update cache
      _userRatings[garageId] = stars;

      // Reload garages to get updated average
      await loadGarages();

      return true;
    } catch (e) {
      _setError('Failed to submit rating');
      return false;
    }
  }

  /// Get user's rating for a garage (returns null if not rated)
  Future<int?> getUserRatingForGarage(String garageId, String userId) async {
    // Check cache first
    final cacheKey = garageId;
    if (_userRatings.containsKey(cacheKey)) {
      return _userRatings[cacheKey];
    }

    try {
      final rating = await _firestoreService.getUserRating(garageId, userId);
      _userRatings[cacheKey] = rating;
      return rating;
    } catch (e) {
      return null;
    }
  }

  /// Load all ratings for a garage (for display in detail screen)
  Future<List<Map<String, dynamic>>> loadGarageRatings(String garageId) async {
    try {
      final ratings = await _firestoreService.getGarageRatings(garageId);
      _garageRatings[garageId] = ratings;
      return ratings;
    } catch (e) {
      return [];
    }
  }

  /// Get cached ratings for a garage
  List<Map<String, dynamic>> getCachedRatings(String garageId) {
    return _garageRatings[garageId] ?? [];
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}

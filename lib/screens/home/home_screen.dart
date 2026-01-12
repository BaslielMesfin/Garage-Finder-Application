import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
// import 'package:url_launcher/url_launcher.dart'; // Uncomment if needed later

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/garage_provider.dart';
import '../../providers/location_provider.dart';
import '../../services/location_service.dart';
import '../../widgets/garage_card.dart';
import '../../widgets/search_bar_widget.dart';
import '../garage/garage_detail_screen.dart';
import '../main_navigation.dart';

/// Home screen with Find Nearby Garages
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();

  @override
  void initState() {
    super.initState();
    // Defer loading to after the initial build to avoid setState during build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final garageProvider = context.read<GarageProvider>();
    final locationProvider = context.read<LocationProvider>();
    final authProvider = context.read<AuthProvider>();

    // Load garages
    await garageProvider.loadGarages();

    // Get user location
    await locationProvider.getCurrentLocation();

    // Update garages with distances
    if (locationProvider.hasLocation && garageProvider.garages.isNotEmpty) {
      final garagesWithDistance = _locationService.sortGaragesByDistance(
        garageProvider.garages,
        locationProvider.currentPosition!,
      );
      garageProvider.updateGarages(garagesWithDistance);
    }

    // Load user favorites
    if (authProvider.appUser != null) {
      garageProvider.setFavoriteIds(authProvider.appUser!.favoriteGarageIds);
    }
  }

  // Default location (AASTU) if user location not available
  static const LatLng _defaultLocation = LatLng(8.8852, 38.8106);

  @override
  Widget build(BuildContext context) {
    final garageProvider = context.watch<GarageProvider>();
    final locationProvider = context.watch<LocationProvider>();

    // Determine map center
    LatLng center = _defaultLocation;
    if (locationProvider.hasLocation &&
        locationProvider.currentPosition != null) {
      center = LatLng(
        locationProvider.currentPosition!.latitude,
        locationProvider.currentPosition!.longitude,
      );
    } else if (garageProvider.nearbyGarages.isNotEmpty) {
      // If no user location but garages exist, center on the first garage
      center = LatLng(
        garageProvider.nearbyGarages.first.latitude,
        garageProvider.nearbyGarages.first.longitude,
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Find Nearby Garages',
                    style: AppTextStyles.heading3.copyWith(
                      color: AppColors.primaryBlue,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  SearchBarWidget(
                    hint: 'Search for garages...',
                    readOnly: true,
                    onTap: () {
                      // Navigate to search tab (index 1)
                      MainNavigation.navigateToTab(1);
                    },
                  ),
                  const SizedBox(height: 20),

                  // Real Map View
                  Container(
                    height: 300,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.cardShadow,
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      children: [
                        FlutterMap(
                          options: MapOptions(
                            initialCenter: center,
                            initialZoom: 14.0,
                            interactionOptions: const InteractionOptions(
                              flags:
                                  InteractiveFlag.all & ~InteractiveFlag.rotate,
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName:
                                  'com.example.garage_finder_app',
                            ),
                            MarkerLayer(
                              markers: [
                                // User Location Marker (Blue)
                                if (locationProvider.hasLocation &&
                                    locationProvider.currentPosition != null)
                                  Marker(
                                    point: LatLng(
                                      locationProvider
                                          .currentPosition!
                                          .latitude,
                                      locationProvider
                                          .currentPosition!
                                          .longitude,
                                    ),
                                    width: 60,
                                    height: 60,
                                    child: const Column(
                                      children: [
                                        Icon(
                                          Icons.my_location,
                                          color: AppColors.primaryBlue,
                                          size: 30,
                                        ),
                                        Text(
                                          'You',
                                          style: TextStyle(
                                            color: AppColors.primaryBlue,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                // Garage Markers (Red)
                                ...garageProvider.nearbyGarages.map(
                                  (garage) => Marker(
                                    point: LatLng(
                                      garage.latitude,
                                      garage.longitude,
                                    ),
                                    width: 50,
                                    height: 50,
                                    child: GestureDetector(
                                      onTap: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => GarageDetailScreen(
                                              garage: garage,
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Icon(
                                        Icons.location_on,
                                        color: AppColors.favoriteRed,
                                        size: 40,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        // Loading overlay if location is initializing
                        if (!locationProvider.hasLocation &&
                            locationProvider.currentPosition == null)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  SizedBox(
                                    width: 12,
                                    height: 12,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Locating...',
                                    style: TextStyle(fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  // Location Status (same as before)
                  if (locationProvider.errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.ratingYellow.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.location_off,
                            color: AppColors.ratingYellow,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              locationProvider.errorMessage!,
                              style: AppTextStyles.bodySmall.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              if (locationProvider.serviceDisabled) {
                                locationProvider.openLocationServices();
                              } else {
                                locationProvider.openSettings();
                              }
                            },
                            child: const Text('Enable'),
                          ),
                        ],
                      ),
                    ),
                  // Nearby Garages Title
                  Text(
                    'Nearby Garages',
                    style: AppTextStyles.heading3.copyWith(
                      color: isDark ? Colors.white : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Garages Horizontal List
                  if (garageProvider.isLoading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (garageProvider.nearbyGarages.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.car_repair,
                              size: 64,
                              color: isDark
                                  ? Colors.grey[600]
                                  : AppColors.textLight,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No garages found nearby',
                              style: AppTextStyles.subtitle.copyWith(
                                color: isDark ? Colors.grey[400] : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 210,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: garageProvider.nearbyGarages.length,
                        itemBuilder: (context, index) {
                          final garage = garageProvider.nearbyGarages[index];
                          final authProvider = context.read<AuthProvider>();
                          return GarageCard(
                            garage: garage,
                            isFavorite: garageProvider.isFavorite(garage.id),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      GarageDetailScreen(garage: garage),
                                ),
                              );
                            },
                            onFavoritePressed: () {
                              if (authProvider.appUser != null) {
                                garageProvider.toggleFavorite(
                                  authProvider.appUser!.uid,
                                  garage.id,
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Please sign in to add favorites',
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

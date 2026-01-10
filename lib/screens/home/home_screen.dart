import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/garage_provider.dart';
import '../../providers/location_provider.dart';
import '../../services/location_service.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/garage_card.dart';
import '../../widgets/map_placeholder.dart';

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
    _loadData();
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

  @override
  Widget build(BuildContext context) {
    final garageProvider = context.watch<GarageProvider>();
    final locationProvider = context.watch<LocationProvider>();

    return Scaffold(
      backgroundColor: AppColors.backgroundWhite,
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
                  // Search Bar (read-only, taps navigate to search)
                  SearchBarWidget(
                    hint: 'Search for garages...',
                    readOnly: true,
                    onTap: () {
                      // Navigate to search tab handled by parent
                    },
                  ),
                  const SizedBox(height: 20),
                  // Map View
                  MapPlaceholder(garages: garageProvider.nearbyGarages),
                  const SizedBox(height: 24),
                  // Location Status
                  if (locationProvider.errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.ratingYellow.withValues(alpha: 0.1),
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
                  Text('Nearby Garages', style: AppTextStyles.heading3),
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
                            const Icon(
                              Icons.car_repair,
                              size: 64,
                              color: AppColors.textLight,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No garages found nearby',
                              style: AppTextStyles.subtitle,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    SizedBox(
                      height: 180,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: garageProvider.nearbyGarages.length,
                        itemBuilder: (context, index) {
                          final garage = garageProvider.nearbyGarages[index];
                          return GarageCard(
                            garage: garage,
                            isFavorite: garageProvider.isFavorite(garage.id),
                            onTap: () {
                              // TODO: Navigate to garage details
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

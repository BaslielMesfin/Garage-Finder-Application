import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../models/garage.dart';

/// Map placeholder widget with garage markers
class MapPlaceholder extends StatelessWidget {
  final List<Garage> garages;

  const MapPlaceholder({super.key, required this.garages});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.mapBackground,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          // Map placeholder background
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Center user location marker
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryBlue.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.my_location,
                      size: 24,
                      color: AppColors.primaryBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Map View', style: AppTextStyles.bodyMedium),
                Text(
                  'Showing garages near you',
                  style: AppTextStyles.bodySmall,
                ),
              ],
            ),
          ),
          // Garage markers (positioned randomly for demo)
          if (garages.isNotEmpty) ...[
            Positioned(top: 40, left: 60, child: _MarkerPin()),
            Positioned(top: 60, right: 80, child: _MarkerPin()),
            Positioned(bottom: 60, left: 120, child: _MarkerPin()),
            if (garages.length > 3)
              Positioned(top: 80, right: 40, child: _MarkerPin()),
          ],
        ],
      ),
    );
  }
}

class _MarkerPin extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.location_pin,
      size: 32,
      color: AppColors.favoriteRed,
    );
  }
}

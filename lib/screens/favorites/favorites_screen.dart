import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/auth_provider.dart';
import '../../providers/garage_provider.dart';
import '../../widgets/favorite_garage_card.dart';
import '../garage/garage_detail_screen.dart';

/// Favorites screen showing saved garages
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final garageProvider = context.watch<GarageProvider>();
    final authProvider = context.watch<AuthProvider>();
    final favoriteGarages = garageProvider.favoriteGarages;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Favorites',
                style: AppTextStyles.heading3.copyWith(
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
            // Favorites List
            Expanded(
              child: favoriteGarages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 64,
                            color: isDark
                                ? Colors.grey[600]
                                : AppColors.textLight,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No favorites yet',
                            style: AppTextStyles.heading3.copyWith(
                              color: isDark
                                  ? Colors.grey[400]
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Start adding garages to your favorites',
                            style: AppTextStyles.subtitle.copyWith(
                              color: isDark ? Colors.grey[500] : null,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: favoriteGarages.length,
                      itemBuilder: (context, index) {
                        final garage = favoriteGarages[index];
                        return FavoriteGarageCard(
                          garage: garage,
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
                            if (authProvider.firebaseUser != null) {
                              garageProvider.toggleFavorite(
                                authProvider.firebaseUser!.uid,
                                garage.id,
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
    );
  }
}

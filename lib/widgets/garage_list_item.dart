import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/constants/app_text_styles.dart';
import '../models/garage.dart';
import 'package:cached_network_image/cached_network_image.dart';

/// Garage list item widget for search results
class GarageListItem extends StatelessWidget {
  final Garage garage;
  final VoidCallback? onTap;

  const GarageListItem({super.key, required this.garage, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.backgroundWhite,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.cardShadow,
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CachedNetworkImage(
                imageUrl: garage.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  width: 80,
                  height: 80,
                  color: AppColors.backgroundGray,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  width: 80,
                  height: 80,
                  color: AppColors.backgroundGray,
                  child: const Icon(
                    Icons.car_repair,
                    size: 30,
                    color: AppColors.textLight,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    garage.name,
                    style: AppTextStyles.garageName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  // Rating and Distance
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        size: 16,
                        color: AppColors.ratingYellow,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        garage.rating.toString(),
                        style: AppTextStyles.rating,
                      ),
                      const SizedBox(width: 8),
                      Text('•', style: AppTextStyles.bodySmall),
                      const SizedBox(width: 8),
                      Text(
                        garage.formattedDistance,
                        style: AppTextStyles.distance,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // Services
                  Text(
                    garage.servicesText,
                    style: AppTextStyles.services,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

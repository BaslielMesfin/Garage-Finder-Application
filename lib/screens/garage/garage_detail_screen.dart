import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../models/garage.dart';
import '../../providers/auth_provider.dart';
import '../../providers/garage_provider.dart';
import '../../widgets/star_rating_widget.dart';

/// Garage Detail Screen - Shows full information about a garage
class GarageDetailScreen extends StatefulWidget {
  final Garage garage;

  const GarageDetailScreen({super.key, required this.garage});

  @override
  State<GarageDetailScreen> createState() => _GarageDetailScreenState();
}

class _GarageDetailScreenState extends State<GarageDetailScreen> {
  List<Map<String, dynamic>> _ratings = [];
  int? _userRating;
  bool _isLoadingRatings = true;
  bool _isSubmittingRating = false;

  @override
  void initState() {
    super.initState();
    _loadRatings();
  }

  Future<void> _loadRatings() async {
    final garageProvider = context.read<GarageProvider>();
    final authProvider = context.read<AuthProvider>();

    // Load all ratings for this garage
    final ratings = await garageProvider.loadGarageRatings(widget.garage.id);

    // Load user's rating if logged in
    int? userRating;
    if (authProvider.appUser != null) {
      userRating = await garageProvider.getUserRatingForGarage(
        widget.garage.id,
        authProvider.appUser!.uid,
      );
    }

    if (mounted) {
      setState(() {
        _ratings = ratings;
        _userRating = userRating;
        _isLoadingRatings = false;
      });
    }
  }

  Future<void> _submitRating(int stars) async {
    final authProvider = context.read<AuthProvider>();
    final garageProvider = context.read<GarageProvider>();

    if (authProvider.appUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to rate this garage')),
      );
      return;
    }

    setState(() => _isSubmittingRating = true);

    final success = await garageProvider.rateGarage(
      userId: authProvider.appUser!.uid,
      userName: authProvider.appUser!.name.isNotEmpty
          ? authProvider.appUser!.name
          : 'Anonymous',
      garageId: widget.garage.id,
      stars: stars,
    );

    if (success && mounted) {
      setState(() {
        _userRating = stars;
        _isSubmittingRating = false;
      });
      // Reload ratings to show updated list
      _loadRatings();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Thanks for rating ${widget.garage.name}!'),
          backgroundColor: AppColors.successGreen,
        ),
      );
    } else if (mounted) {
      setState(() => _isSubmittingRating = false);
    }
  }

  /// Make a phone call
  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  /// Open Google Maps with directions to the garage
  Future<void> _openDirections() async {
    final lat = widget.garage.latitude;
    final lng = widget.garage.longitude;
    final label = Uri.encodeComponent(widget.garage.name);

    // Google Maps directions URL - starts from current location
    final googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&destination_place_id=$label&travelmode=driving',
    );

    // Fallback to geo URI if Google Maps doesn't work
    final geoUrl = Uri.parse('geo:$lat,$lng?q=$lat,$lng($label)');

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else if (await canLaunchUrl(geoUrl)) {
      await launchUrl(geoUrl, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open maps application')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final garageProvider = context.watch<GarageProvider>();
    final authProvider = context.watch<AuthProvider>();
    final isFavorite = garageProvider.isFavorite(widget.garage.id);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Get updated garage data from provider (for updated rating)
    final updatedGarage = garageProvider.garages.firstWhere(
      (g) => g.id == widget.garage.id,
      orElse: () => widget.garage,
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar with Image
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.primaryBlue,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              // Favorite Button in App Bar
              IconButton(
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? AppColors.favoriteRed : Colors.white,
                ),
                onPressed: () {
                  if (authProvider.appUser != null) {
                    garageProvider.toggleFavorite(
                      authProvider.appUser!.uid,
                      widget.garage.id,
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please sign in to add favorites'),
                      ),
                    );
                  }
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  // Garage Image
                  CachedNetworkImage(
                    imageUrl: widget.garage.imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: AppColors.backgroundGray,
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: AppColors.backgroundGray,
                      child: const Icon(
                        Icons.car_repair,
                        size: 64,
                        color: AppColors.textLight,
                      ),
                    ),
                  ),
                  // Gradient overlay for better text visibility
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.7),
                        ],
                      ),
                    ),
                  ),
                  // Garage Name at bottom
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.garage.name,
                          style: AppTextStyles.heading2.copyWith(
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star,
                              color: AppColors.ratingYellow,
                              size: 18,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              updatedGarage.rating.toStringAsFixed(1),
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (updatedGarage.ratingCount > 0) ...[
                              Text(
                                ' (${updatedGarage.ratingCount})',
                                style: AppTextStyles.bodySmall.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                            if (widget.garage.distanceKm != null) ...[
                              const SizedBox(width: 16),
                              const Icon(
                                Icons.location_on,
                                color: Colors.white70,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.garage.formattedDistance,
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Services Section
                  Text(
                    'Services',
                    style: AppTextStyles.heading3.copyWith(
                      color: isDark ? Colors.white : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.garage.services.map((service) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.primaryBlue.withOpacity(0.3),
                          ),
                        ),
                        child: Text(
                          service,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Contact Section
                  Text(
                    'Contact',
                    style: AppTextStyles.heading3.copyWith(
                      color: isDark ? Colors.white : null,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Address Card
                  _InfoCard(
                    icon: Icons.location_on,
                    title: 'Address',
                    subtitle: widget.garage.address,
                    iconColor: AppColors.primaryBlue,
                    isDark: isDark,
                  ),

                  const SizedBox(height: 12),

                  // Phone Card (tappable)
                  GestureDetector(
                    onTap: () => _makePhoneCall(widget.garage.phone),
                    child: _InfoCard(
                      icon: Icons.phone,
                      title: 'Phone',
                      subtitle: widget.garage.phone,
                      iconColor: AppColors.successGreen,
                      isDark: isDark,
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: isDark ? Colors.grey[400] : AppColors.textLight,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Rate This Garage Section
                  Text(
                    'Rate This Garage',
                    style: AppTextStyles.heading3.copyWith(
                      color: isDark ? Colors.white : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: isDark ? Colors.black26 : AppColors.cardShadow,
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        if (_isSubmittingRating)
                          const CircularProgressIndicator()
                        else ...[
                          Text(
                            _userRating != null ? 'Your Rating' : 'Tap to rate',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isDark
                                  ? Colors.grey[400]
                                  : AppColors.textLight,
                            ),
                          ),
                          const SizedBox(height: 8),
                          StarRatingInput(
                            initialRating: _userRating ?? 0,
                            starSize: 40,
                            onRatingChanged: _submitRating,
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Ratings List Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ratings',
                        style: AppTextStyles.heading3.copyWith(
                          color: isDark ? Colors.white : null,
                        ),
                      ),
                      if (updatedGarage.ratingCount > 0)
                        Text(
                          '${updatedGarage.ratingCount} ${updatedGarage.ratingCount == 1 ? 'rating' : 'ratings'}',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: isDark
                                ? Colors.grey[400]
                                : AppColors.textLight,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (_isLoadingRatings)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else if (_ratings.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF2C2C2C)
                            : Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          Icon(
                            Icons.star_border,
                            size: 48,
                            color: isDark ? Colors.grey[600] : Colors.grey[400],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'No ratings yet',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: isDark
                                  ? Colors.grey[400]
                                  : Colors.grey[600],
                            ),
                          ),
                          Text(
                            'Be the first to rate this garage!',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: isDark
                                  ? Colors.grey[500]
                                  : Colors.grey[500],
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _ratings.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final rating = _ratings[index];
                        return _RatingListItem(
                          userName: rating['userName'] ?? 'Anonymous',
                          stars: rating['stars'] ?? 0,
                          isDark: isDark,
                        );
                      },
                    ),

                  const SizedBox(height: 24),

                  // Action Buttons - Row 1: Call & Save
                  Row(
                    children: [
                      // Call Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _makePhoneCall(widget.garage.phone),
                          icon: const Icon(Icons.phone, color: Colors.white),
                          label: const Text(
                            'Call Now',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.successGreen,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Favorite Button
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (authProvider.appUser != null) {
                              garageProvider.toggleFavorite(
                                authProvider.appUser!.uid,
                                widget.garage.id,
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
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            color: AppColors.favoriteRed,
                          ),
                          label: Text(
                            isFavorite ? 'Saved' : 'Save',
                            style: const TextStyle(
                              color: AppColors.favoriteRed,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(
                              color: AppColors.favoriteRed,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Directions Button - Full Width
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _openDirections,
                      icon: const Icon(Icons.directions, color: Colors.white),
                      label: const Text(
                        'Get Directions in Google Maps',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryBlue,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Rating list item widget
class _RatingListItem extends StatelessWidget {
  final String userName;
  final int stars;
  final bool isDark;

  const _RatingListItem({
    required this.userName,
    required this.stars,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black12 : AppColors.cardShadow,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        children: [
          // Avatar
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primaryBlue.withOpacity(0.1),
            child: Text(
              userName.isNotEmpty ? userName[0].toUpperCase() : '?',
              style: TextStyle(
                color: AppColors.primaryBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Name
          Expanded(
            child: Text(
              userName,
              style: AppTextStyles.bodyMedium.copyWith(
                color: isDark ? Colors.white : null,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Stars
          StarRatingWidget(rating: stars, starSize: 18),
        ],
      ),
    );
  }
}

/// Info card widget for displaying contact information
class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;
  final Widget? trailing;
  final bool isDark;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
    this.trailing,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : AppColors.cardShadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: isDark ? Colors.grey[400] : AppColors.textLight,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white : null,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

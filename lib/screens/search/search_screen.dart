import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../providers/garage_provider.dart';
import '../../widgets/search_bar_widget.dart';
import '../../widgets/garage_list_item.dart';
import '../garage/garage_detail_screen.dart';

/// Search screen for finding garages
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final garageProvider = context.watch<GarageProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Search Garages',
                    style: AppTextStyles.heading3.copyWith(
                      color: isDark ? Colors.white : null,
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Search Bar
                  SearchBarWidget(
                    hint: 'Search by name or service...',
                    controller: _searchController,
                    onChanged: (query) {
                      garageProvider.searchGarages(query);
                    },
                  ),
                ],
              ),
            ),
            // Divider
            Divider(
              height: 1,
              color: isDark ? Colors.grey[700] : AppColors.borderLight,
            ),
            // Results Count
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                'Found ${garageProvider.filteredGarages.length} garages',
                style: AppTextStyles.subtitle.copyWith(
                  color: isDark ? Colors.grey[400] : null,
                ),
              ),
            ),
            // Garage List
            Expanded(
              child: garageProvider.isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : garageProvider.filteredGarages.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off,
                            size: 64,
                            color: isDark
                                ? Colors.grey[600]
                                : AppColors.textLight,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No garages found',
                            style: AppTextStyles.subtitle.copyWith(
                              color: isDark ? Colors.grey[400] : null,
                            ),
                          ),
                          if (_searchController.text.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            TextButton(
                              onPressed: () {
                                _searchController.clear();
                                garageProvider.clearSearch();
                              },
                              child: const Text('Clear search'),
                            ),
                          ],
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: garageProvider.filteredGarages.length,
                      itemBuilder: (context, index) {
                        final garage = garageProvider.filteredGarages[index];
                        return GarageListItem(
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

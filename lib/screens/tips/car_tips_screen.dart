import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';

/// Car Tips screen with common problems and solutions
class CarTipsScreen extends StatefulWidget {
  const CarTipsScreen({super.key});

  @override
  State<CarTipsScreen> createState() => _CarTipsScreenState();
}

class _CarTipsScreenState extends State<CarTipsScreen> {
  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Engine',
    'Brakes',
    'Battery',
    'Tires',
    'Transmission',
    'Electrical',
  ];

  final List<CarTip> _tips = [
    // Engine Problems
    CarTip(
      category: 'Engine',
      title: 'Engine Overheating',
      urgency: TipUrgency.high,
      symptoms: [
        'Temperature gauge in red zone',
        'Steam coming from hood',
        'Sweet smell from engine',
        'Warning light on dashboard',
      ],
      solutions: [
        'Pull over safely and turn off engine',
        'Wait 15-20 minutes before opening hood',
        'Check coolant level when cool',
        'Look for leaks in radiator or hoses',
        'Visit a mechanic if problem persists',
      ],
      preventionTip:
          'Check coolant levels monthly and flush system every 2 years',
    ),
    CarTip(
      category: 'Engine',
      title: 'Check Engine Light',
      urgency: TipUrgency.medium,
      symptoms: [
        'Check engine warning light illuminated',
        'Reduced fuel efficiency',
        'Rough idling or hesitation',
        'Strange engine sounds',
      ],
      solutions: [
        'Check gas cap is tight',
        'Note any performance changes',
        'Get diagnostic scan (OBD-II)',
        'Don\'t ignore - could indicate serious issue',
      ],
      preventionTip: 'Regular maintenance and tune-ups can prevent most issues',
    ),
    CarTip(
      category: 'Engine',
      title: 'Oil Leak',
      urgency: TipUrgency.medium,
      symptoms: [
        'Oil spots under parked car',
        'Burning oil smell',
        'Low oil level on dipstick',
        'Blue smoke from exhaust',
      ],
      solutions: [
        'Check oil level and top up if needed',
        'Identify leak location',
        'Common causes: gaskets, seals, oil pan',
        'Get professional repair soon',
      ],
      preventionTip:
          'Change oil at recommended intervals (every 5,000-7,500 km)',
    ),

    // Brake Problems
    CarTip(
      category: 'Brakes',
      title: 'Squeaking Brakes',
      urgency: TipUrgency.medium,
      symptoms: [
        'High-pitched squeal when braking',
        'Sound gets louder over time',
        'Grinding noise (more serious)',
      ],
      solutions: [
        'Squeaking often means pads are worn',
        'Grinding means metal-on-metal - stop driving',
        'Get brake inspection immediately',
        'Replace pads before rotors get damaged',
      ],
      preventionTip: 'Inspect brakes every 20,000 km',
    ),
    CarTip(
      category: 'Brakes',
      title: 'Soft Brake Pedal',
      urgency: TipUrgency.high,
      symptoms: [
        'Brake pedal goes to floor easily',
        'Reduced braking power',
        'Pedal feels spongy',
        'Need to pump brakes',
      ],
      solutions: [
        'Check brake fluid level',
        'Look for leaks in brake lines',
        'May have air in brake system',
        'Get immediate professional help',
      ],
      preventionTip: 'Check brake fluid monthly and flush every 2 years',
    ),

    // Battery Problems
    CarTip(
      category: 'Battery',
      title: 'Car Won\'t Start',
      urgency: TipUrgency.high,
      symptoms: [
        'Clicking sound when turning key',
        'Slow engine crank',
        'Lights dim when starting',
        'No response at all',
      ],
      solutions: [
        'Try jump starting the car',
        'Check battery terminals for corrosion',
        'Clean terminals with baking soda solution',
        'Test battery at auto parts store',
        'Replace if battery is 3-5 years old',
      ],
      preventionTip: 'Test battery before winter and clean terminals annually',
    ),
    CarTip(
      category: 'Battery',
      title: 'Battery Draining',
      urgency: TipUrgency.medium,
      symptoms: [
        'Dead battery after sitting overnight',
        'Need to jump start frequently',
        'Electrical components acting strange',
      ],
      solutions: [
        'Check for lights left on',
        'Test alternator output',
        'Look for parasitic drain',
        'Consider battery age',
      ],
      preventionTip: 'Don\'t leave electronics plugged in when car is off',
    ),

    // Tire Problems
    CarTip(
      category: 'Tires',
      title: 'Flat Tire',
      urgency: TipUrgency.high,
      symptoms: [
        'Car pulling to one side',
        'Visible flat or low tire',
        'Tire pressure warning light',
        'Bumpy ride feeling',
      ],
      solutions: [
        'Pull over to safe location',
        'Use spare tire kit to change',
        'Drive slowly on spare (max 80 km/h)',
        'Get tire repaired or replaced soon',
      ],
      preventionTip: 'Check tire pressure monthly and inspect for damage',
    ),
    CarTip(
      category: 'Tires',
      title: 'Uneven Tire Wear',
      urgency: TipUrgency.low,
      symptoms: [
        'Tires wearing more on edges',
        'Tires wearing more in center',
        'One side more worn than other',
        'Vibration at high speeds',
      ],
      solutions: [
        'Check and adjust tire pressure',
        'Get wheel alignment done',
        'Rotate tires every 10,000 km',
        'Check suspension components',
      ],
      preventionTip: 'Rotate tires with every oil change',
    ),

    // Transmission Problems
    CarTip(
      category: 'Transmission',
      title: 'Transmission Slipping',
      urgency: TipUrgency.high,
      symptoms: [
        'Engine revs but car doesn\'t accelerate',
        'Delayed gear engagement',
        'Strange noises when shifting',
        'Burning smell',
      ],
      solutions: [
        'Check transmission fluid level',
        'Note fluid color (should be red, not brown)',
        'Get professional diagnosis soon',
        'May need fluid change or repair',
      ],
      preventionTip: 'Change transmission fluid every 50,000-100,000 km',
    ),

    // Electrical Problems
    CarTip(
      category: 'Electrical',
      title: 'Headlights Flickering',
      urgency: TipUrgency.medium,
      symptoms: [
        'Headlights dimming while driving',
        'Lights flickering randomly',
        'Dashboard lights dimming',
      ],
      solutions: [
        'Check alternator belt tension',
        'Test alternator output',
        'Check battery connections',
        'Inspect ground wires',
      ],
      preventionTip: 'Have electrical system checked during regular service',
    ),
    CarTip(
      category: 'Electrical',
      title: 'Fuse Blowing',
      urgency: TipUrgency.low,
      symptoms: [
        'Specific feature stops working',
        'Same fuse keeps blowing',
        'Multiple electrical issues',
      ],
      solutions: [
        'Locate and check the fuse box',
        'Replace with same amperage fuse',
        'If it blows again, there\'s a short circuit',
        'Get professional electrical diagnosis',
      ],
      preventionTip: 'Never replace a fuse with a higher amperage one',
    ),
  ];

  List<CarTip> get _filteredTips {
    if (_selectedCategory == 'All') {
      return _tips;
    }
    return _tips.where((tip) => tip.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Text(
          'Car Tips',
          style: AppTextStyles.heading2.copyWith(
            color: isDark ? Colors.white : null,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          // Category Filter
          Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final category = _categories[index];
                final isSelected = category == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    selected: isSelected,
                    label: Text(category),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : (isDark ? Colors.white70 : AppColors.textPrimary),
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                    backgroundColor: isDark
                        ? Colors.grey[800]
                        : AppColors.backgroundGray,
                    selectedColor: AppColors.primaryBlue,
                    checkmarkColor: Colors.white,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          // Tips List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredTips.length,
              itemBuilder: (context, index) {
                final tip = _filteredTips[index];
                return _TipCard(tip: tip);
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Individual tip card widget
class _TipCard extends StatefulWidget {
  final CarTip tip;

  const _TipCard({required this.tip});

  @override
  State<_TipCard> createState() => _TipCardState();
}

class _TipCardState extends State<_TipCard> {
  bool _isExpanded = false;

  Color get _urgencyColor {
    switch (widget.tip.urgency) {
      case TipUrgency.high:
        return AppColors.favoriteRed;
      case TipUrgency.medium:
        return AppColors.ratingYellow;
      case TipUrgency.low:
        return AppColors.successGreen;
    }
  }

  IconData get _urgencyIcon {
    switch (widget.tip.urgency) {
      case TipUrgency.high:
        return Icons.warning_rounded;
      case TipUrgency.medium:
        return Icons.info_rounded;
      case TipUrgency.low:
        return Icons.check_circle_rounded;
    }
  }

  String get _urgencyText {
    switch (widget.tip.urgency) {
      case TipUrgency.high:
        return 'Urgent';
      case TipUrgency.medium:
        return 'Important';
      case TipUrgency.low:
        return 'Good to Know';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subtextColor = isDark ? Colors.white70 : AppColors.textSecondary;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  // Urgency indicator
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _urgencyColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(_urgencyIcon, color: _urgencyColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  // Title and category
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.tip.title,
                          style: AppTextStyles.heading4.copyWith(
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryBlue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                widget.tip.category,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primaryBlue,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: _urgencyColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _urgencyText,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _urgencyColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Expand icon
                  Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    color: subtextColor,
                  ),
                ],
              ),

              // Expanded content
              if (_isExpanded) ...[
                const SizedBox(height: 16),
                Divider(height: 1, color: isDark ? Colors.grey[700] : null),
                const SizedBox(height: 16),

                // Symptoms section
                _SectionWidget(
                  title: 'Symptoms',
                  icon: Icons.search,
                  iconColor: AppColors.favoriteRed,
                  items: widget.tip.symptoms,
                  isDark: isDark,
                ),

                const SizedBox(height: 16),

                // Solutions section
                _SectionWidget(
                  title: 'What To Do',
                  icon: Icons.build_rounded,
                  iconColor: AppColors.primaryBlue,
                  items: widget.tip.solutions,
                  isNumbered: true,
                  isDark: isDark,
                ),

                const SizedBox(height: 16),

                // Prevention tip
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.successGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.successGreen.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.tips_and_updates_rounded,
                        color: AppColors.successGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Prevention Tip',
                              style: TextStyle(
                                color: AppColors.successGreen,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.tip.preventionTip,
                              style: TextStyle(color: textColor, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Section widget for symptoms and solutions
class _SectionWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<String> items;
  final bool isNumbered;
  final bool isDark;

  const _SectionWidget({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.items,
    this.isNumbered = false,
    this.isDark = false,
  });

  @override
  Widget build(BuildContext context) {
    final textColor = isDark ? Colors.white : AppColors.textPrimary;
    final subtextColor = isDark ? Colors.white70 : AppColors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 18),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: textColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isNumbered ? '${index + 1}.' : '•',
                  style: TextStyle(
                    color: subtextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      color: subtextColor,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}

/// Urgency levels for tips
enum TipUrgency { high, medium, low }

/// Model for car tip
class CarTip {
  final String category;
  final String title;
  final TipUrgency urgency;
  final List<String> symptoms;
  final List<String> solutions;
  final String preventionTip;

  CarTip({
    required this.category,
    required this.title,
    required this.urgency,
    required this.symptoms,
    required this.solutions,
    required this.preventionTip,
  });
}

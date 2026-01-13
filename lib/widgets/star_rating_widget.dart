import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Reusable star rating widget for displaying and inputting ratings
class StarRatingWidget extends StatelessWidget {
  final int rating;
  final int maxRating;
  final double starSize;
  final bool isInteractive;
  final ValueChanged<int>? onRatingChanged;
  final Color activeColor;
  final Color inactiveColor;

  const StarRatingWidget({
    super.key,
    required this.rating,
    this.maxRating = 5,
    this.starSize = 28,
    this.isInteractive = false,
    this.onRatingChanged,
    this.activeColor = AppColors.ratingYellow,
    this.inactiveColor = const Color(0xFFE0E0E0),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(maxRating, (index) {
        final starNumber = index + 1;
        final isFilled = starNumber <= rating;

        return GestureDetector(
          onTap: isInteractive && onRatingChanged != null
              ? () => onRatingChanged!(starNumber)
              : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Icon(
              isFilled ? Icons.star : Icons.star_border,
              size: starSize,
              color: isFilled ? activeColor : inactiveColor,
            ),
          ),
        );
      }),
    );
  }
}

/// Interactive star rating input widget with animation
class StarRatingInput extends StatefulWidget {
  final int initialRating;
  final ValueChanged<int> onRatingChanged;
  final double starSize;

  const StarRatingInput({
    super.key,
    this.initialRating = 0,
    required this.onRatingChanged,
    this.starSize = 40,
  });

  @override
  State<StarRatingInput> createState() => _StarRatingInputState();
}

class _StarRatingInputState extends State<StarRatingInput> {
  late int _currentRating;

  @override
  void initState() {
    super.initState();
    _currentRating = widget.initialRating;
  }

  @override
  void didUpdateWidget(StarRatingInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialRating != oldWidget.initialRating) {
      _currentRating = widget.initialRating;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final starNumber = index + 1;
        final isFilled = starNumber <= _currentRating;

        return GestureDetector(
          onTap: () {
            setState(() {
              _currentRating = starNumber;
            });
            widget.onRatingChanged(starNumber);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.all(4),
            child: Icon(
              isFilled ? Icons.star : Icons.star_border,
              size: widget.starSize,
              color: isFilled ? AppColors.ratingYellow : Colors.grey[400],
            ),
          ),
        );
      }),
    );
  }
}

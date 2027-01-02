// Member 4 (Task 4) | Screen 15 | Widgets p. 26 (L23) | Open directions to the customer.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class DirectionsButton extends StatelessWidget
{
  // Callback when the user taps the get directions button
  final VoidCallback onPressed;

  const DirectionsButton({
    super.key,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context)
  {
    return SizedBox
    (
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        icon: const Icon(Icons.directions_outlined, size: 20),
        label: Text(
          'Get directions',
          style: AppTextStyles.button.copyWith(
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

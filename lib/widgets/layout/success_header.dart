// Joanne (Task 2) | Screens 4, 17 | Widgets pp. 15, 28 (L33) | Confirmation icon, title and message. | Shared with Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class SuccessHeader extends StatelessWidget
{
  final String title;
  final String message;

  const SuccessHeader({
    super.key,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context)
  {
    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: const BoxDecoration(
            color: AppColors.success,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check,
            color: AppColors.white,
            size: 40,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          title,
          style: AppTextStyles.heading,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          message,
          style: AppTextStyles.description,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

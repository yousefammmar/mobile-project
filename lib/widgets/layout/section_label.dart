// Joanne (Task 2) | Screens 2, 5–7, 9, 11, 14, 17–19 | Widgets pp. 12–13, 16–18, 20, 22, 25, 28–30 (L4, L40) | Section headings and day labels for job history. | Shared with Yousef, Member 3, Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class SectionLabel extends StatelessWidget
{
  final String title;

  const SectionLabel({super.key, required this.title});

  @override
  Widget build(BuildContext context)
  {
    // Render uppercase section title with subtle styling
    return Text(
      title.toUpperCase(),
      style: AppTextStyles.label.copyWith(
        color: AppColors.toggleGrey,
        letterSpacing: 1.2,
      ),
    );
  }
}

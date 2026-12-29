// Member 3 (Task 3) | Screens 5–6, 8–12, 14–16, 18 | Widgets pp. 16–17, 19–23, 25–27, 29 (L10) | Display request status or mechanic availability. | Shared with Joanne, Member 4

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../models/request_status.dart';


class StatusChip extends StatelessWidget
{
  final String status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context)
  {
    final key = status.trim().toLowerCase().replaceAll(' ', '_');
    const grey = Color(0xFF555B66);
    const amber = Color(0xFF864600);
    const blue = Color(0xFF245589);

    final (label, background, ink) = switch(key)
    {
      'new' => ('New', AppColors.lightGrey, grey),
      'assigned' => ('Assigned', AppColors.lightBlue, blue),
      'in_progress' => ('In progress', AppColors.lightAmber, amber),
      'completed' => ('Completed', AppColors.lightGreen, AppColors.success),
      'available' => ('Available', AppColors.lightGreen, AppColors.success),
      'on_job' || 'on_a_job' => ('On a job', AppColors.lightAmber, amber),
      'off_today' => ('Off today', AppColors.lightGrey, grey),
      _ => ('Unknown', AppColors.lightGrey, grey),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 6, color: ink),
            const SizedBox(width: 5),
            Flexible(child: Text(label, style: AppTextStyles.status.copyWith(color: ink))),
          ],
        ),
      ),
    );
  }
}
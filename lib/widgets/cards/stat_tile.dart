// Member 3 (Task 3) | Screen 8 | Widgets p. 19 (L26) | New, in-progress and completed job counts.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';


class StatTile extends StatelessWidget
{
  //Tile Information
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  //Constructor
  const StatTile({
    super.key,
    required this.label,
    required this.count,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context)
  {
    //Tile Color
    final color = selected ? AppColors.white : AppColors.ink;

    //Statistics Card
    return Card(
      color: selected ? AppColors.ink : AppColors.white,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        //Open Filtered Requests
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //Request Count
              Text(
                '$count',
                style: AppTextStyles.heading.copyWith(color: color),
              ),
              const SizedBox(height: 6),

              //Status Label
              Text(
                label,
                style: AppTextStyles.body.copyWith(
                  fontSize: 14,
                  height: 1.25,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

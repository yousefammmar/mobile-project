// Member 3 (Task 3) | Screens 1, 5, 8–16, 18, 20–21 | Widgets pp. 11, 16, 19–27, 29, 31–32 (L3) | Large page title with optional supporting text and action. | Shared with Yousef, Joanne, Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class PageHeading extends StatelessWidget
{
  //Heading Information
  final String title;
  final String? subtitle;
  final Widget? trailing;

  //Constructor
  const PageHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context)
  {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            //Page Title
            Expanded(
              child: Text(
                title,
                style: AppTextStyles.heading,
              ),
            ),

            //Optional Action
            if(trailing != null) ...[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),

        //Optional Description
        if(subtitle != null && subtitle!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),

          Text(
            subtitle!,
            style: AppTextStyles.description,
          ),
        ],
      ],
    );
  }
}
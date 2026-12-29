// Member 3 (Task 3) | Screens 6, 11–12 | Widgets pp. 17, 22–23 (L11) | Mechanic identity, subtitle and optional action or status. | Shared with Joanne

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../avatar.dart';
import '../status_chip.dart';


class PersonCard extends StatelessWidget
{
  final String fullName;
  final String subtitle;
  final String? status;
  final Widget? trailing;
  final VoidCallback? onTap;

  const PersonCard({
    super.key,
    required this.fullName,
    required this.subtitle,
    this.status,
    this.trailing,
    this.onTap,
  }) : assert(status == null || trailing == null);

  @override
  Widget build(BuildContext context)
  {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Avatar(
          fullName: fullName,
          size: 44,
          backgroundColor: const Color(0xFFE9E5DA),
          textColor: AppColors.ink,
        ),
        title: Text(fullName, style: AppTextStyles.title),
        subtitle: Text(subtitle, style: AppTextStyles.small),
        trailing: trailing ?? (status == null ? null : StatusChip(status: status!)),
      ),
    );
  }
}
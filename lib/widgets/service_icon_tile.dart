// Joanne (Task 2) | Screens 1–2, 5, 8, 10, 13–14, 17–18 | Widgets pp. 11–13, 16, 19, 21, 24–25, 28–29 (L6) | Service icon on a rounded background. | Shared with Member 3, Member 4

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/utils/service_icons.dart';

class ServiceIconTile extends StatelessWidget
{
  final String serviceKey;
  final double size;

  const ServiceIconTile({
    super.key,
    required this.serviceKey,
    this.size = 48,
  });

  @override
  Widget build(BuildContext context)
  {
    // Get corresponding icon for the service key
    final icon = ServiceIcons.getIcon(serviceKey);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.peach,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        icon,
        color: AppColors.primary,
        size: size * 0.55,
      ),
    );
  }
}

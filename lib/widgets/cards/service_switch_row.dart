// Member 3 (Task 3) | Screen 13 | Widgets p. 24 (L8, L29) | Service entry with an availability switch.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/duration_formatter.dart';
import '../../models/service.dart';
import '../service_icon_tile.dart';


class ServiceSwitchRow extends StatelessWidget
{
  final Service service;
  final ValueChanged<bool>? onChanged;
  final Widget? leading;

  const ServiceSwitchRow({
    super.key,
    required this.service,
    required this.onChanged,
    this.leading,
  });

  //The caller can supply Joanne's shared icon tile when available.
  static const icons = {
    'oil': Icons.water_drop_outlined,
    'tyre': Icons.tire_repair,
    'battery': Icons.battery_charging_full,
    'brake': Icons.album_outlined,
    'wash': Icons.auto_awesome_outlined,
    'ac': Icons.ac_unit,
  };

  @override
  Widget build(BuildContext context)
  {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SwitchListTile(
        secondary: leading ?? Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.peach,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            icons[service.icon] ?? Icons.build_outlined,
            color: AppColors.primary,
          ),
        ),
        title: Text(service.name, style: AppTextStyles.title),
        subtitle: Text(service.durationLabel, style: AppTextStyles.small),
        activeTrackColor: AppColors.primary,
        activeThumbColor: AppColors.white,
        value: service.enabled,
        onChanged: onChanged,
      ),
    );
  }
}
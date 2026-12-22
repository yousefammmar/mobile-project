// Yousef (Task 1) | Screens 1, 20 | Widgets pp. 11, 31 (L38) | Torque Auto Care name and wrench symbol. | Shared with Joanne

import 'package:flutter/material.dart';
import 'package:torque_auto_care/widgets/torque_logo.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
class LogoLockup extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        TorqueLogo(size: 40),
        SizedBox(width: 12),
        Text(
          'Torque Auto Care',
          style: AppTextStyles.logo,
        ),
      ],
    );
  }
}
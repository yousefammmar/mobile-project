// Yousef (Task 1) | Screens 1, 6–7, 9, 11–12, 19 | Widgets pp. 11, 17–18, 20, 22–23, 30 (L11) | Initials for profiles, account links and mechanic cards. | Shared with Joanne, Member 3

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/initials.dart';
import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/initials.dart';

class Avatar extends StatelessWidget
{
  //Avatar Information
  final String fullName;
  final double size;
  final Color backgroundColor;
  final Color textColor;

  //Constructor
  const Avatar
  ({
    super.key,
    required this.fullName,
    this.size = 48,
    this.backgroundColor = AppColors.peach,
    this.textColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context)
  {
    //Generate Initials
    final String initials = Initials.generate(fullName);

    return CircleAvatar
    (
      radius: size / 2,
      backgroundColor: backgroundColor,

      child: initials.isEmpty

          //Default User Icon
          ? Icon
          (
            Icons.person_outline,
            color: textColor,
            size: size * 0.5,
          )

          //User Initials
          : Text
          (
            initials,
            style: AppTextStyles.title.copyWith(
              color: textColor,
              fontSize: size * 0.36,
              fontWeight: FontWeight.w700,
            ),
          ),
    );
  }
}
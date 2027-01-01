// Member 4 (Task 4) | Screens 3, 6, 12, 14–15 | Widgets pp. 14, 17, 23, 25–26 (L24) | Close the calendar, call, add a mechanic or open a job. | Shared with Joanne, Member 3

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

// IMPORTS

class RoundIconButton extends StatelessWidget
{
  //Variables
  final IconData icon;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color iconColor;
  final double size;
  final double iconSize;
  final String tooltip;
  
  // Constructor
  const RoundIconButton
  (
    {
      super.key, 
      required this.icon, 
      required this.onPressed, 
      required this.tooltip,
      this.backgroundColor = AppColors.peach, 
      this.iconColor = AppColors.primary, 
      this.size = 44, 
      this.iconSize = 20
    }
  );

  // عنا اربع استخدامات لهاي الكبسة
  // الاتصال بالميكانيكي او العميل
  // اضافة ميكانيكي جديد
  // فتح تفاصيل الشغل
  // وتسكير الكالندر

  // عشان هيك خلينا اللون والايقونة والحجم
  // يتغيروا حسب الصفحة اللي بنستخدمها فيها

  // BUTTON DESIGN SECTION

  @override
  Widget build(BuildContext context) {
    return Tooltip
    (
      //Button Description
      message: tooltip,

      //Text Style
      textStyle: AppTextStyles.small.copyWith(
        color: AppColors.white,
      ),

      //Tooltip Design
      decoration: BoxDecoration
      (
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(10),
      ),

      child: IconButton
      (
        //Button Action
        onPressed: onPressed, 
        //Button Design
        style: IconButton.styleFrom
        (
          backgroundColor: backgroundColor,
          foregroundColor: iconColor,
          disabledBackgroundColor: AppColors.lightGrey,
          disabledForegroundColor: AppColors.toggleGrey,
          padding: EdgeInsets.zero,
          minimumSize: Size.zero,
          fixedSize: Size(size, size),
          shape: const CircleBorder(),
        ),
        //Button icon
        icon: Icon 
        (
          icon, 
          size: iconSize,
        ),
      ) ,
    );
  }


}
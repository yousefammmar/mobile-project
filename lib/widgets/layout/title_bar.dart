// Joanne (Task 2) | Screens 2, 6, 9, 11, 15–16, 21 | Widgets pp. 12–13, 17, 20, 22, 26–27, 32 (L2) | Centred title, back button and optional status. | Shared with Yousef, Member 3, Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../buttons/round_back_button.dart';
import '../status_chip.dart';
//_________________________IMPORTS_________________________

class TitleBar extends StatelessWidget
{
  //Variables
  final String title;
  final String? status;
  final VoidCallback? onBack;


  //Constructor
  const TitleBar
  ({
    super.key,
    required this.title,
    this.status,
    this.onBack,
  });

  // Build Section 
  @override
  Widget build (context)
  {
    return SizedBox
    (
      height: 56,
      child:
      NavigationToolbar
      (
        //Center Page Title
        centerMiddle: true,
        //Spacing Between Elements
        middleSpacing: 8,
        //Back Button Section
        leading: RoundBackButton
        (
          onPressed: onBack,
        ),
        

        //Title Section
        middle: Text
        (
          title,

          style: AppTextStyles.title.copyWith(
            color: AppColors.ink,
          ),

          textAlign: TextAlign.center,

          maxLines: 1,

          overflow: TextOverflow.ellipsis,
        ),
        // STATUS SECTION

        trailing: status != null
            ? StatusChip(
                status: status!,
              )
            : null,
      )
    );
  }
    // هون بنستخدم NavigationToolbar
  // عشان نرتب العناصر الموجودة باعلى الصفحة

  // على اليسار كبسة الرجوع
  // بالنص عنوان الصفحة
  // وعلى اليمين حالة الطلب اذا كانت موجودة

  // وخلينا حالة الطلب وفنكشن الرجوع اختياريات
  // عشان نقدر نستخدم نفس الويدجت باكثر من صفحة
}
// Joanne (Task 2) | Screens 2, 6, 9, 11, 15–16, 21 | Widgets pp. 12–13, 17, 20, 22, 26–27, 32 (L1) | Circular back control for detail and form pages. | Shared with Yousef, Member 3, Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'round_icon_button.dart';
//_________________________IMPORTS_________________________

class RoundBackButton extends StatelessWidget
{
  // Variables
  final VoidCallback? onPressed;
  // Constructor
  const RoundBackButton({super.key, this.onPressed});
  // Navigation 
  
  // Return to Previos Screen
  void goBack(BuildContext context)
  {
    //Check Custom Navigation
    if(onPressed != null)
    {
      onPressed!();
      return;
    }
    // Default Navigation
    Navigator.maybePop(context);
  }
  // هون بنتأكد اذا الصفحة معطيتنا
  // فنكشن خاصة للرجوع بنستخدمها

  // واذا ما اعطتنا بنرجع للصفحة السابقة
  // باستخدام النافيجيتر

  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return RoundIconButton
    (
      //Back Icon
      icon: Icons.arrow_back_ios_new_rounded,

      //Navigation Action
      onPressed: ()
      {
        goBack(context);
      },

      //Button Styling
      backgroundColor: AppColors.white,
      iconColor: AppColors.ink,

      //Button Size
      size: 44,
      iconSize: 18,

      //Accessibility
      tooltip: 'Back',
    );
  }

}
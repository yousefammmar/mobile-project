// Yousef (Task 1) | Screens 7, 19 | Widgets pp. 18, 30 (L36) | Profile settings and sign-out actions.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class MenuRow extends StatelessWidget
{
  //Menu Information
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool isSignOut;
  final bool showDivider;

  //Constructor
  const MenuRow
  ({
    super.key,
    required this.icon,
    required this.title,
    this.onTap,
    this.trailing,
    this.isSignOut = false,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context)
  {
    //Menu Color
    final Color menuColor = isSignOut
        ? AppColors.primary
        : AppColors.ink;

    return Column
    (
      children:
      [
        //Menu Button
        InkWell
        (
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),

          child: Padding
          (
            padding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 16,
            ),

            child: Row
            (
              children:
              [
                //Menu Icon
                Icon
                (
                  icon,
                  color: menuColor,
                  size: 24,
                ),

                SizedBox(width: 14),

                //Menu Title
                Expanded
                (
                  child: Text
                  (
                    title,
                    style: AppTextStyles.title.copyWith(
                      color: menuColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                //Custom Widget or Arrow
                if(trailing != null)
                  trailing!
                else if(!isSignOut)
                  Icon
                  (
                    Icons.chevron_right,
                    color: AppColors.toggleGrey,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),

        //Divider
        if(showDivider)
          Divider
          (
            height: 1,
            thickness: 1,
            indent: 16,
            endIndent: 16,
            color: AppColors.lightGrey,
          ),
      ],
    );
  }
}
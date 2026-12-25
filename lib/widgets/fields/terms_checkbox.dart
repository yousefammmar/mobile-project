// Yousef (Task 1) | Screen 21 | Widgets p. 32 (L19) | Consent to the terms and privacy policy.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../text_link.dart';
// _______ IMPORTS _______

class TermsCheckbox extends StatelessWidget
{
  final bool value;
  final ValueChanged<bool>onChanged;

  const TermsCheckbox
  (
    {
      super.key,
      required this.value, 
      required this.onChanged
    }
  );

  @override
  Widget build(context)
  {
    return Row
    (
      crossAxisAlignment:CrossAxisAlignment.center,
      children: 
      [
        //Check Box
        Checkbox
        (
          value: value, 
          activeColor: AppColors.primary,
          checkColor: AppColors.white,
          shape: RoundedRectangleBorder
          (
            borderRadius: BorderRadius.circular(5)
          ),
          onChanged: (newValue)
          {
            onChanged(newValue??value);
          },
        ),
        Expanded
        (
          child: Text.rich
          (
            TextSpan
            (
              style: AppTextStyles.body,

              children:
              [
                TextSpan(
                  text: 'I agree to the ',
                ),

                TextSpan(
                  text: 'Terms',
                  style: AppTextStyles.link,
                ),

                TextSpan(
                  text: ' and ',
                ),

                TextSpan(
                  text: 'Privacy Policy',
                  style: AppTextStyles.link,
                ),

                TextSpan(
                  text: '.',
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
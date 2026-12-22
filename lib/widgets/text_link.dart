// Yousef (Task 1) | Screens 7–8, 20–21 | Widgets pp. 18–19, 31–32 (L37) | Account, vehicle, dashboard and policy links. | Shared with Member 3

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

class TextLink extends StatelessWidget
{
  final String text;
  final VoidCallback onPressed;

  const TextLink
  (
    {
      super.key, 
      required this.text, 
      required this.onPressed
    }
  );

  @override 
  Widget build(context)
  {
    return TextButton
    (
      onPressed: onPressed, 
      style:TextButton.styleFrom
      (
        padding: EdgeInsets.zero,
        alignment:Alignment.centerLeft,
      ),
      child: Text
      (
        text,
        style:AppTextStyles.link
      )
    );
  }
}
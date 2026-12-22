// Yousef (Task 1) | Screens 2–3, 9, 13, 15, 17, 20–21 | Widgets pp. 12–14, 20, 24, 26, 28, 31–32 (L20) | Main action button for forms and task actions. | Shared with Joanne, Member 3, Member 4


import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

class PrimaryButton extends StatelessWidget
{
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryButton
  ({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context)
  {
    return SizedBox
    (
      width: double.infinity,

      child: ElevatedButton
      (
        onPressed: isLoading ? null : onPressed,

        child: isLoading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: AppColors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(text),
      ),
    );
  }
}
// Member 3 (Task 3) | Screens 5–6, 8–12, 14–16, 18 | Widgets pp. 16–17, 19–23, 25–27, 29 (L10) | Display request status or mechanic availability. | Shared with Joanne, Member 4

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';

//_________________________IMPORTS_________________________

class StatusChip extends StatelessWidget
{
  //Variables
  final String status;

  //Constructor
  const StatusChip({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context)
  {
    //Format Status
    final key = status.trim().toLowerCase().replaceAll(' ', '_');

    //Status Colors
    const grey = Color(0xFF555B66);
    const amber = Color(0xFF864600);
    const blue = Color(0xFF245589);

    //Overdue Colors
    const red = Color(0xFFB42318);
    const lightRed = Color(0xFFFEE4E2);

    //Get Status Information
    final (label, background, ink) = switch(key)
    {
      //Request Status
      'new' => ('New', AppColors.lightGrey, grey),
      'assigned' => ('Assigned', AppColors.lightBlue, blue),
      'in_progress' => ('In progress', AppColors.lightAmber, amber),
      'completed' => ('Completed', AppColors.lightGreen, AppColors.success),
      'overdue' => ('Overdue', lightRed, red),

      //Mechanic Availability
      'available' => ('Available', AppColors.lightGreen, AppColors.success),
      'on_job' || 'on_a_job' => ('On a job', AppColors.lightAmber, amber),
      'off_today' => ('Off today', AppColors.lightGrey, grey),

      //Unknown Status
      _ => ('Unknown', AppColors.lightGrey, grey),
    };


    // هون حسب حالة الطلب بنحدد النص
    // ولون الخلفية ولون الكتابة

    // اذا الطلب انتهى موعده بنعرضه باللون الاحمر
    // عشان يكون واضح للمستخدم انه لازم يعمل طلب جديد


    //Status Chip Design
    return DecoratedBox
    (
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
      ),

      child: Padding
      (
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),

        child: Row
        (
          mainAxisSize: MainAxisSize.min,

          children:
          [
            //Status Indicator
            Icon(
              Icons.circle,
              size: 6,
              color: ink,
            ),

            const SizedBox(width: 5),

            //Status Text
            Flexible
            (
              child: Text(
                label,

                style: AppTextStyles.status.copyWith(
                  color: ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
// Member 4 (Task 4) | Screens 6, 16 | Widgets pp. 17, 27 (L34) | Completed service banner and running job timer display. | Shared with Joanne

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/duration_formatter.dart';
// IMPORTS

class StatusBanner extends StatelessWidget
{
  // Variable
  final String title;
  final String subtitle;
  final String? duration;
  final bool completed;

  // Constructor
  const StatusBanner
  (
    {
      super.key, 
      required this.title, 
      required this.subtitle, 
      this.duration, 
      required this.completed
    }
  );
  
  // عنا حالتين لهاد البانر
  // الاولى لما الميكانيكي يخلص الشغل
  // والثانية لما يكون لسا بشتغل على السيارة

  // بناء على قيمة completed
  // بنحدد اللون والتصميم اللي بدنا نعرضه
  
  // Build Section

  @override
  Widget build(context)
  {
    return Container
    (
      width:double.infinity,

      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration
      (
        color: completed? AppColors.lightGreen: AppColors.lightAmber,
        borderRadius: BorderRadius.circular(20)
      ),
      child: completed
          ? completedBanner()
          : progressBanner(),
    );
  }


  // COMPLETED SECTION

  //Service Completed Banner
  Widget completedBanner()
  {
    return Row
    (
      children:
      [
        //Success Icon
        const CircleAvatar
        (
          radius: 22,
          backgroundColor: AppColors.success,

          child: Icon
          (
            Icons.check,
            color: AppColors.white,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        //Service Information
        Expanded
        (
          child: Column
          (
            crossAxisAlignment: CrossAxisAlignment.start,
            children:
            [
              //Title
              Text
              (
                title,
                style: AppTextStyles.title.copyWith(
                  color: AppColors.success,
                  fontSize: 20,
                ),
              ),
              const SizedBox(height: 4),
              //Subtitle
              Text
              (
                subtitle,
                style: AppTextStyles.small.copyWith(
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  // PROGRESS SECTION

  //Service In Progress Banner
  Widget progressBanner()
  {
    //Timer Text Color
    const timerColor = Color(0xFF603400);
    return Column
    (
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
      [
        //Timer Icon and Title
        Row
        (
          children:
          [
            const Icon
            (
              Icons.schedule,
              color: timerColor,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded
            (
              child: Text
              (
                title,
                style: AppTextStyles.label.copyWith(
                  color: timerColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        //Service Duration
        Text
        (
          duration ?? '0 min',
          style: AppTextStyles.heading.copyWith(
            color: timerColor,
            fontSize: 40,
          ),
        ),
        const SizedBox(height: 4),
        //Start Time
        Text
        (
          subtitle,
          style: AppTextStyles.body.copyWith(
            color: timerColor,
          ),
        ),
      ],
    );
  }
}
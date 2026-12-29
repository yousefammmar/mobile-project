// Member 3 (Task 3) | Screen 9 | Widgets p. 20 (L28) | Mechanic selection, availability and workload.

import 'package:flutter/material.dart';
import 'package:torque_auto_care/models/user_role.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/app_user.dart';
import '../avatar.dart';
class MechanicSelectCard extends StatelessWidget
{
  final AppUser mechanic;
  final DateTime requestedDay;
  final String dayLabel;
  final int jobCount;
  final bool selected;
  final VoidCallback onTap;

  const MechanicSelectCard({
    super.key,
    required this.mechanic,
    required this.requestedDay,
    required this.dayLabel,
    required this.jobCount,
    required this.selected,
    required this.onTap,
  }) : assert(jobCount >= 0);

  //Use the appointment's local calendar day. offUntil is the return date.
  static bool availableOn(AppUser mechanic, DateTime day)
  {
    if(!mechanic.active || mechanic.role != UserRole.mechanic) return false;
    if(mechanic.offUntil == null) return true;

    final back = DateTime.tryParse(mechanic.offUntil!);
    if(back == null) return false;
    return !DateUtils.dateOnly(day).isBefore(DateUtils.dateOnly(back));
  }

  @override
  Widget build(BuildContext context)
  {
    if(!availableOn(mechanic, requestedDay)) return const SizedBox.shrink();

    final jobs = jobCount == 0 ? 'No jobs' :
        jobCount == 1 ? '1 job' : '$jobCount jobs';

    return Semantics(
      selected: selected,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.lightGrey,
            width: selected ? 2 : 1,
          ),
        ),
        child: ListTile(
          onTap: onTap,
          leading: Avatar(
            fullName: mechanic.fullName,
            size: 40,
            backgroundColor: const Color(0xFFE9E5DA),
            textColor: AppColors.ink,
          ),
          title: Text(mechanic.fullName, style: AppTextStyles.title),
          subtitle: Text('$jobs on $dayLabel', style: AppTextStyles.small),
          trailing: Icon(
            selected ? Icons.check_circle : Icons.radio_button_unchecked,
            color: selected ? AppColors.primary : AppColors.toggleGrey,
          ),
        ),
      ),
    );
  }
}
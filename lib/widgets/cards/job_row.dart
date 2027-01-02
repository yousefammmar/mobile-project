// Member 4 (Task 4) | Screens 14, 17–18 | Widgets pp. 25, 28–29 (L9) | Later jobs, the next job and completed history entries.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../service_icon_tile.dart';
import '../status_chip.dart';

class JobRow extends StatelessWidget
{
  final ServiceRequest job;
  final VoidCallback? onTap;
  final bool showCompletedTime;

  const JobRow({
    super.key,
    required this.job,
    this.onTap,
    this.showCompletedTime = false,
  });

  @override
  Widget build(BuildContext context)
  {
    // Format subtitle based on whether it is history or scheduled job
    final subtitle = showCompletedTime && job.completedAt != null
        ? 'Finished at ${DateFormatter.appointmentTime(job.completedAt!.toDate())}'
        : '${DateFormatter.appointmentTime(job.preferredAt.toDate())} · ${job.vehicle.make} ${job.vehicle.model}';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: ServiceIconTile(serviceKey: job.serviceIcon, size: 44),
        title: Text(
          job.serviceName,
          style: AppTextStyles.title,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: AppTextStyles.small,
          ),
        ),
        trailing: showCompletedTime
            ? const Icon(Icons.chevron_right, color: AppColors.toggleGrey)
            : StatusChip(status: job.status.value),
      ),
    );
  }
}

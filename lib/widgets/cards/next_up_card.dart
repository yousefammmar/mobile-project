// Member 4 (Task 4) | Screen 14 | Widgets p. 25 (L35) | First job of the day with an open-job button.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../buttons/round_icon_button.dart';
import '../layout/section_label.dart';
import '../status_chip.dart';
import '../service_icon_tile.dart';

class NextUpCard extends StatelessWidget
{
  final ServiceRequest job;
  final VoidCallback onTap;

  const NextUpCard({
    super.key,
    required this.job,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context)
  {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Heading
        const SectionLabel(title: 'NEXT UP'),
        const SizedBox(height: 10),
        // Next Job Card
        Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Service Icon Tile
                      ServiceIconTile(serviceKey: job.serviceIcon, size: 48),
                      const SizedBox(width: 12),
                      // Service and Customer Name
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              job.serviceName,
                              style: AppTextStyles.title,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              job.customerName,
                              style: AppTextStyles.small,
                            ),
                          ],
                        ),
                      ),
                      // Status Chip
                      StatusChip(status: job.status.value),
                    ],
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Divider(height: 1),
                  ),
                  // Time, Car and Arrow Button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 16, color: AppColors.toggleGrey),
                          const SizedBox(width: 6),
                          Text(
                            DateFormatter.appointmentTime(job.preferredAt.toDate()),
                            style: AppTextStyles.small,
                          ),
                          const SizedBox(width: 16),
                          const Icon(Icons.directions_car_outlined, size: 16, color: AppColors.toggleGrey),
                          const SizedBox(width: 6),
                          Text(
                            '${job.vehicle.make} ${job.vehicle.model}',
                            style: AppTextStyles.small,
                          ),
                        ],
                      ),
                      RoundIconButton(
                        icon: Icons.arrow_forward_ios,
                        onPressed: onTap,
                        tooltip: 'Open job',
                        size: 36,
                        iconSize: 16,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

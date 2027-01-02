// Member 4 (Task 4) | Screen 18 | Widgets p. 29 | Firebase p. 10 | Completed job history grouped by day.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/job_row.dart';
import '../../widgets/layout/section_label.dart';

class HistoryScreen extends StatelessWidget
{
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context)
  {
    final RequestService requestService = RequestService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<List<ServiceRequest>>(
          stream: requestService.watchMechanicHistory(),
          builder: (context, snapshot)
          {
            if (snapshot.connectionState == ConnectionState.waiting)
            {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }

            if (snapshot.hasError)
            {
              return const Center(child: Text('Unable to load history'));
            }

            final jobs = snapshot.data ?? <ServiceRequest>[];

            if (jobs.isEmpty)
            {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 100),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.history_outlined,
                        size: 60,
                        color: AppColors.toggleGrey,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No completed jobs',
                        style: AppTextStyles.title,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Your completed jobs will appear here.',
                        style: AppTextStyles.small,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              );
            }

            final Map<String, List<ServiceRequest>> groupedJobs = {};
            for (final job in jobs)
            {
              final day = job.preferredDay;
              groupedJobs.putIfAbsent(day, () => []).add(job);
            }

            final sortedDays = groupedJobs.keys.toList()
              ..sort((a, b) => b.compareTo(a));

            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              children: [
                Text(
                  'History',
                  style: AppTextStyles.heading,
                ),
                const SizedBox(height: 6),
                Text(
                  '${jobs.length} completed ${jobs.length == 1 ? 'job' : 'jobs'}',
                  style: AppTextStyles.description,
                ),
                const SizedBox(height: 20),
                for (final day in sortedDays) ...[
                  SectionLabel(title: day),
                  const SizedBox(height: 10),
                  for (final job in groupedJobs[day]!) ...[
                    JobRow(
                      job: job,
                      showCompletedTime: true,
                      onTap: () {},
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 16),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

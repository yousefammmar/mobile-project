// Member 4 (Task 4) | Screen 18 | Widgets p. 29 | Firebase p. 10 | Completed job history grouped by day.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/job_row.dart';
import '../../widgets/layout/section_label.dart';

//_________________________IMPORTS_________________________

class HistoryScreen extends StatelessWidget
{
  const HistoryScreen({super.key});


  // BUILD SECTION
  // Streams and displays the mechanic's completed job history grouped chronologically by day

  @override
  Widget build(BuildContext context)
  {
    // Request service instance to stream completed mechanic jobs from Firestore
    final RequestService requestService = RequestService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        // StreamBuilder listens to live updates for completed history
        child: StreamBuilder<List<ServiceRequest>>(
          stream: requestService.watchMechanicHistory(),
          builder: (context, snapshot)
          {
            // Loading State: Display centered progress indicator
            if (snapshot.connectionState == ConnectionState.waiting)
            {
              return const Center(child: CircularProgressIndicator(color: AppColors.primary));
            }

            // Error State Fallback
            if (snapshot.hasError)
            {
              return const Center(child: Text('Unable to load history'));
            }

            // Extract completed jobs list
            final jobs = snapshot.data ?? <ServiceRequest>[];

            // Empty State: Display empty history illustration and text if no jobs completed yet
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

            // Group completed jobs by day (preferredDay)
            final Map<String, List<ServiceRequest>> groupedJobs = {};
            for (final job in jobs)
            {
              final day = job.preferredDay;
              groupedJobs.putIfAbsent(day, () => []).add(job);
            }

            // Sort days from newest to oldest
            final sortedDays = groupedJobs.keys.toList()
              ..sort((a, b) => b.compareTo(a));

            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              children: [
                // Page Heading Title
                Text(
                  'History',
                  style: AppTextStyles.heading,
                ),
                const SizedBox(height: 6),

                // Total Completed Job Count Subtitle
                Text(
                  '${jobs.length} completed ${jobs.length == 1 ? 'job' : 'jobs'}',
                  style: AppTextStyles.description,
                ),
                const SizedBox(height: 20),

                // Render each day group with section heading and job rows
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

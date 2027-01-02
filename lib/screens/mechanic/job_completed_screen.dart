// Member 4 (Task 4) | Screen 17 | Widgets p. 28 | Firebase p. 10 | Job completed summary, elapsed time, next job offer, and return to jobs action.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/duration_formatter.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/job_row.dart';
import '../../widgets/cards/summary_card.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/success_header.dart';
import 'job_screen.dart';

//_________________________IMPORTS_________________________

class JobCompletedScreen extends StatelessWidget
{
  // Document ID of the completed service request from Firestore
  final String requestId;

  const JobCompletedScreen({
    super.key,
    required this.requestId,
  });


  // BUILD SECTION
  // Fetches completed job data and displays the success summary along with the next available job

  @override
  Widget build(BuildContext context)
  {
    // Request service instance to fetch completed job timestamps and mechanic jobs stream
    final RequestService requestService = RequestService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        // StreamBuilder listens to live updates for the completed request
        child: StreamBuilder<ServiceRequest?>(
          stream: requestService.watchRequest(requestId),
          builder: (context, snapshot)
          {
            // Loading State: Display centered progress indicator
            if (snapshot.connectionState == ConnectionState.waiting)
            {
              return const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            // Fallback if request is not found
            final job = snapshot.data;
            if (job == null)
            {
              return const Scaffold(
                body: Center(
                  child: Text('Job summary could not be found.'),
                ),
              );
            }

            // Calculate total elapsed work duration between start time and completion time
            Duration elapsed = Duration.zero;
            if (job.startedAt != null && job.completedAt != null)
            {
              elapsed = job.completedAt!.toDate().difference(job.startedAt!.toDate());
            }

            return StreamBuilder<List<ServiceRequest>>(
              stream: requestService.watchMechanicJobs(),
              builder: (context, jobsSnapshot)
              {
                // Find the next assigned job for this mechanic (excluding the current completed job)
                final mechanicJobs = jobsSnapshot.data ?? <ServiceRequest>[];
                ServiceRequest? nextJob;
                try
                {
                  nextJob = mechanicJobs.firstWhere(
                    (j) => j.id != requestId && j.status == RequestStatus.assigned,
                  );
                }
                catch (e)
                {
                  nextJob = null;
                }

                return ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 20),

                    // Success Confirmation Header (Green check icon and heading)
                    const SuccessHeader(
                      title: 'Job completed',
                      message: 'Service has been successfully completed and recorded.',
                    ),
                    const SizedBox(height: 32),

                    // Summary Card displaying start time, finish time, and total elapsed duration
                    SummaryCard(
                      rows: [
                        SummaryRow(
                          label: 'Started at',
                          value: job.startedAt != null ? DateFormatter.appointmentTime(job.startedAt!.toDate()) : 'N/A',
                        ),
                        SummaryRow(
                          label: 'Finished at',
                          value: job.completedAt != null ? DateFormatter.appointmentTime(job.completedAt!.toDate()) : 'N/A',
                        ),
                        SummaryRow(
                          label: 'Total time',
                          value: DurationFormatter.formatDuration(elapsed),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Next Job Offer Section (Displayed only if an assigned next job exists)
                    if (nextJob != null) ...[
                      const SectionLabel(title: 'NEXT JOB'),
                      const SizedBox(height: 10),
                      JobRow(
                        job: nextJob,
                        onTap: ()
                        {
                          // Navigate directly to the next job's workspace when tapped
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => JobScreen(requestId: nextJob!.id),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 24),
                    ],

                    // Return Action Button to go back to the mechanic jobs dashboard
                    PrimaryButton(
                      text: 'Back to jobs',
                      onPressed: ()
                      {
                        // Pop back to the root mechanic jobs screen
                        Navigator.of(context).popUntil((route) => route.isFirst);
                      },
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

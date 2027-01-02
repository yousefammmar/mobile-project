// Member 4 (Task 4) | Screens 15–16 | Widgets pp. 26–27 | Firebase pp. 7, 10 | Assigned job (Screen 15) and in-progress view with live timer and completion actions (Screen 16).

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/duration_formatter.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/launcher_service.dart';
import '../../services/request_service.dart';
import '../../widgets/buttons/directions_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/round_icon_button.dart';
import '../../widgets/buttons/success_button.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/status_banner.dart';
import '../../widgets/status_chip.dart';
import 'job_completed_screen.dart';

//_________________________IMPORTS_________________________

class JobScreen extends StatelessWidget
{
  // Document ID of the selected service request from Firestore
  final String requestId;

  const JobScreen({
    super.key,
    required this.requestId,
  });

  // BUILD SECTION
  // Displays either Screen 15 (Assigned job) or Screen 16 (Job in progress) based on Firestore status

  @override
  Widget build(BuildContext context)
  {
    // Service instances for updating database status and launching calls/directions
    final RequestService requestService = RequestService();
    final LauncherService launcherService = LauncherService();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        // StreamBuilder listens to live document updates for this request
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

            // Error or missing request fallback
            if (snapshot.hasError || snapshot.data == null)
            {
              return Scaffold(
                appBar: AppBar(title: const Text('Job details')),
                body: const Center(
                  child: Text('Job could not be found.'),
                ),
              );
            }

            // Parsed service request data from Firestore
            final job = snapshot.data!;

            // Check if service is currently active (Screen 16) vs assigned (Screen 15)
            final isInProgress = job.status == RequestStatus.inProgress;

            return Column(
              children: [
                // Top Navigation Bar (Back button, dynamic title, and status chip)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RoundIconButton(
                        icon: Icons.arrow_back,
                        onPressed: () => Navigator.pop(context),
                        tooltip: 'Back',
                      ),
                      Text(
                        // Dynamic title depending on Screen 15 or Screen 16
                        isInProgress ? 'Job in progress' : 'Assigned job',
                        style: AppTextStyles.title,
                      ),
                      StatusChip(status: job.status.value),
                    ],
                  ),
                ),

                // Main Scrollable Content Body
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      // SCREEN 16: Active Timer Banner (Isolated widget ticking every second without reloading the parent screen)
                      if (isInProgress) ...[
                        ActiveTimerBanner(startedAt: job.startedAt),
                        const SizedBox(height: 24),
                      ],

                      // Main Service Title Heading (e.g. Brake inspection)
                      Text(
                        job.serviceName,
                        style: AppTextStyles.heading,
                      ),
                      const SizedBox(height: 16),

                      // Customer & Vehicle Information Card
                      InfoCard(
                        children: [
                          // Customer Name & Phone Call Button
                          InfoRow(
                            icon: Icons.person_outline,
                            label: 'Customer',
                            value: job.customerName,
                            trailing: RoundIconButton(
                              icon: Icons.phone_outlined,
                              onPressed: () => launcherService.callPhone(job.contactPhone),
                              tooltip: 'Call customer',
                              size: 38,
                              iconSize: 18,
                            ),
                          ),
                          // Vehicle Make, Model, Year, and License Plate Chip
                          InfoRow(
                            icon: Icons.directions_car_outlined,
                            label: 'Vehicle',
                            value: '${job.vehicle.year} ${job.vehicle.make} ${job.vehicle.model}',
                            trailing: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Chip(
                                label: Text(
                                  job.vehicle.plate,
                                  style: AppTextStyles.small,
                                ),
                                backgroundColor: AppColors.lightGrey,
                              ),
                            ),
                          ),
                          // Customer Full Address Location
                          InfoRow(
                            icon: Icons.location_on_outlined,
                            label: 'Location',
                            value: '${job.address.house}, ${job.address.street}, ${job.address.area}',
                          ),
                          // Scheduled Appointment Date & Time
                          InfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Appointment',
                            value: '${DateFormatter.shortDate(job.preferredAt.toDate())} at ${DateFormatter.appointmentTime(job.preferredAt.toDate())}',
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // SCREEN 15: Get Directions Button (Displayed only for assigned jobs before starting)
                      if (!isInProgress) ...[
                        DirectionsButton(
                          onPressed: () => launcherService.openDirections(job.address),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ],
                  ),
                ),

                // Bottom Action Button Area
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: isInProgress
                      // SCREEN 16 ACTION: "Mark as completed" Success Button
                      ? SuccessButton(
                          text: 'Mark as completed',
                          onPressed: () async
                          {
                            try
                            {
                              // Complete service in Firestore, recording completion time
                              await requestService.completeService(job.id);
                              if (context.mounted)
                              {
                                // Navigate to Screen 17 (Job Completed Summary screen)
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => JobCompletedScreen(requestId: job.id),
                                  ),
                                );
                              }
                            }
                            catch (e)
                            {
                              if (context.mounted)
                              {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error completing service: $e')),
                                );
                              }
                            }
                          },
                        )
                      // SCREEN 15 ACTION: "Start service" Primary Button
                      : PrimaryButton(
                          text: 'Start service',
                          onPressed: () async
                          {
                            try
                            {
                              // Start service in Firestore, updating status to in_progress and recording start time
                              await requestService.startService(job.id);
                            }
                            catch (e)
                            {
                              if (context.mounted)
                              {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error starting service: $e')),
                                );
                              }
                            }
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// Isolated Widget for the Active Timer Banner so ONLY the timer counter increments every second without reloading the parent screen
class ActiveTimerBanner extends StatefulWidget
{
  final dynamic startedAt;

  const ActiveTimerBanner({super.key, required this.startedAt});

  @override
  State<ActiveTimerBanner> createState() => _ActiveTimerBannerState();
}

class _ActiveTimerBannerState extends State<ActiveTimerBanner>
{
  Timer? _timer;

  @override
  void initState()
  {
    super.initState();
    // Ticks every second to increment the counter
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted)
      {
        setState(() {});
      }
    });
  }

  @override
  void dispose()
  {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context)
  {
    String durationText = '00:00';
    if (widget.startedAt != null)
    {
      final startTime = widget.startedAt.toDate();
      final elapsedDifference = DateTime.now().difference(startTime);
      durationText = DurationFormatter.formatDuration(elapsedDifference);
    }

    return StatusBanner(
      title: 'Service in progress',
      subtitle: 'Started at ${DateFormatter.appointmentTime(widget.startedAt.toDate())}',
      duration: durationText,
      completed: false,
    );
  }
}

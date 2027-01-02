// Jebreel (Task 4) | Screen 14 | Widgets p. 25
// Firebase p. 10 | Display today's mechanic jobs

import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../../services/request_service.dart';
import '../../widgets/cards/job_row.dart';
import '../../widgets/cards/next_up_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';

import 'dart:async';

import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

import '../../models/request_status.dart';

import '../../widgets/status_chip.dart';
import '../../widgets/buttons/round_icon_button.dart';
import 'job_screen.dart';

//_________________________IMPORTS_________________________


class MyJobsScreen extends StatefulWidget
{
  const MyJobsScreen({super.key});

  @override
  State<MyJobsScreen> createState() =>
      _MyJobsScreenState();
}


class _MyJobsScreenState extends State<MyJobsScreen>
    with WidgetsBindingObserver
{
  //Services
  final RequestService requestService =
      RequestService();


  //Streams
  late Stream<List<ServiceRequest>> jobsStream;


  //Variables
  Timer? midnightTimer;

  late String currentDay;


  // INITIALIZATION SECTION

  @override
  void initState()
  {
    super.initState();

    //Listen to Application State
    WidgetsBinding.instance.addObserver(this);

    //Load Mechanic Jobs
    loadJobs();
  }


  //Load Today's Jobs
  void loadJobs()
  {
    //Get Current Date
    currentDay = requestService.today;

    //Get Mechanic Jobs
    jobsStream = requestService.watchMechanicJobs();

    //Schedule Next Day Refresh
    scheduleMidnightRefresh();
  }


  // MIDNIGHT REFRESH SECTION

  //Refresh Jobs at Midnight
  void scheduleMidnightRefresh()
  {
    //Cancel Previous Timer
    midnightTimer?.cancel();

    //Get Current Time
    final now = DateTime.now();

    //Get Tomorrow's Date
    final tomorrow = DateTime(
      now.year,
      now.month,
      now.day + 1,
    );

    //Calculate Remaining Time
    final remaining = tomorrow.difference(now);

    //Start Timer
    midnightTimer = Timer(remaining, ()
    {
      if(!mounted)
      {
        return;
      }

      setState(()
      {
        loadJobs();
      });
    });
  }


  // APPLICATION STATE SECTION

  //Check Date When Returning to Application
  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  )
  {
    if(state == AppLifecycleState.resumed &&
        currentDay != requestService.today)
    {
      setState(()
      {
        loadJobs();
      });
    }
  }


  // DISPOSE SECTION

  @override
  void dispose()
  {
    //Stop Midnight Timer
    midnightTimer?.cancel();

    //Stop Listening to Application State
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      backgroundColor: AppColors.background,

      body: SafeArea
      (
        child: StreamBuilder<List<ServiceRequest>>
        (
          stream: jobsStream,

          builder: (context, snapshot)
          {
            //Loading
            if(snapshot.connectionState ==
                ConnectionState.waiting)
            {
              return Center
              (
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              );
            }

            //Error
            if(snapshot.hasError)
            {
              return Center
              (
                child: Column
                (
                  mainAxisSize: MainAxisSize.min,

                  children:
                  [
                    Text(
                      'Unable to load your jobs.',
                      style: AppTextStyles.body,
                    ),

                    SizedBox(height: 12),

                    TextButton
                    (
                      onPressed: ()
                      {
                        setState(()
                        {
                          loadJobs();
                        });
                      },

                      child: Text('Try again'),
                    ),
                  ],
                ),
              );
            }

            //Get Jobs
            final jobs =
                snapshot.data ?? <ServiceRequest>[];

            //Get Current Date
            final date = DateFormat(
              'EEEE d MMM',
              'en',
            ).format(DateTime.now());

            // Get First Job (Next Up) and Remaining Jobs (Later Today)
            final firstJob = jobs.isNotEmpty ? jobs.first : null;
            final laterJobs = jobs.length > 1 ? jobs.sublist(1) : <ServiceRequest>[];

            return ListView
            (
              padding: EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 24,
              ),

              children:
              [
                //Page Heading
                Text(
                  'My jobs',
                  style: AppTextStyles.heading,
                ),

                SizedBox(height: 6),

                //Date and Job Count
                Text(
                  '$date · ${jobs.length} '
                  '${jobs.length == 1 ? 'job' : 'jobs'}',
                  style: AppTextStyles.description,
                ),

                SizedBox(height: 20),

                //Empty Jobs (Grey Box)
                if(jobs.isEmpty)
                  Container
                  (
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      vertical: 32,
                      horizontal: 20,
                    ),
                    margin: const EdgeInsets.only(top: 20),
                    decoration: BoxDecoration
                    (
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column
                    (
                      mainAxisSize: MainAxisSize.min,
                      children:
                      [
                        const Icon(
                          Icons.work_outline,
                          size: 40,
                          color: AppColors.toggleGrey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No Jobs for today',
                          style: AppTextStyles.title.copyWith(
                            color: AppColors.ink,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                //Next Up Card (First Job)
                if(firstJob != null) ...[
                  NextUpCard(
                    job: firstJob,
                    onTap: () {
                      // Navigate to Screen 15 (JobScreen) when tapping the priority job card
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => JobScreen(requestId: firstJob.id),
                        ),
                      );
                    },
                  ),
                  if(laterJobs.isNotEmpty) const SizedBox(height: 24),
                ],

                //Later Today Section (Remaining Jobs)
                if(laterJobs.isNotEmpty) ...[
                  const SectionLabel(title: 'LATER TODAY'),
                  const SizedBox(height: 10),
                  for(final job in laterJobs) ...[
                    JobRow(
                      job: job,
                      onTap: () {
                        // Navigate to Screen 15 (JobScreen) when tapping any later job row
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => JobScreen(requestId: job.id),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

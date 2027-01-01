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


  // هون بنحسب قديش ضايل لنص الليل
  // ولما يبلش يوم جديد بنحدث الطلبات
  // بدون ما الميكانيكي يضطر يسكر التطبيق ويفتحه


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


  // هون اذا الميكانيكي ترك التطبيق بالخلفية
  // ورجع فتحه باليوم الثاني
  // بنتأكد انه الطلبات المعروضة لليوم الحالي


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

                //Empty Jobs
                if(jobs.isEmpty)
                  Center
                  (
                    child: Padding
                    (
                      padding: EdgeInsets.only(
                        top: 100,
                      ),

                      child: Column
                      (
                        children:
                        [
                          Icon(
                            Icons.work_outline,
                            size: 60,
                            color: AppColors.toggleGrey,
                          ),

                          SizedBox(height: 16),

                          Text(
                            'No jobs today',
                            style: AppTextStyles.title,
                          ),

                          SizedBox(height: 6),

                          Text(
                            'Your assigned jobs will appear here.',
                            style: AppTextStyles.small,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),

                //Next Up Card

                //Later Today Section
              ],
            );
          },
        ),
      ),
    );
  }
}
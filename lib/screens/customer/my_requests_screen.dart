// Yousef (Task 2A) | Screen 5 | Widgets p. 16 | Firebase p. 10 | My requests grouped into active and past bookings.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

import '../../models/request_status.dart';
import '../../models/service_request.dart';

import '../../services/request_service.dart';
import 'request_details_screen.dart';
import '../../widgets/cards/request_card.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/section_label.dart';

//_________________________IMPORTS_________________________


class MyRequestsScreen extends StatefulWidget
{
  const MyRequestsScreen({super.key});

  @override
  State<MyRequestsScreen> createState() =>
      _MyRequestsScreenState();
}


class _MyRequestsScreenState extends State<MyRequestsScreen>
    with WidgetsBindingObserver
{
  //Services
  final RequestService requestService =
      RequestService();


  //Streams
  late Stream<List<ServiceRequest>> requestsStream;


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

    //Get Current Date
    currentDay = requestService.today;

    //Load Customer Requests
    loadRequests();

    //Schedule Midnight Refresh
    scheduleMidnightRefresh();
  }


  //Load Customer Requests
  void loadRequests()
  {
    requestsStream =
        requestService.watchMyRequests();
  }


  // هون بنجيب الطلبات الخاصة بالكستمر
  // اول ما يفتح الصفحة

  // وبنخزن ال Stream بمتغير
  // عشان ما نعمل اتصال جديد مع الفايربيس
  // كل ما يصير rebuild للصفحة


  // MIDNIGHT REFRESH SECTION

  //Refresh Requests at Midnight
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

      //Update Current Date
      setState(()
      {
        currentDay = requestService.today;
      });

      //Schedule Next Refresh
      scheduleMidnightRefresh();
    });
  }


  // هون بنحسب قديش ضايل لنص الليل
  // ولما يبلش يوم جديد بنعمل rebuild للصفحة

  // عشان الطلبات اللي انتهى موعدها
  // تنتقل من Active الى Past

  // بدون ما نحتاج نجيب البيانات من الفايربيس مرة ثانية


  // APPLICATION STATE SECTION

  //Check Date When Returning to Application
  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  )
  {
    //Check Application State
    if(state == AppLifecycleState.resumed)
    {
      //Check Current Date
      if(currentDay != requestService.today)
      {
        setState(()
        {
          currentDay = requestService.today;
        });
      }

      //Restart Midnight Timer
      scheduleMidnightRefresh();
    }
  }


  // هون اذا الكستمر ترك التطبيق بالخلفية
  // ورجع فتحه باليوم الثاني

  // بنتأكد انه حالة الطلبات محدثة
  // حسب التاريخ الحالي


  // ACTIVE REQUESTS SECTION

  //Get Active Requests
  List<ServiceRequest> getActiveRequests(
    List<ServiceRequest> requests,
  )
  {
    return requests.where((request)
    {
      //Get Actual Request Status
      final status = request.effectiveStatus;

      //Check Active Status
      return status == RequestStatus.newRequest ||
          status == RequestStatus.assigned ||
          status == RequestStatus.inProgress;
    }).toList();
  }


  // هون بنجيب الطلبات اللي لسا ما خلصت
  // سواء كانت جديدة او تعين عليها ميكانيكي
  // او الميكانيكي بلش يشتغل عليها


  // PAST REQUESTS SECTION

  //Get Past Requests
  List<ServiceRequest> getPastRequests(
    List<ServiceRequest> requests,
  )
  {
    return requests.where((request)
    {
      //Get Actual Request Status
      final status = request.effectiveStatus;

      //Check Past Status
      return status == RequestStatus.completed ||
          status == RequestStatus.overdue;
    }).toList();
  }


  // هون بنجيب الطلبات اللي خلصت
  // والطلبات اللي مر موعدها وما بلش فيها الميكانيكي


  // NAVIGATION SECTION

  //Open Request Details
  void openRequest(ServiceRequest request)
  {
    //TODO: Connect RequestDetailsScreen
    Navigator.push(
      context,

      MaterialPageRoute(
        builder: (context)
        {
          return RequestDetailsScreen(
            requestId: request.id,
          );
        },
      ),
    );
  }


  // هون رح نبعث ال ID الخاص بالطلب
  // لصفحة تفاصيل الطلب عشان نجيب معلوماته
  // من الفايربيس ونراقب التغييرات عليه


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
          stream: requestsStream,

          builder: (context, snapshot)
          {
            //Loading
            if(snapshot.connectionState ==
                ConnectionState.waiting)
            {
              return loadingScreen();
            }

            //Error
            if(snapshot.hasError)
            {
              return errorScreen();
            }

            //Get Customer Requests
            final requests =
                snapshot.data ?? <ServiceRequest>[];

            //Get Active Requests
            final activeRequests =
                getActiveRequests(requests);

            //Get Past Requests
            final pastRequests =
                getPastRequests(requests);

            return ListView
            (
              key: const PageStorageKey('myRequests'),

              padding: const EdgeInsets.fromLTRB(
                20,
                24,
                20,
                32,
              ),

              children:
              [
                //Page Heading
                const PageHeading
                (
                  title: 'My requests',
                ),

                const SizedBox(height: 24),


                //Empty Requests
                if(requests.isEmpty)
                  emptyRequests(),


                //Display Customer Requests
                if(requests.isNotEmpty) ...[

                  // ACTIVE REQUESTS SECTION

                  const SectionLabel
                  (
                    title: 'Active',
                  ),

                  const SizedBox(height: 12),

                  //Display Active Requests
                  if(activeRequests.isNotEmpty)
                    for(final request in activeRequests)
                      requestItem(request)

                  //No Active Requests
                  else
                    emptySection(
                      'No active requests.',
                    ),

                  const SizedBox(height: 20),


                  // PAST REQUESTS SECTION

                  const SectionLabel
                  (
                    title: 'Past',
                  ),

                  const SizedBox(height: 12),

                  //Display Past Requests
                  if(pastRequests.isNotEmpty)
                    for(final request in pastRequests)
                      requestItem(request)

                  //No Past Requests
                  else
                    emptySection(
                      'No past requests.',
                    ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }


  // REQUEST CARD SECTION

  //Build Request Card
  Widget requestItem(ServiceRequest request)
  {
    return Padding
    (
      key: ValueKey(request.id),

      padding: const EdgeInsets.only(
        bottom: 12,
      ),

      child: RequestCard
      (
        request: request,

        managerView: false,

        onTap: ()
        {
          openRequest(request);
        },
      ),
    );
  }


  // هون استخدمنا RequestCard اللي بنيناه من قبل
  // عشان نعرض معلومات كل طلب

  // وحطينا managerView false
  // عشان يعرض المعلومات الخاصة بالكستمر


  // LOADING SECTION

  //Loading Screen
  Widget loadingScreen()
  {
    return const Center
    (
      child: CircularProgressIndicator(
        color: AppColors.primary,
      ),
    );
  }


  // ERROR SECTION

  //Error Screen
  Widget errorScreen()
  {
    return Center
    (
      child: SingleChildScrollView
      (
        padding: const EdgeInsets.all(24),

        child: Column
        (
          mainAxisSize: MainAxisSize.min,

          children:
          [
            //Error Icon
            const Icon(
              Icons.error_outline,
              color: AppColors.toggleGrey,
              size: 56,
            ),

            const SizedBox(height: 16),

            //Error Title
            Text(
              'Unable to load your requests.',
              style: AppTextStyles.title,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            //Error Description
            Text(
              'Please check your connection and try again.',
              style: AppTextStyles.small,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16),

            //Retry Button
            TextButton
            (
              onPressed: ()
              {
                setState(()
                {
                  loadRequests();
                });
              },

              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }


  // هون اذا صار مشكلة بقراءة البيانات
  // بنعرض رسالة خطأ وزر عشان يحاول مرة ثانية

  // عشان نفرق بين انه ما عنده طلبات
  // وبين انه في مشكلة بتحميل الطلبات


  // EMPTY REQUESTS SECTION

  //No Customer Requests
  Widget emptyRequests()
  {
    return Padding
    (
      padding: const EdgeInsets.only(
        top: 100,
      ),

      child: Column
      (
        children:
        [
          //Empty Icon
          const Icon(
            Icons.receipt_long_outlined,
            size: 60,
            color: AppColors.toggleGrey,
          ),

          const SizedBox(height: 16),

          //Empty Title
          Text(
            'No requests yet',
            style: AppTextStyles.title,
          ),

          const SizedBox(height: 8),

          //Empty Description
          Text(
            'Your service requests will appear here.',
            style: AppTextStyles.small,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }


  // EMPTY SECTION

  //Empty Active or Past Requests
  Widget emptySection(String message)
  {
    return Padding
    (
      padding: const EdgeInsets.symmetric(
        vertical: 16,
      ),

      child: Text(
        message,
        style: AppTextStyles.small,
      ),
    );
  }
}
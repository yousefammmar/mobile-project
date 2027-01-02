// Yousef (Task 2A) | Screen 6 | Widgets p. 17 | Firebase p. 10 | Request details, mechanic contact and timeline.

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

import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/round_icon_button.dart';
import '../../widgets/cards/person_card.dart';
import '../../widgets/cards/status_banner.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/progress_timeline.dart';

//_________________________IMPORTS_________________________


class RequestDetailsScreen extends StatefulWidget
{
  //Request Information
  final String requestId;

  //New Request Navigation
  final VoidCallback? onNewRequest;


  //Constructor
  const RequestDetailsScreen
  ({
    super.key,
    required this.requestId,
    this.onNewRequest,
  });

  @override
  State<RequestDetailsScreen> createState() =>
      _RequestDetailsScreenState();
}


class _RequestDetailsScreenState
    extends State<RequestDetailsScreen>
    with WidgetsBindingObserver
{
  //Services
  final RequestService requestService =
      RequestService();

  final LauncherService launcherService =
      LauncherService();


  //Streams
  late Stream<ServiceRequest?> requestStream;


  //Variables
  Timer? midnightTimer;


  // INITIALIZATION SECTION

  @override
  void initState()
  {
    super.initState();

    //Listen to Application State
    WidgetsBinding.instance.addObserver(this);

    //Load Request Information
    loadRequest();

    //Schedule Midnight Refresh
    scheduleMidnightRefresh();
  }


  //Load Request Information
  void loadRequest()
  {
    requestStream = requestService.watchRequest(
      widget.requestId,
    );
  }


  // هون بنجيب معلومات الطلب باستخدام ال ID
  // اللي وصلنا من صفحة My Requests

  // وبنستخدم Stream عشان اي تغيير بصير
  // على الطلب يظهر مباشرة عند الكستمر


  // MIDNIGHT REFRESH SECTION

  //Refresh Request Status at Midnight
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

      //Refresh Request Status
      setState(() {});

      //Schedule Next Refresh
      scheduleMidnightRefresh();
    });
  }


  // APPLICATION STATE SECTION

  //Refresh When Returning to Application
  @override
  void didChangeAppLifecycleState(
    AppLifecycleState state,
  )
  {
    if(state == AppLifecycleState.resumed && mounted)
    {
      //Refresh Request Information
      setState(() {});

      //Restart Midnight Timer
      scheduleMidnightRefresh();
    }
  }


  // هون اذا الكستمر كان فاتح تفاصيل الطلب
  // ومر موعد الطلب وهو لسا بالصفحة

  // بنحدث حالة الطلب بدون ما يضطر
  // يطلع من الصفحة ويرجع يدخل عليها


  // MESSAGE SECTION

  //Display Message
  void message(String text)
  {
    if(!mounted)
    {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
      ),
    );
  }


  // PHONE SECTION

  //Call Assigned Mechanic
  Future<void> callMechanic(String phone) async
  {
    try
    {
      //Open Phone Dialer
      final opened =
          await launcherService.callPhone(phone);

      //Check Phone Dialer
      if(!opened)
      {
        message('Unable to open the phone dialer.');
      }
    }
    catch(error)
    {
      message('Unable to call the mechanic.');
    }
  }


  // هون بنستخدم LauncherService
  // عشان نفتح تطبيق الاتصال على تلفون الكستمر

  // وبنحط رقم الميكانيكي المسؤول عن الطلب


  // NAVIGATION SECTION

  //Create New Request
  void createNewRequest()
  {
    //Check Booking Navigation
    if(widget.onNewRequest != null)
    {
      widget.onNewRequest!();
      return;
    }

    //Temporary Message
    message('Booking is not available yet.');
  }


  // هون اذا انتهى موعد الطلب
  // الكستمر لازم يعمل طلب جديد

  // وما بنعدل على الطلب القديم
  // عشان يضل محفوظ عنده بسجل الطلبات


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
        child: StreamBuilder<ServiceRequest?>
        (
          stream: requestStream,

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
              return errorScreen(
                'Unable to load request details.',
              );
            }

            //Get Request Information
            final request = snapshot.data;

            //Check Request
            if(request == null)
            {
              return errorScreen(
                'Request not found.',
              );
            }

            //Get Actual Request Status
            final status = request.effectiveStatus;

            //Check Request Status
            final isNew =
                status == RequestStatus.newRequest;

            final isCompleted =
                status == RequestStatus.completed;

            final isOverdue =
                status == RequestStatus.overdue;


            return Column
            (
              children:
              [
                //Title Bar
                Padding
                (
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),

                  child: TitleBar
                  (
                    title: 'Request details',

                    status: status.value,

                    onBack: ()
                    {
                      Navigator.pop(context);
                    },
                  ),
                ),


                //Request Details
                Expanded
                (
                  child: ListView
                  (
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      24,
                      20,
                      32,
                    ),

                    children:
                    [
                      // SERVICE INFORMATION SECTION

                      Text(
                        request.serviceName,
                        style: AppTextStyles.heading,
                      ),

                      const SizedBox(height: 6),

                      //Request Number
                      Text(
                        'Request #${request.number ?? request.id}',
                        style: AppTextStyles.small,
                      ),

                      const SizedBox(height: 24),


                      // WAITING SECTION

                      if(isNew) ...[
                        waitingBanner(),

                        const SizedBox(height: 20),
                      ],


                      // COMPLETED SECTION

                      if(isCompleted) ...[
                        completedBanner(request),

                        const SizedBox(height: 20),
                      ],


                      // OVERDUE SECTION

                      if(isOverdue) ...[
                        overdueBanner(),

                        const SizedBox(height: 20),
                      ],


                      // BOOKING INFORMATION SECTION

                      const SectionLabel(
                        title: 'Booking details',
                      ),

                      const SizedBox(height: 12),

                      bookingDetails(request),

                      const SizedBox(height: 24),


                      // MECHANIC SECTION

                      if(!isNew &&
                          request.mechanicId != null) ...[

                        const SectionLabel(
                          title: 'Your mechanic',
                        ),

                        const SizedBox(height: 12),

                        mechanicCard(request),

                        const SizedBox(height: 24),
                      ],


                      // PROGRESS SECTION

                      const SectionLabel(
                        title: 'Progress',
                      ),

                      const SizedBox(height: 12),

                      Card
                      (
                        child: Padding
                        (
                          padding: const EdgeInsets.all(18),

                          child: ProgressTimeline(
                            request: request,
                          ),
                        ),
                      ),


                      // NEW REQUEST SECTION

                      if(isOverdue) ...[
                        const SizedBox(height: 28),

                        PrimaryButton
                        (
                          text: 'Create new request',

                          onPressed: createNewRequest,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }


  // BOOKING DETAILS SECTION

  //Display Booking Information
  Widget bookingDetails(ServiceRequest request)
  {
    //Get Vehicle Information
    final vehicle = request.vehicle;

    //Get Address Information
    final address = request.address;

    //Get Full Address
    final fullAddress =
    [
      address.house.trim(),
      address.street.trim(),
      address.area.trim(),
    ]
    .where((part) => part.isNotEmpty)
    .join(', ');


    return Card
    (
      clipBehavior: Clip.antiAlias,

      child: Column
      (
        children:
        [
          //Appointment Date
          informationRow
          (
            icon: Icons.calendar_today_outlined,

            label: 'Appointment',

            value: DateFormatter.appointmentDateTime(
              request.preferredAt.toDate(),
            ),
          ),

          divider(),


          //Vehicle Information
          informationRow
          (
            icon: Icons.directions_car_outlined,

            label: 'Vehicle',

            value: vehicle.displayName,
          ),

          divider(),


          //Vehicle Plate
          informationRow
          (
            icon: Icons.pin_outlined,

            label: 'Plate number',

            value: vehicle.plate,
          ),

          divider(),


          //Customer Address
          informationRow
          (
            icon: Icons.location_on_outlined,

            label: address.label,

            value: fullAddress,
          ),

          divider(),


          //Contact Phone
          informationRow
          (
            icon: Icons.phone_outlined,

            label: 'Contact number',

            value: request.contactPhone,
          ),
        ],
      ),
    );
  }


  // هون بنعرض معلومات السيارة والعنوان
  // اللي كانت محفوظة وقت ما الكستمر عمل الطلب

  // عشان لو عدل معلومات السيارة او العنوان بعدين
  // ما تتغير معلومات الطلب القديم


  // INFORMATION ROW SECTION

  //Build Information Row
  Widget informationRow
  ({
    required IconData icon,
    required String label,
    required String value,
  })
  {
    return ListTile
    (
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),

      //Information Icon
      leading: Icon(
        icon,
        color: AppColors.toggleGrey,
        size: 23,
      ),

      minLeadingWidth: 20,

      //Information Label
      title: Text(
        label,
        style: AppTextStyles.small,
      ),

      //Information Value
      subtitle: Text(
        value,
        style: AppTextStyles.title,
      ),
    );
  }


  //Divider
  Widget divider()
  {
    return const Divider
    (
      height: 1,
      indent: 16,
      endIndent: 16,
      color: AppColors.lightGrey,
    );
  }


  // MECHANIC CARD SECTION

  //Display Assigned Mechanic
  Widget mechanicCard(ServiceRequest request)
  {
    //Get Mechanic Information
    final name = request.mechanicName?.trim();

    final phone =
        request.mechanicPhone?.trim() ?? '';

    //Check Request Status
    final status = request.effectiveStatus;

    //Validate Phone Number
    final validPhone = RegExp(
      r'^\+?[0-9]{7,15}$',
    ).hasMatch(
      phone.replaceAll(
        RegExp(r'[\s().-]'),
        '',
      ),
    );

    //Check Call Availability
    final canCall = validPhone &&
        (status == RequestStatus.assigned ||
         status == RequestStatus.inProgress);


    return PersonCard
    (
      fullName: name == null || name.isEmpty
          ? 'Mechanic'
          : name,

      subtitle: 'Assigned mechanic',

      //Call Mechanic Button
      trailing: canCall
          ? RoundIconButton
          (
            icon: Icons.phone_outlined,

            tooltip: 'Call mechanic',

            onPressed: ()
            {
              callMechanic(phone);
            },
          )
          : null,
    );
  }


  // هون بنعرض معلومات الميكانيكي
  // اذا المانجر عينه على الطلب

  // وبنسمح للكستمر يتصل فيه
  // اذا الطلب Assigned او In Progress


  // WAITING BANNER SECTION

  //Waiting for Manager
  Widget waitingBanner()
  {
    return Container
    (
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: AppColors.lightAmber,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row
      (
        children:
        [
          const Icon(
            Icons.schedule_outlined,
            color: Color(0xFF864600),
            size: 26,
          ),

          const SizedBox(width: 12),

          Expanded
          (
            child: Text(
              'Your request is waiting for a manager '
              'to assign a mechanic.',

              style: AppTextStyles.body.copyWith(
                color: const Color(0xFF864600),
              ),
            ),
          ),
        ],
      ),
    );
  }


  // COMPLETED BANNER SECTION

  //Display Completed Service Information
  Widget completedBanner(ServiceRequest request)
  {
    //Get Service Timestamps
    final startedAt = request.startedAt?.toDate();

    final completedAt = request.completedAt?.toDate();

    //Default Message
    String information = 'Your service is complete.';

    //Check Completion Time
    if(completedAt != null)
    {
      information = DateFormatter.eventDateTime(
        completedAt,
      );
    }

    //Calculate Service Duration
    if(startedAt != null &&
        completedAt != null &&
        !completedAt.isBefore(startedAt))
    {
      final duration =
          completedAt.difference(startedAt);

      information +=
          ' · ${DurationFormatter.formatDuration(duration)}';
    }

    return StatusBanner
    (
      title: 'Service completed',

      subtitle: information,

      completed: true,
    );
  }


  // هون بنحسب مدة الخدمة باستخدام
  // وقت البداية ووقت الانتهاء من الفايربيس

  // وبنعرض المدة للكستمر بعد ما تخلص الخدمة


  // OVERDUE BANNER SECTION

  //Display Overdue Warning
  Widget overdueBanner()
  {
    //Warning Colors
    const red = Color(0xFFB42318);
    const lightRed = Color(0xFFFEE4E2);

    return Container
    (
      width: double.infinity,

      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: lightRed,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Row
      (
        crossAxisAlignment: CrossAxisAlignment.start,

        children:
        [
          //Warning Icon
          const Icon(
            Icons.error_outline,
            color: red,
            size: 28,
          ),

          const SizedBox(width: 12),

          //Warning Information
          Expanded
          (
            child: Column
            (
              crossAxisAlignment: CrossAxisAlignment.start,

              children:
              [
                Text(
                  'Appointment overdue',

                  style: AppTextStyles.title.copyWith(
                    color: red,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  'Your appointment has passed without '
                  'the service being started. Please create '
                  'a new request and select another appointment.',

                  style: AppTextStyles.small.copyWith(
                    color: red,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  // هون بنوضح للكستمر انه موعد الطلب انتهى
  // ولازم يعمل طلب جديد بموعد ثاني

  // وبنخلي معلومات الطلب القديم موجودة
  // عشان يقدر يرجعلها بأي وقت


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
  Widget errorScreen(String text)
  {
    return Column
    (
      children:
      [
        //Title Bar
        Padding
        (
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
          ),

          child: TitleBar
          (
            title: 'Request details',

            onBack: ()
            {
              Navigator.pop(context);
            },
          ),
        ),

        //Error Information
        Expanded
        (
          child: Center
          (
            child: SingleChildScrollView
            (
              padding: const EdgeInsets.all(24),

              child: Column
              (
                mainAxisSize: MainAxisSize.min,

                children:
                [
                  const Icon(
                    Icons.error_outline,
                    color: AppColors.toggleGrey,
                    size: 56,
                  ),

                  const SizedBox(height: 16),

                  Text(
                    text,
                    style: AppTextStyles.title,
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
                        loadRequest();
                      });
                    },

                    child: const Text('Try again'),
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
// Yousef (Task 2A) | Screens 4, 6, 11 | Widgets pp. 15, 17, 22 (L25) | Show booking progress and event times. | Shared with Joanne, Salman

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../core/utils/date_formatter.dart';
import '../models/request_status.dart';
import '../models/service_request.dart';

//_________________________IMPORTS_________________________


class ProgressTimeline extends StatelessWidget
{
  //Request Information
  final ServiceRequest request;

  //Show Waiting Step
  final bool showWaiting;


  //Constructor
  const ProgressTimeline
  ({
    super.key,
    required this.request,
    this.showWaiting = false,
  });


  // COLORS SECTION

  //Overdue Colors
  static const Color red = Color(0xFFB42318);
  static const Color lightRed = Color(0xFFFEE4E2);


  // STATUS SECTION

  //Get Actual Request Status
  RequestStatus get status
  {
    return request.effectiveStatus;
  }


  //Check Overdue Request
  bool get overdue
  {
    return status == RequestStatus.overdue;
  }


  //Check Mechanic Assignment
  bool get assigned
  {
    return request.assignedAt != null ||
        request.mechanicId != null ||
        status == RequestStatus.assigned ||
        status == RequestStatus.inProgress ||
        status == RequestStatus.completed;
  }


  //Check Service Started
  bool get started
  {
    return request.startedAt != null ||
        status == RequestStatus.inProgress ||
        status == RequestStatus.completed;
  }


  //Check Service Completed
  bool get completed
  {
    return status == RequestStatus.completed;
  }


  // هون بنحدد المراحل اللي مر فيها الطلب
  // عشان نعرف اي مرحلة خلصت واي مرحلة لسا

  // وبنستخدم effectiveStatus عشان نقدر
  // نعرف اذا الطلب انتهى موعده


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Column
    (
      crossAxisAlignment: CrossAxisAlignment.start,

      children:
      [
        //Request Sent
        timelineStep
        (
          title: 'Request sent',

          date: request.createdAt?.toDate(),

          done: true,
        ),


        //Waiting for Manager
        if(showWaiting && !assigned && !overdue)
          timelineStep
          (
            title: 'Waiting for manager',

            description:
                'Your request is waiting for review.',

            current: true,
          ),


        //Mechanic Assigned
        if(!overdue || assigned)
          timelineStep
          (
            title: 'Mechanic assigned',

            date: request.assignedAt?.toDate(),

            done: assigned,

            current: !assigned &&
                !overdue &&
                !showWaiting,
          ),


        //Overdue Request
        if(overdue)
          timelineStep
          (
            title: 'Appointment overdue',

            description:
                'Please create a new request and '
                'select another appointment.',

            expired: true,

            last: true,
          ),


        //Service Started
        if(!overdue)
          timelineStep
          (
            title: 'Service started',

            date: request.startedAt?.toDate(),

            done: started,

            current: assigned && !started,
          ),


        //Service Completed
        if(!overdue)
          timelineStep
          (
            title: 'Service completed',

            date: request.completedAt?.toDate(),

            done: completed,

            current: started && !completed,

            last: true,
          ),
      ],
    );
  }


  // اذا الطلب انتهى موعده بنوقف التايم لاين
  // عند مرحلة Appointment overdue

  // وما بنعرض المراحل اللي بعدها
  // لانه الميكانيكي ما بقدر يبلش الخدمة

  // واذا كان متعين ميكانيكي قبل انتهاء الموعد
  // بنخلي مرحلة التعيين ظاهرة


  // TIMELINE STEP SECTION

  //Build Single Timeline Step
  Widget timelineStep
  ({
    required String title,
    DateTime? date,
    String? description,
    bool done = false,
    bool current = false,
    bool expired = false,
    bool last = false,
  })
  {
    //Get Step Color
    final color = stepColor(
      done: done,
      current: current,
      expired: expired,
    );

    //Get Step Background
    final background = stepBackground(
      done: done,
      current: current,
      expired: expired,
    );

    return IntrinsicHeight
    (
      child: Row
      (
        crossAxisAlignment: CrossAxisAlignment.start,

        children:
        [
          //Timeline Indicator
          Column
          (
            children:
            [
              //Status Circle
              Container
              (
                width: 28,
                height: 28,

                decoration: BoxDecoration(
                  color: background,
                  shape: BoxShape.circle,

                  border: Border.all(
                    color: color,
                    width: 1.5,
                  ),
                ),

                child: Center
                (
                  child: stepIcon(
                    done: done,
                    current: current,
                    expired: expired,
                    color: color,
                  ),
                ),
              ),


              //Connecting Line
              if(!last)
                Expanded
                (
                  child: Container
                  (
                    width: 2,

                    color: done
                        ? AppColors.success
                        : AppColors.lightGrey,
                  ),
                ),
            ],
          ),

          SizedBox(width: 14),


          //Step Information
          Expanded
          (
            child: Padding
            (
              padding: EdgeInsets.only(
                top: 3,
                bottom: last ? 0 : 28,
              ),

              child: Column
              (
                crossAxisAlignment: CrossAxisAlignment.start,

                children:
                [
                  //Step Title
                  Text
                  (
                    title,

                    style: AppTextStyles.title.copyWith(
                      fontSize: 15,

                      color: expired
                          ? red
                          : done || current
                              ? AppColors.ink
                              : AppColors.toggleGrey,
                    ),
                  ),


                  //Step Date and Time
                  if(date != null) ...[
                    SizedBox(height: 4),

                    Text(
                      DateFormatter.eventDateTime(date),

                      style: AppTextStyles.small,
                    ),
                  ],


                  //Step Description
                  if(description != null) ...[
                    SizedBox(height: 4),

                    Text(
                      description,

                      style: AppTextStyles.small.copyWith(
                        color: expired
                            ? red
                            : AppColors.toggleGrey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  // هون عملنا Widget لكل مرحلة لحالها
  // عشان ما نكرر نفس التصميم اكثر من مرة

  // واستخدمنا last عشان اخر مرحلة
  // ما يكون تحتها خط


  // STEP COLOR SECTION

  //Get Timeline Step Color
  Color stepColor
  ({
    required bool done,
    required bool current,
    required bool expired,
  })
  {
    //Overdue Step
    if(expired)
    {
      return red;
    }

    //Completed Step
    if(done)
    {
      return AppColors.success;
    }

    //Current Step
    if(current)
    {
      return AppColors.primary;
    }

    //Pending Step
    return AppColors.lightGrey;
  }


  // STEP BACKGROUND SECTION

  //Get Timeline Step Background
  Color stepBackground
  ({
    required bool done,
    required bool current,
    required bool expired,
  })
  {
    //Overdue Step
    if(expired)
    {
      return lightRed;
    }

    //Completed Step
    if(done)
    {
      return AppColors.success;
    }

    //Current Step
    if(current)
    {
      return AppColors.peach;
    }

    //Pending Step
    return AppColors.white;
  }


  // STEP ICON SECTION

  //Get Timeline Step Icon
  Widget stepIcon
  ({
    required bool done,
    required bool current,
    required bool expired,
    required Color color,
  })
  {
    //Overdue Icon
    if(expired)
    {
      return Icon(
        Icons.priority_high_rounded,
        color: red,
        size: 18,
      );
    }

    //Completed Icon
    if(done)
    {
      return Icon(
        Icons.check_rounded,
        color: AppColors.white,
        size: 18,
      );
    }

    //Current Step Icon
    if(current)
    {
      return Icon(
        Icons.circle,
        color: color,
        size: 10,
      );
    }

    //Pending Step
    return SizedBox.shrink();
  }


  // هون بنحدد شكل ولون كل مرحلة
  // الاخضر للمرحلة اللي خلصت
  // البرتقالي للمرحلة اللي بنستناها
  // الرمادي للمراحل القادمة
  // الاحمر للطلب اللي انتهى موعده
}
// Joanne (Task 2) | Screens 5, 8, 10 | Widgets pp. 16, 19, 21 (L9) | Request summaries for the customer and manager. | Shared with Member 3

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../models/service_request.dart';
import '../service_icon_tile.dart';
import '../status_chip.dart';
//_________________________IMPORTS_________________________


class RequestCard extends StatelessWidget
{
  //Request Information
  final ServiceRequest request;

  //Navigation
  final VoidCallback onTap;

  //Display Mode
  final bool managerView;


  //Constructor
  const RequestCard
  ({
    super.key,
    required this.request,
    required this.onTap,
    this.managerView = false,
  });


  // REQUEST INFORMATION SECTION

  //Get Appointment Date
  String get appointmentDate
  {
    return DateFormatter.shortDate(
      request.preferredAt.toDate(),
    );
  }


  //Get Mechanic Name
  String get mechanicName
  {
    final name = request.mechanicName;

    //Check Mechanic Assignment
    if(name == null || name.trim().isEmpty)
    {
      return managerView
          ? 'Not assigned yet'
          : 'Waiting for a mechanic';
    }

    return name.trim();
  }


  //Get Vehicle Name
  String get vehicleName
  {
    return '${request.vehicle.make} '
        '${request.vehicle.model}';
  }


  // هون بنجهز المعلومات اللي بدنا نعرضها
  // داخل الكارد عشان ما نكرر الكود

  // واذا الطلب لسا ما تعين عليه ميكانيكي
  // بنعرض رسالة مختلفة حسب نوع المستخدم


  // CUSTOMER INFORMATION SECTION

  //Customer Request Details
  Widget customerInformation()
  {
    return Text
    (
      '$appointmentDate · $mechanicName',

      style: AppTextStyles.small,

      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }


  // MANAGER INFORMATION SECTION

  //Manager Request Details
  Widget managerInformation()
  {
    return Text
    (
      '${request.customerName} · $vehicleName',

      style: AppTextStyles.small,

      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }


  // هون اذا اليوزر كان كستمر بنعرضله
  // تاريخ الموعد واسم الميكانيكي

  // واذا كان مانجر بنعرضله اسم العميل
  // ونوع السيارة وموديلها


  // MANAGER FOOTER SECTION

  //Mechanic Name and Appointment Date
  Widget managerFooter()
  {
    return Row
    (
      children:
      [
        //Mechanic Icon
        Icon(
          Icons.person_outline,
          size: 18,
          color: AppColors.toggleGrey,
        ),

        SizedBox(width: 6),

        //Mechanic Name
        Expanded
        (
          child: Text
          (
            mechanicName,

            style: AppTextStyles.small,

            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),

        SizedBox(width: 10),

        //Appointment Date
        Text(
          appointmentDate,
          style: AppTextStyles.small,
        ),
      ],
    );
  }


  // الجزء السفلي من الكارد بظهر للمانجر فقط
  // عشان يعرف مين الميكانيكي المسؤول عن الطلب
  // ومتى موعد الخدمة


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Card
    (
      clipBehavior: Clip.antiAlias,

      child: InkWell
      (
        //Open Request Details
        onTap: onTap,

        child: Padding
        (
          padding: EdgeInsets.all(16),

          child: Column
          (
            crossAxisAlignment: CrossAxisAlignment.start,

            children:
            [
              // REQUEST INFORMATION

              Row
              (
                children:
                [
                  //Service Icon
                  ServiceIconTile
                  (
                    serviceKey: request.serviceIcon,
                    size: 48,
                  ),

                  SizedBox(width: 12),

                  //Service Information
                  Expanded
                  (
                    child: Column
                    (
                      crossAxisAlignment:
                          CrossAxisAlignment.start,

                      children:
                      [
                        //Service Name
                        Text
                        (
                          request.serviceName,

                          style: AppTextStyles.title,

                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        SizedBox(height: 4),

                        //Display Information Based on User
                        if(managerView)
                          managerInformation()
                        else
                          customerInformation(),
                      ],
                    ),
                  ),

                  SizedBox(width: 8),

                  //Request Status
                  StatusChip
                  (
                    status: request.effectiveStatus.value,
                  ),
                ],
              ),


              // MANAGER ADDITIONAL INFORMATION

              if(managerView) ...[
                SizedBox(height: 12),

                Divider(
                  height: 1,
                  color: AppColors.lightGrey,
                ),

                SizedBox(height: 12),

                managerFooter(),
              ],
            ],
          ),
        ),
      ),
    );
  }


  // هون استخدمنا نفس الكارد لاكثر من نوع مستخدم
  // عشان ما نكرر التصميم بملفين مختلفين

  // واستخدمنا InkWell عشان اليوزر يقدر
  // يكبس على اي مكان بالكارد ويفتح تفاصيل الطلب
}
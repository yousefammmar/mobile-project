// Joanne (Task 2) | Screens 2–6, 8–12, 14–18 | Widgets pp. 12–17, 19–23, 25–29 (formats p. 37) | Format dates, month labels, appointments and event times. | Shared with Member 3, Member 4

import 'package:intl/intl.dart' show DateFormat;

//_________________________IMPORTS_________________________
class DateFormatter
{
  // DATE SECTION

  //Short Date
  //Example: Sun 20 Dec
  static String shortDate(DateTime date)
  {
    return DateFormat(
      'EEE d MMM',
      'en',
    ).format(date.toLocal());
  }


  //Date Input Field
  //Example: Sun, 20 Dec
  static String dateField(DateTime date)
  {
    return DateFormat(
      'EEE, d MMM',
      'en',
    ).format(date.toLocal());
  }


  //Long Date
  //Example: Sunday 20 Dec
  static String longDate(DateTime date)
  {
    return DateFormat(
      'EEEE d MMM',
      'en',
    ).format(date.toLocal());
  }


  //Month Title
  //Example: December 2026
  static String monthTitle(DateTime date)
  {
    return DateFormat(
      'MMMM yyyy',
      'en',
    ).format(date.toLocal());
  }


  // هون بنحول التاريخ لاكثر من شكل
  // حسب المكان اللي بدنا نعرضه فيه
  // عشان كل الصفحات تستخدم نفس التنسيق


  // HISTORY SECTION

  //History Date
  //Example: TODAY or SAT 19 DEC
  static String historyDate(DateTime date)
  {
    final now = DateTime.now();

    final localDate = date.toLocal();

    //Check Today's Date
    if(localDate.year == now.year &&
       localDate.month == now.month &&
       localDate.day == now.day)
    {
      return 'TODAY';
    }

    //Return Previous Date
    return shortDate(localDate).toUpperCase();
  }


  // هون بنتأكد اذا التاريخ هو تاريخ اليوم
  // اذا اه بنعرض TODAY
  // واذا لا بنعرض التاريخ بالحروف الكبيرة


  // TIME SECTION

  //Appointment Time
  //Example: 10:00 AM
  static String appointmentTime(DateTime date)
  {
    return DateFormat(
      'h:mm a',
      'en',
    ).format(date.toLocal());
  }


  //Event Time
  //Example: 15:02
  static String eventTime(DateTime date)
  {
    return DateFormat(
      'HH:mm',
      'en',
    ).format(date.toLocal());
  }


  // هون عنا طريقتين لعرض الوقت
  // المواعيد بنعرضها بنظام 12 ساعة
  // والاحداث بنعرضها بنظام 24 ساعة


  // DATE AND TIME SECTION

  //Appointment Date and Time
  //Example: Sun 20 Dec · 10:00 AM
  static String appointmentDateTime(DateTime date)
  {
    return '${shortDate(date)} · ${appointmentTime(date)}';
  }


  //Event Date and Time
  //Example: Fri 18 Dec, 15:02
  static String eventDateTime(DateTime date)
  {
    return '${shortDate(date)}, ${eventTime(date)}';
  }


  // FIREBASE SECTION

  //Database Date
  //Example: 2026-12-20
  static String databaseDate(DateTime date)
  {
    return DateFormat(
      'yyyy-MM-dd',
      'en',
    ).format(date.toLocal());
  }


  // هون بنحول التاريخ لنفس الصيغة
  // اللي بنستخدمها داخل الفايربيس
  // عشان نقدر نقارن التواريخ ونعمل queries
}
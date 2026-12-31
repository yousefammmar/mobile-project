// Yousef (Task 1) | Screens 1–21 | Widgets pp. 11–32 (app map p. 5) | Named routes for the three roles and account screens. | Shared with Joanne, Member 3, Member 4

import 'package:flutter/material.dart';

import '../../models/service.dart';
import '../../models/service_request.dart';
import '../../screens/auth/sign_in_screen.dart';
import '../../screens/customer/customer_shell.dart';
import '../../screens/customer/my_requests_screen.dart';
import '../../screens/customer/new_request_screen.dart';
import '../../screens/customer/request_details_screen.dart';
import '../../screens/customer/request_sent_screen.dart';
import '../../screens/customer/services_screen.dart';
import '../../screens/manager/assign_request_screen.dart';
import '../../screens/manager/manage_services_screen.dart';
import '../../screens/manager/manager_request_screen.dart';
import '../../screens/manager/manager_requests_screen.dart';
import '../../screens/manager/manager_shell.dart';
import '../../screens/manager/team_screen.dart';
import '../../screens/mechanic/history_screen.dart';
import '../../screens/mechanic/job_completed_screen.dart';
import '../../screens/mechanic/job_screen.dart';
import '../../screens/mechanic/mechanic_shell.dart';
import '../../screens/mechanic/my_jobs_screen.dart';
import 'package:flutter/material.dart';

import '../../models/user_role.dart';

//Authentication Screens
import '../../screens/auth/sign_up_screen.dart';

//Customer Screens
import '../../screens/customer/customer_profile_screen.dart';

//Manager Screens
import '../../screens/manager/dashboard_screen.dart';

//Mechanic Screens
import '../../screens/mechanic/mechanic_profile_screen.dart';

// _______________ IMPORTS _______________


class AppRouter
{
  // ROUTE NAMES SECTION

  //Authentication Routes
  static const String signUp = '/sign-up';


  // ROUTES SECTION

  //Public Application Routes
  static final Map<String, WidgetBuilder> routes =
  {
    signUp: (context) => const SignUpScreen(),
  };


  // هون بنحط الصفحات اللي بنقدر نوصلها
  // باستخدام اسم الصفحة بدل ما نضل نكتب
  // MaterialPageRoute
  // كل مرة بدنا ننتقل فيها من صفحة لصفحة


  // USER ROLE SECTION

  //Get Home Screen Based on User Role
  static Widget homeFor(UserRole role)
  {
    switch(role)
    {
      //Customer Home Screen
      case UserRole.customer:
        return const CustomerProfileScreen();

      //Manager Home Screen
      case UserRole.manager:
        return const DashboardScreen();

      //Mechanic Home Screen
      case UserRole.mechanic:
        return const MechanicProfileScreen();
    }
  }


  // هسا كل يوزر عنده صفحة رئيسية مختلفة
  // بناء على الرول تاعه الموجود بالفايربيس

  // حاليا حاطين البروفايل للكستمر والميكانيكي
  // والداشبورد للمانجر

  // لما يخلصوا الشباب النافيجيشن بار
  // بنغير الصفحات الرئيسية للصفحات التالية

  // CustomerShell()
  // ManagerShell()
  // MechanicShell()

}
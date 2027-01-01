// Member 4 (Task 4) | Screens 14, 18–19 | Widgets pp. 25, 29–30 (L5) | Mechanic tabs for Jobs, History and Profile. | Shared with Yousef

import 'package:flutter/material.dart';
import 'package:torque_auto_care/core/theme/app_colors.dart';
import 'package:torque_auto_care/core/theme/app_text_styles.dart';

import 'history_screen.dart';
import 'mechanic_profile_screen.dart';
import 'my_jobs_screen.dart';
// _______________ IMPORTS _______________


class MechanicShell extends StatefulWidget
{
  const MechanicShell({super.key});

  @override
  State<MechanicShell> createState() =>
      _MechanicShellState();
}


class _MechanicShellState extends State<MechanicShell>
{
  //Current Selected Page
  int currentIndex = 0;


  // NAVIGATION SECTION

  //Change Selected Page
  void changePage(int index)
  {
    setState(()
    {
      currentIndex = index;
    });
  }


  // هون بنحدد الصفحة اللي حاليا اليوزر فاتحها
  // صفر معناها صفحة الشغل
  // واحد معناها الهيستوري
  // اثنين معناها البروفايل


  // PAGES SECTION

  //Mechanic Pages
  late final List<Widget> pages =
  [
    //Jobs Screen
    temporaryScreen('My jobs'),

    //History Screen
    temporaryScreen('History'),

    //Profile Screen
    const MechanicProfileScreen(),
  ];


  // TEMPORARY SECTION

  //Temporary Screen
  Widget temporaryScreen(String title)
  {
    return Scaffold
    (
      backgroundColor: AppColors.background,

      body: SafeArea
      (
        child: Padding
        (
          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 24,
          ),

          child: Align
          (
            alignment: Alignment.topLeft,

            child: Text
            (
              title,
              style: AppTextStyles.heading,
            ),
          ),
        ),
      ),
    );
  }


  // حطينا صفحات مؤقتة عشان نقدر نجرب
  // النافيجيشن بار قبل ما نخلص باقي الصفحات
  // ولما نخلصهم بنستبدلهم بالصفحات الحقيقية


  // BUILD SECTION

  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      backgroundColor: AppColors.background,

      //Display Selected Page
      body: IndexedStack
      (
        index: currentIndex,
        children: pages,
      ),


      // BOTTOM NAVIGATION BAR

      bottomNavigationBar: BottomNavigationBar
      (
        //Selected Page
        currentIndex: currentIndex,

        //Change Page
        onTap: changePage,

        //Navigation Styling
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        iconSize: 26,

        //Navigation Items
        items: const
        [
          //Jobs
          BottomNavigationBarItem
          (
            icon: Icon(Icons.work_outline),
            activeIcon: Icon(Icons.work),
            label: 'Jobs',
          ),

          //History
          BottomNavigationBarItem
          (
            icon: Icon(Icons.history_outlined),
            activeIcon: Icon(Icons.history),
            label: 'History',
          ),

          //Profile
          BottomNavigationBarItem
          (
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
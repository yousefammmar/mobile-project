// Member 3 (Task 3) | Screens 8, 10–13 | Widgets pp. 19, 21–24 (L5) | Manager tabs for Dashboard, Requests, Team and Services.

import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'manage_services_screen.dart';
import 'manager_requests_screen.dart';
import 'team_screen.dart';

//_________________________IMPORTS_________________________


class ManagerShell extends StatefulWidget
{
    const ManagerShell({super.key});

    State<ManagerShell> createState() => _ManagerShellState();
}


class _ManagerShellState extends State<ManagerShell>
{
    // VARIABLES SECTION

    //Selected Tab
    int selectedIndex = 0;

    //Selected Request Filter
    String requestFilter = "all";


    // هون بنخزن رقم الصفحة اللي المانجر فاتحها حاليا
    // وبنخزن الفلتر اللي اختاره عشان نستخدمه
    // لما ينتقل لصفحة الطلبات


    // NAVIGATION SECTION

    //Change Selected Tab
    void changeTab(int index)
    {
        setState(() {
          selectedIndex = index;
        });
    }


    // هون بنغير الصفحة المعروضة حسب الايقونة
    // اللي المانجر بكبس عليها بالنافيجيشن بار
    // 0 Dashboard
    // 1 Requests
    // 2 Team
    // 3 Services


    // REQUEST FILTER SECTION

    //Open Requests Tab with Selected Filter
    void viewRequests(String filter)
    {
        setState(() {

         //Update Selected Filter
          requestFilter = filter;

         //Navigate to Requests Tab
          selectedIndex = 1;
        });
    }


    // هون لما المانجر يكبس على احصائية
    // من صفحة الداشبورد بنحفظ الفلتر اللي اختاره
    // وبننتقل لصفحة الطلبات مباشرة

    // مثلا اذا كبس على New Requests
    // بنفتح صفحة الطلبات وبنعرض الطلبات الجديدة فقط
    // بعد ما نربط صفحة الطلبات الفعلية


    // REQUEST DETAILS SECTION

    //Open Selected Request
    void openRequest(String id)
    {
      //TEMPORARY

        //Navigate to Request Details
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => Scaffold(

                //Request ID
                appBar: AppBar(
                  title: Text("Request $id"),
                ),

                //Temporary Request Details
                body: const Center(
                  child: Text("Request details"),
                ),
              ),
          ),
        );
    }


    // هون بناخد الايدي الخاص بالطلب
    // اللي المانجر اختاره وبنفتح صفحة التفاصيل

    // حاليا الصفحة مؤقتة لحد ما نخلص
    // صفحة تفاصيل الطلب وصفحة تعيين الميكانيكي


    // BUILD SECTION

    Widget build(BuildContext context)
    {
        return Scaffold(

          //Manager Screens
          body: IndexedStack(

            //Currently Selected Screen
            index: selectedIndex,

            children: [

              //Dashboard Screen
              DashboardScreen(

                //Open Filtered Requests
                onViewRequests: viewRequests,

                //Open Request Details
                onOpenRequest: openRequest,
              ),

              //Requests Screen
              //TEMPORARY
              Center(
                child: Text("Requests - $requestFilter"),
              ),

              //Team Screen
              //TEMPORARY
              const Center(
                child: Text("Team"),
              ),

              //Services Screen
              //TEMPORARY
              const Center(
                child: Text("Services"),
              ),
            ],
          ),


          // هون استخدمنا IndexedStack
          // عشان نحافظ على حالة كل صفحة
          // لما المانجر يتنقل بين الصفحات

          // مثلا اذا كان المانجر عامل سكرول
          // وانتقل لصفحة ثانية ورجع
          // بتضل الصفحة الاولى محتفظة بمكانها


          // BOTTOM NAVIGATION BAR SECTION

          //Bottom Navigation Bar
          bottomNavigationBar: BottomNavigationBar(

            //Currently Selected Tab
            currentIndex: selectedIndex,

            //Change Tab When Pressed
            onTap: changeTab,

            //Keep Navigation Items Fixed
            type: BottomNavigationBarType.fixed,

            //Navigation Items
            items: const [

              //Dashboard Tab
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view),
                label: "Dashboard",
              ),

              //Requests Tab
              BottomNavigationBarItem(
                icon: Icon(Icons.list),
                label: "Requests",
              ),

              //Team Tab
              BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                label: "Team",
              ),

              //Services Tab
              BottomNavigationBarItem(
                icon: Icon(Icons.build_outlined),
                label: "Services",
              ),
            ]
          ),


          // هون بنربط كل ايقونة بالصفحة الخاصة فيها
          // عن طريق ترتيبها داخل القائمة
          // عشان هيك لازم ترتيب الايقونات يكون نفس
          // ترتيب الصفحات الموجودة داخل IndexedStack


        );
    }
}
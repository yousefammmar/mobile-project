// Member 3 (Task 3) | Screens 8, 10–13 | Widgets pp. 19, 21–24 (L5) | Manager tabs for Dashboard, Requests, Team and Services.

import 'package:flutter/material.dart';

import 'dashboard_screen.dart';
import 'manage_services_screen.dart';
import 'manager_requests_screen.dart';
import 'team_screen.dart';

class ManagerShell extends StatefulWidget
{
    const ManagerShell({super.key});

    State<ManagerShell> createState() => _ManagerShellState();
}

class _ManagerShellState extends State<ManagerShell>
{
    //Selected Tab
    int selectedIndex = 0;

    //Selected Request Filter
    String requestFilter = "all";

    //Change Selected Tab
    void changeTab(int index)
    {
        setState(() {
          selectedIndex = index;
        });
    }

    //Open Requests Tab with Selected Filter
    void viewRequests(String filter)
    {
       setState(() {
         requestFilter = filter;
         selectedIndex = 1;
       });
    }

    //Open Selected Request
    void openRequest(String id)
    {
      //TEMPORARY
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => Scaffold(
                appBar: AppBar(
                  title: Text("Request $id"),
                ),
                body: const Center(
                  child: Text("Request details"),
                ),
              ),
          ),
        );
    }

    Widget build(BuildContext context)
    {
        return Scaffold(
          //Manager Screens
          body: IndexedStack(
            index: selectedIndex,
            children: [
              DashboardScreen(
                onViewRequests: viewRequests,
                onOpenRequest: openRequest,
              ),

              //TEMPORARY
              Center(
                child: Text("Requests - $requestFilter"),
              ),

              //TEMPORARY
              const Center(
                child: Text("Team"),
              ),

              //TEMPORARY
              const Center(
                child: Text("Services"),
              ),
            ],
          ),

          //Bottom Navigation Bar
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: selectedIndex,
            onTap: changeTab,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.grid_view),
                label: "Dashboard",
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.list),
                label: "Requests",
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.people_outline),
                label: "Team",
              ),

              BottomNavigationBarItem(
                icon: Icon(Icons.build_outlined),
                label: "Services",
              ),
            ]
          ),
        );
    }
}
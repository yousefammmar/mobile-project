// Yousef (Task 1) | Screens 1, 8, 14, 20 | Widgets pp. 11, 19, 25, 31 (app map p. 5) | Firebase p. 2 | Route signed-in users to the correct home by role. | Shared with Joanne, Member 3, Member 4
import 'dart:async';
import 'package:flutter/material.dart';

import '../../models/user_role.dart';
import '../../screens/auth/sign_in_screen.dart';
import '../../screens/customer/customer_shell.dart';
import '../../screens/manager/dashboard_screen.dart';
import '../../screens/mechanic/mechanic_shell.dart';
import '../../services/auth_service.dart';
import '../../screens/mechanic/mechanic_profile_screen.dart';

import '../../screens/customer/customer_profile_screen.dart';
import '../../services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../widgets/buttons/primary_button.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
class RoleGate extends StatefulWidget
{
  const RoleGate({super.key});

  @override
  State<RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<RoleGate>
{
  //Firebase Authentication
  final AuthService authService = AuthService();

  late final Stream<User?> authStream;

  @override
  void initState()
  {
    super.initState();

    authStream = authService.authStateChanges;
  }

  @override
  Widget build(BuildContext context)
  {
    return StreamBuilder<User?>
    (
      stream: authStream,

      builder: (context, snapshot)
      {
        //Loading
        if(snapshot.connectionState == ConnectionState.waiting)
        {
          return loadingScreen();
        }

        //Authentication error
        if(snapshot.hasError)
        {
          return messageScreen('Authentication error');
        }

        //User is not logged in
        if(!snapshot.hasData)
        {
          return SignInScreen();
        }

        //User is logged in
        return RoleHome(
          key: ValueKey(snapshot.data!.uid),
        );
      },
    );
  }

  //Loading Screen
  Widget loadingScreen()
  {
    return Scaffold
    (
      body: Center
      (
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      ),
    );
  }

  //Error Screen
  Widget messageScreen(String message)
  {
    return Scaffold
    (
      body: Center(
        child: Text(message),
      ),
    );
  }
}

class RoleHome extends StatefulWidget
{
  const RoleHome({super.key});

  @override
  State<RoleHome> createState() => _RoleHomeState();
}

class _RoleHomeState extends State<RoleHome>
{
  final AuthService authService = AuthService();

  final NotificationService notificationService = NotificationService();

  late Future<String?> roleFuture;

  @override
  void initState()
  {
    super.initState();

    roleFuture = loadUserRole();
  }

  //Get User Role
  Future<String?> loadUserRole() async
  {
    final role = await authService.getUserRole();

    //Check User Role
    if(mounted && UserRole.fromString(role) != null)
    {
      unawaited(initializeNotifications());
    }
    return role;
  }

  // NOTIFICATION SECTION

  //Initialize User Notifications
  Future<void> initializeNotifications() async
  {
    try
    {
      //Get Current User
      final uid = authService.currentUser?.uid;

      if(uid == null)
      {
        return;
      }

      //Check Notification Preference
      final enabled =
          await notificationService.notificationsEnabled();

      if(!enabled || !mounted ||
        authService.currentUser?.uid != uid)
      {
        return;
      }

      //Initialize Firebase Messaging
      final initialized =
          await notificationService.initialize();

      if(!initialized || !mounted ||
        authService.currentUser?.uid != uid)
      {
        return;
      }

      //Listen to Incoming Notifications
      notificationService.listenToNotifications((message)
      {
        if(!mounted || authService.currentUser?.uid != uid)
        {
          return;
        }

        //Get Notification Information
        final title =
            message.notification?.title ?? 'Torque Auto Care';

        final body =
            message.notification?.body ?? '';

        //Display Notification
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: AppColors.ink,

            content: Text(
              '$title\n$body',

              style: AppTextStyles.body.copyWith(
                color: AppColors.white,
              ),
            ),

            duration: const Duration(seconds: 4),
          ),
        );
      });
    }
    catch(error)
    {
      debugPrint('Unable to initialize notifications');
    }
  }


  // هون اول ما اليوزر يسجل دخول
  // بنتأكد من الرول تاعه ومن اعدادات الاشعارات
  // اذا كان مفعل الاشعارات بنسجل الجهاز بالفايربيس
  // وبنصير نستقبل الاشعارات وهو فاتح التطبيق

  // واذا صار مشكلة بالاشعارات
  // بنخليه يكمل تسجيل الدخول بشكل طبيعي
  //وليش بدنا unawaited لانه احنا بدنا اليوزر يفوت على التطبيق عادي وما يستنى اشعار معين يوصله

  @override
  Widget build(BuildContext context)
  {
    return FutureBuilder<String?>
    (
      future: roleFuture,

      builder: (context, snapshot)
      {
        //Loading Role
        if(snapshot.connectionState == ConnectionState.waiting)
        {
          return Scaffold
          (
            body: Center
            (
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        //Role Error
        if(snapshot.hasError)
        {
          return temporaryScreen('Unable to load your role');
        }

        //Get User Role
        UserRole? role = UserRole.fromString(snapshot.data);

        //Choose Home Screen
        switch(role)
        {
          case UserRole.customer:
            return const CustomerProfileScreen();

          case UserRole.manager:
            return const DashboardScreen();

          case UserRole.mechanic:
            return const MechanicProfileScreen();

          default:
            return temporaryScreen('Role not assigned');
        }
      },
    );
  }

  //Temporary Screen
  Widget temporaryScreen(String title)
  {
    return Scaffold
    (
      body: SafeArea
      (
        child: Padding
        (
          padding: EdgeInsets.all(24),

          child: Column
          (
            mainAxisAlignment: MainAxisAlignment.center,
            children:
            [
              Text
              (
                title,
                style: AppTextStyles.heading,
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 20),

              Text
              (
                authService.currentUser?.email ?? '',
                style: AppTextStyles.body,
              ),

              SizedBox(height: 30),

              PrimaryButton
              (
                text: 'Sign out',

                onPressed: () async
                {
                  await authService.signOut();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
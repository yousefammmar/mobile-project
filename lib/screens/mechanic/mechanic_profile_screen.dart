// Yousef (Task 1) | Screen 19 | Widgets p. 30 | Firebase pp. 4, 10 | Mechanic profile, navigation preferences, help and sign out.

import 'package:flutter/material.dart';
import 'package:torque_auto_care/models/user_role.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../models/app_user.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';
import '../../services/user_service.dart';
import '../../widgets/avatar.dart';
import '../../widgets/layout/menu_row.dart';
import '../../widgets/layout/section_label.dart';
class MechanicProfileScreen extends StatefulWidget
{
  const MechanicProfileScreen({super.key});

  @override
  State<MechanicProfileScreen> createState() => _MechanicProfileScreenState();
}

class _MechanicProfileScreenState extends State<MechanicProfileScreen>
{
  //Services
  final users = UserService();
  final auth = AuthService();
  final notificationService = NotificationService();
  late final Stream<AppUser?> profileStream;
  bool busy = false;

  static const navigationApps = {
    'google_maps': 'Google Maps',
    'waze': 'Waze',
  };

  @override
  void initState()
  {
    super.initState();
    profileStream = users.getUserStream(users.currentUserId);
  }

  // Keep actions disabled until the current operation finishes.
  Future<void> runAction(
    Future<void> Function() action,
    String failure, {
    String? success,
  }) async
  {
    if (busy || !mounted) return;
    setState(() => busy = true);
    try
    {
      await action();
      if (mounted && success != null) showMessage(success);
    }
    catch (error)
    {
      if (mounted) showMessage(failure);
    }
    finally
    {
      if (mounted) setState(() => busy = false);
    }
  }

  void showMessage(String text)
  {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  // RoleGate handles the return to Sign In.
  Future<void> signOut() async
  {
    await runAction(auth.signOut, 'Could not sign out. Please try again.');
  }

  Future<void> openNotifications(bool current) async
  {
    final enabled = await showModalBottomSheet<bool>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: SwitchListTile(
            title: Text('Notifications', style: AppTextStyles.title),
            subtitle: const Text('Receive updates about your assigned jobs.'),
            value: current,
            onChanged: (value) => Navigator.pop(context, value),
          ),
        ),
      ),
    );
    //Check Notification Selection
    if (enabled == null || enabled == current || !mounted)
    {
      return;
    }
    //Enable Notifications
    if(enabled)
    {
      await runAction(
        () async
        {
          final allowed = await notificationService.enableNotifications();
          //Check Notification Permission
          if(!allowed)
          {
            throw StateError('Unable to enable notifications');
          }
        },
        'Unable to enable notifications. '
        'Check your device permissions.',
        success: 'Notifications enabled successfully.',
      );
    }


    //Disable Notifications
    else
    {
      await runAction(
        () async
        {
          await notificationService.disableNotifications();
        },

        'Could not disable notifications.',

        success: 'Notifications disabled successfully.',
      );
    }


    // نفس الفكرة اللي عملناها عند الكستمر
    // بس هون بنستخدم runAction
    // عشان نتحكم بالتحميل ومعالجة الاخطاء
    // ونمنع اليوزر يضغط اكثر من مرة
  }

  Future<void> openNavigation(String? preference) async
  {
    final current = preference ?? 'google_maps';
    final selected = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text('Navigation app', style: AppTextStyles.title),
                subtitle: const Text('Choose your preferred app for directions.'),
              ),
              for (final app in navigationApps.entries)
                ListTile(
                  title: Text(app.value),
                  selected: app.key == current,
                  trailing: app.key == current
                      ? const Icon(Icons.check, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.pop(context, app.key),
                ),
            ],
          ),
        ),
      ),
    );

    if (selected == null || selected == current || !mounted) return;
    await runAction(
      () => users.updateNavigationApp(selected),
      'Could not save your navigation preference.',
      success: '${navigationApps[selected]} saved as your preferred app.',
    );
  }

  void openHelp()
  {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Help'),
        content: const SingleChildScrollView(
          child: Text(
            'Open Jobs to see your assigned work. Select a job to view '
            'its details and the customer’s location.\n\n'
            'Use Navigation app to choose your preferred map app. '
            'Use Notifications to change your job update preference.\n\n'
            'If an assignment is missing or your account details are '
            'incorrect, contact your manager.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context)
  {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: StreamBuilder<AppUser?>(
          stream: profileStream,
          builder: (context, snapshot)
          {
            if (snapshot.connectionState == ConnectionState.waiting)
            {
              return const Center(child: CircularProgressIndicator());
            }

            final user = snapshot.data;
            if (snapshot.hasError || user == null ||
                !user.active || user.role != UserRole.mechanic)
            {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Unable to load your mechanic profile.'),
                    TextButton(
                      onPressed: busy ? null : signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              );
            }

            return AbsorbPointer(
              absorbing: busy,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                children: [
                  // Mechanic identity
                  Row(
                    children: [
                      Avatar(
                        fullName: user.fullName,
                        size: 64,
                        backgroundColor: const Color(0xFFE9E5DA),
                        textColor: AppColors.ink,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.fullName,
                              style: AppTextStyles.title.copyWith(fontSize: 22)),
                            const SizedBox(height: 3),
                            Text('Mechanic · Torque Auto Care',
                              style: AppTextStyles.small),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 26),
                  Text('ACCOUNT', style: AppTextStyles.label.copyWith(
                    fontSize: 13,
                    letterSpacing: 0.6,
                    color: const Color(0xFF555B66),
                  )),
                  const SizedBox(height: 10),

                  // Account preferences
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      children: [
                        MenuRow(
                          icon: Icons.notifications_none_outlined,
                          title: 'Notifications',
                          onTap: () => openNotifications(user.notificationsOn),
                        ),
                        MenuRow(
                          icon: Icons.navigation_outlined,
                          title: 'Navigation app',
                          onTap: () => openNavigation(user.navigationApp),
                        ),
                        MenuRow(
                          icon: Icons.help_outline,
                          title: 'Help',
                          showDivider: false,
                          onTap: openHelp,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: MenuRow(
                      icon: Icons.logout,
                      title: 'Sign out',
                      isSignOut: true,
                      showDivider: false,
                      trailing: const Icon(Icons.chevron_right,
                        color: AppColors.toggleGrey),
                      onTap: signOut,
                    ),
                  ),
                  if (busy)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: LinearProgressIndicator(),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

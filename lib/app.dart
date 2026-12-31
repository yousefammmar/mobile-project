// Yousef (Task 1) | Screens 1–21
// Main Application Configuration

import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/routing/app_router.dart';
import 'core/routing/role_gate.dart';

// _______________ IMPORTS _______________


class TorqueAutoCareApp extends StatelessWidget
{
  const TorqueAutoCareApp({super.key});

  @override
  Widget build(BuildContext context)
  {
    return MaterialApp
    (
      //Application Settings
      debugShowCheckedModeBanner: false,
      title: 'Torque Auto Care',

      //Application Theme
      theme: AppTheme.light,

      //Application Routes
      routes: AppRouter.routes,

      //Authentication and Role Verification
      home: const RoleGate(),
    );

    // هون بنحدد الثيم الرئيسي للتطبيق
    // وبنربط الصفحات الموجودة بالروتر

    // اول اشي التطبيق رح يروح على ال RoleGate
    // عشان يتأكد اذا اليوزر عامل تسجيل دخول
    // وبناء على الرول تاعه بحدد وين يروح
  }
}
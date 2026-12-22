// Yousef (Task 1) | Screens 1–21 | Widgets pp. 11–32 (app map p. 5) | MaterialApp, theme and initial route. | Shared with Joanne, Member 3, Member 4

import 'package:flutter/material.dart';

import 'core/routing/app_router.dart';
import 'core/routing/role_gate.dart';
import 'core/theme/app_theme.dart';


class TorqueAutoCareApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Torque Auto Care',
      home: Scaffold(
        body: Center(
          child: Text('Welcome to Torque Auto Care'),
        ),
      ),
    );
  }
}
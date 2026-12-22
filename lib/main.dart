// Yousef (Task 1) | Screens 1–21 | Widgets pp. 11–32 | Firebase p. 2 | Start Firebase and launch the app. | Shared with Joanne, Member 3, Member 4

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'app.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(TorqueAutoCareApp());
}
// Yousef (Task 1) | Initialize Firebase and Launch Application

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';
import 'firebase_options.dart';

//_________________________IMPORTS_________________________


Future<void> main() async
{
  //Initialize Flutter
  WidgetsFlutterBinding.ensureInitialized();

  //Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  //Initialize Date Formatting
  await initializeDateFormatting('en');


  // هون بنجهز تنسيق التاريخ والوقت
  // قبل ما يشتغل التطبيق
  // عشان كل الصفحات تقدر تستخدم DateFormat
  // بدون ما نعمل initialization بكل صفحة


  //Run Application
  runApp(TorqueAutoCareApp());
}
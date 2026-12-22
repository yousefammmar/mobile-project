// Yousef (Task 1) | Screen 20 | Widgets p. 31 | Firebase p. 2 | Sign in for all roles and offer password reset.

import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/app_text_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/layout/logo_lockup.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/text_link.dart';
import '../../core/theme/app_colors.dart';//style
import '../../core/theme/app_text_styles.dart';//style
//_________________________IMPORTS_________________________




class SignInScreen extends StatefulWidget
{
  @override
  State <SignInScreen> createState()=>_SignInScreen();
}

class _SignInScreen extends State<SignInScreen> {
  @override
  Widget build(context)
  {
    return Scaffold
    (
      body:SafeArea
      (
        child: SingleChildScrollView
        (
          child:Column
          (
            crossAxisAlignment: CrossAxisAlignment.center,
            children: 
            [
              Text("Testing Sign in")
            ],
          )
        )
      )
    );
  }
}
// Yousef (Task 1) | Screen 20 | Widgets p. 31 | Firebase p. 2 | Sign in for all roles and offer password reset.

import 'package:flutter/material.dart';
import 'package:torque_auto_care/widgets/torque_logo.dart';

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
  final TextEditingController emailController=TextEditingController();
  final TextEditingController passwordController=TextEditingController();
  @override 
  void dispose()
  {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
  @override
  Widget build(context)
  {
    return Scaffold(
    backgroundColor: AppColors.background,
    body: SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(
          horizontal: 21,
          vertical: 32,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //logo
            LogoLockup(),
            SizedBox(height:50),
            //Text
            Text
            (
              'Sign In',
              style:AppTextStyles.heading,
            ),
            SizedBox(height:10),
            Text
            (
              'Customers, managers and mechanics all sign in here. '
              'You will see the screens that match your account.',
              style: AppTextStyles.description,
            ),
            //Email
            SizedBox(height:20),
            AppTextField
            (
              label: 'Email', 
              hint: 'Enter your email', 
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
            ),
            //Password
            SizedBox(height:20),
            PasswordField
            (
              label: 'Password', 
              hint: 'Enter your password', 
              controller: passwordController
            ),
          ],
        ),
      ),
    ),
  );
  }
}
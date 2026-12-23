// Yousef (Task 1) | Screen 20 | Widgets p. 31 | Firebase p. 2 | Sign in for all roles and offer password reset.

import 'package:flutter/material.dart';

import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/app_text_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/layout/logo_lockup.dart';
import '../../widgets/text_link.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
//_________________________IMPORTS_________________________

class SignInScreen extends StatefulWidget
{
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreen();
}

class _SignInScreen extends State<SignInScreen>
{
  //Key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  //Controllers
  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  //Dispose
  @override
  void dispose()
  {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
  //sign in
  void signIn()
  {
    if(formKey.currentState!.validate())
    {
      debugPrint("Validation successful");
      //firebase later
    }
  }
  //widget
  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      backgroundColor: AppColors.background,

      body: SafeArea
      (
        child: Padding
        (
          padding: EdgeInsets.symmetric(
            horizontal: 21,
            vertical: 32,
          ),
          child:Form
          (
            key:formKey,
            child: Column
            (
              crossAxisAlignment: CrossAxisAlignment.start,
              children:
              [
                Expanded
                (
                  child: SingleChildScrollView
                  (
                    child: Column
                    (
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children:
                      [
                        //Logo
                        LogoLockup(),

                        SizedBox(height: 50),

                        //Title
                        Text
                        (
                          'Sign in',
                          style: AppTextStyles.heading,
                        ),

                        SizedBox(height: 10),

                        //Description
                        Text
                        (
                          'Customers, managers and mechanics all sign in here. '
                          'You will see the screens that match your account.',
                          style: AppTextStyles.description,
                        ),

                        //Email
                        SizedBox(height: 20),

                        AppTextField
                        (
                          label: 'Email',
                          hint: 'Enter your email',
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.email,
                        ),

                        //Password
                        SizedBox(height: 20),

                        PasswordField
                        (
                          label: 'Password',
                          hint: 'Enter your password',
                          controller: passwordController,
                          validator:Validators.password
                        ),

                        //Forgot Password
                        SizedBox(height: 5),

                        TextLink
                        (
                          text: 'Forgot your password?',
                          onPressed: ()
                          {
                            debugPrint('Forgot password pressed');
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                //Sign In Button
                SizedBox(height: 16),

                PrimaryButton
                (
                  text: 'Sign in',
                  onPressed:signIn,
                ),

                //Create an account
                SizedBox(height: 8),

                Row
                (
                  mainAxisAlignment: MainAxisAlignment.center,

                  children:
                  [
                    Text
                    (
                      'New customer?',
                      style: AppTextStyles.description,
                    ),

                    SizedBox(width: 5),

                    TextLink
                    (
                      text: 'Create an account',
                      onPressed: ()
                      {
                        debugPrint('Create an account pressed');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
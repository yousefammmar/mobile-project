// Yousef (Task 1) | Screen 20 | Widgets p. 31 | Firebase p. 2 | Sign in for all roles and offer password reset.

import 'package:flutter/material.dart';

import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/app_text_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/layout/logo_lockup.dart';
import '../../widgets/text_link.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/auth_service.dart';

import 'sign_up_screen.dart';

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
  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  //Firebase Authentication
  final AuthService authService = AuthService();

  //Loading
  bool isLoading = false;

  //Dispose
  @override
  void dispose()
  {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }
  //sign in
  Future <void> signIn() async
  {
    if(isLoading || !formKey.currentState!.validate())
    {
      return;
    }
    setState(() 
    {
      isLoading=true;
    });
    try
    {
      User? user = await authService.signIn(
        emailController.text,
        passwordController.text,
      );

      if(!mounted) return;

      if(user != null)
      {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Signed in successfully'),
            backgroundColor: AppColors.success,
          ),
        );

        //Role-based navigation later
      }
    }
    on FirebaseAuthException catch(error)
    {
      if(!mounted) return;
      //testing the error on firebase 
      debugPrint('Firebase Error Code: ${error.code}');
      debugPrint('Firebase Error Message: ${error.message}');
      String message;
      switch(error.code)
      {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password';
          break;

        case 'invalid-email':
          message = 'Invalid email address';
          break;

        case 'user-disabled':
          message = 'This account has been disabled';
          break;

        case 'too-many-requests':
          message = 'Too many attempts. Please try again later';
          break;

        case 'network-request-failed':
          message = 'Check your internet connection';
          break;

        default:
          message = 'Unable to sign in';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
    catch(error)
    {
      if(!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong'),
          backgroundColor: Colors.red,
        ),
      );
    }
    finally
    {
      if(mounted)
      {
        setState(() 
        {
          isLoading=false;
        });
      }
    }
  }
  //Forgot Password
  Future<void> forgotPassword() async
  {
    String email = emailController.text.trim();

    //Validate email
    String? error = Validators.email(email);

    if(error != null)
    {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: Colors.red,
        ),
      );

      return;
    }

    try
    {
      await authService.resetPassword(email);

      if(!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'If an account exists, a password reset email has been sent.',
          ),
          backgroundColor: AppColors.success,
        ),
      );
    }

    on FirebaseAuthException catch(error)
    {
      if(!mounted) return;

      String message;

      switch(error.code)
      {
        case 'invalid-email':
          message = 'Invalid email address';
          break;

        case 'too-many-requests':
          message = 'Please try again later';
          break;

        case 'network-request-failed':
          message = 'Check your internet connection';
          break;

        default:
          message = 'Unable to process your request';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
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
                          onPressed: forgotPassword,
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
                  isLoading: isLoading,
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
                        Navigator.push
                        (
                          context,
                          MaterialPageRoute
                          (
                            builder:(context) => SignUpScreen(),
                          )
                        );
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
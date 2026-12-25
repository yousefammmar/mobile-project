// Yousef (Task 1) | Screen 21 | Widgets p. 32 | Firebase pp. 2, 11 | Create a customer account.

import 'package:flutter/material.dart';

import '../../core/utils/validators.dart';
import '../../services/auth_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/fields/app_text_field.dart';
import '../../widgets/fields/password_field.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/fields/terms_checkbox.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/text_link.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';


//_________________________IMPORTS_________________________

class SignUpScreen extends StatefulWidget
{
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreen();
}

class _SignUpScreen extends State<SignUpScreen>
{
  //Form Key
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  //Controllers
  final TextEditingController nameController = TextEditingController();

  final TextEditingController emailController = TextEditingController();

  final TextEditingController phoneController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  //Firebase Authentication
  final AuthService authService = AuthService();

  //Variables
  bool agreeToTerms = false;
  bool isLoading = false;

  //Dispose
  @override
  void dispose()
  {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  //Create Account
  Future<void> signUp()
  async {
    if(!agreeToTerms || isLoading)
    {
      return;
    }
    //Validate Form
    if(!formKey.currentState!.validate())
    {
      return;
    }

    //Start Loading
    setState(()
    {
      isLoading = true;
    });

    try
    {
      //Create Customer Account
      await authService.signUp(
        fullName: nameController.text,
        email: emailController.text,
        phone: '+962${phoneController.text}',
        password: passwordController.text,
        termsAccepted: agreeToTerms,
      );

      if(!mounted) return;

      //Success Message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Account created successfully'),
          backgroundColor: AppColors.success,
        ),
      );

      //Return to Sign In
      Navigator.pop(context);
    }

    on FirebaseAuthException catch(error)
    {
      if(!mounted) return;

      debugPrint('Firebase Error Code: ${error.code}');

      String message;

      switch(error.code)
      {
        case 'email-already-in-use':
          message = 'This email is already registered';
          break;

        case 'invalid-email':
          message = 'Invalid email address';
          break;

        case 'weak-password':
          message = 'Please enter a stronger password';
          break;

        case 'network-request-failed':
          message = 'Check your internet connection';
          break;

        case 'too-many-requests':
          message = 'Please try again later';
          break;

        default:
          message = 'Unable to create account';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }

    on StateError catch(error)
    {
      if(!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.message),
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
          isLoading = false;
        });
      }
    }
  }

  //Widget
  @override
  Widget build(BuildContext context)
  {
    return Scaffold
    (
      backgroundColor: AppColors.background,

      //App Bar
      appBar: AppBar
      (
        title: Text('Sign up'),
        centerTitle: true,
      ),

      body: SafeArea
      (
        child: Padding
        (
          padding: EdgeInsets.symmetric(
            horizontal: 21,
            vertical: 20,
          ),

          child: Form
          (
            key: formKey,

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
                        //Heading
                        Text
                        (
                          'Create your account',
                          style: AppTextStyles.heading,
                        ),

                        SizedBox(height: 10),

                        //Description
                        Text
                        (
                          'For customers. Managers and mechanics '
                          'get their account from the company.',
                          style: AppTextStyles.description,
                        ),

                        SizedBox(height: 25),

                        //Full Name
                        AppTextField
                        (
                          label: 'Full name',
                          hint: 'Enter your full name',
                          controller: nameController,
                          validator: Validators.fullName,
                        ),

                        SizedBox(height: 20),

                        //Email
                        AppTextField
                        (
                          label: 'Email',
                          hint: 'Enter your email',
                          controller: emailController,
                          keyboardType: TextInputType.emailAddress,
                          validator: Validators.email,
                        ),

                        SizedBox(height: 20),

                        //Phone Number
                        //PhoneField will be added here
                        PhoneField
                        (
                          controller: phoneController
                        ),
                        SizedBox(height:20),
                        //Password
                        PasswordField
                        (
                          label: 'Password',
                          hint: 'At least 8 characters',
                          controller: passwordController,
                          validator: Validators.newPassword,
                        ),

                        SizedBox(height: 20),

                        //Terms and Privacy Policy
                        //TermsCheckbox will be added here
                        TermsCheckbox
                        (
                          value: agreeToTerms, 
                          onChanged: (value)
                          {
                            setState(
                              ()
                              {
                                agreeToTerms=value;
                              }
                              );
                          }
                        )
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 16),

                //Create Account Button
                PrimaryButton
                (
                  text: 'Create account',
                  isLoading: isLoading,
                  onPressed: agreeToTerms ? signUp : null,
                ),

                SizedBox(height: 8),

                //Already have an account
                Row
                (
                  mainAxisAlignment: MainAxisAlignment.center,

                  children:
                  [
                    Text
                    (
                      'Already have an account?',
                      style: AppTextStyles.description,
                    ),

                    SizedBox(width: 5),

                    TextLink
                    (
                      text: 'Sign in',
                      onPressed: ()
                      {
                        Navigator.pop(context);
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
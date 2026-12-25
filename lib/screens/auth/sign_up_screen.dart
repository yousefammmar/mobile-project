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
  void signUp()
  {
    if(!agreeToTerms || isLoading)
    {
      return;
    }
    if(formKey.currentState!.validate())
    {
      debugPrint('Validation successful');

      //Firebase registration later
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
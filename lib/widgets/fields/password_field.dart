// Yousef (Task 1) | Screens 20–21 | Widgets pp. 31–32 (L18) | Password entry with a visibility toggle.

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_text_field.dart';
class PasswordField extends StatefulWidget
{
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;

  const PasswordField
  (
    {
      super.key, 
      required this.label, 
      required this.hint, 
      required this.controller, 
      this.validator
    }
  );
  @override
  State<PasswordField> createState()=>_PasswordField();
}

class _PasswordField extends State<PasswordField> {
  bool hidePassword=true;
  @override
  Widget build(BuildContext context) 
  {
    // TODO: implement build
    return AppTextField
    (
      label: widget.label, 
      hint: widget.hint, 
      controller: widget.controller,
      validator: widget.validator,
      obscureText: hidePassword,
      suffixIcon: IconButton
      (
        onPressed: ()
        {
          setState(()
          {
            hidePassword=!hidePassword;
          }
          );
        }
      ,
        icon: Icon
        (
          hidePassword? Icons.visibility_off_outlined : Icons.visibility_outlined, 
          color: AppColors.toggleGrey
        )
      ),
    );
  }
}

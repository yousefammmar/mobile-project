// Yousef (Task 1) | Screens 2, 21 | Widgets pp. 12–13, 32 (L16) | Phone entry with a country code. | Shared with Joanne

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:torque_auto_care/core/utils/validators.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import 'app_text_field.dart';
class PhoneField extends StatelessWidget
{
  final TextEditingController controller;
  final String label;
  final String hint;

  const PhoneField
  ({
    super.key,
    required this.controller,
    this.label = 'Phone number',
    this.hint = '7XXXXXXXX',
  });

  @override
  Widget build(BuildContext context)
  {
    return Column
    (
      crossAxisAlignment: CrossAxisAlignment.start,

      children:
      [
        //Label
        Text
        (
          label,
          style: AppTextStyles.label,
        ),

        SizedBox(height: 8),

        //Phone Number
        TextFormField
        (
          controller: controller,
          keyboardType: TextInputType.phone,
          style: AppTextStyles.body,
          validator: Validators.phone,

          inputFormatters:
          [
            TextInputFormatter.withFunction(
              (oldValue, newValue)
              {
                String number = newValue.text;

                //Remove spaces and hyphens
                number = number.replaceAll(
                  RegExp(r'[\s-]'),
                  '',
                );

                //Remove country code
                if(number.startsWith('+962'))
                {
                  number = number.substring(4);
                }

                //Remove leading zero
                if(number.startsWith('0'))
                {
                  number = number.substring(1);
                }

                //Allow only nine digits
                if(!RegExp(r'^[0-9]{0,9}$').hasMatch(number))
                {
                  return oldValue;
                }

                if(number == newValue.text)
                {
                  return newValue;
                }

                return TextEditingValue(
                  text: number,
                  selection: TextSelection.collapsed(
                    offset: number.length,
                  ),
                );
              },
            ),
          ],

          decoration: InputDecoration
          (
            hintText: hint,

            //Jordan Flag and Country Code
            prefixIcon: Padding
            (
              padding: EdgeInsets.only(
                left: 16,
                right: 12,
              ),

              child: Row
              (
                mainAxisSize: MainAxisSize.min,

                children:
                [
                  Text
                  (
                    '🇯🇴',
                    style: TextStyle(fontSize: 20),
                  ),

                  SizedBox(width: 8),

                  Text
                  (
                    '+962',
                    style: AppTextStyles.body,
                  ),

                  SizedBox(width: 12),

                  Container
                  (
                    width: 1,
                    height: 24,
                    color: AppColors.lightGrey,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

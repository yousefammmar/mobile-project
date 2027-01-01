// Member 3 (Task 3) | Screen 10 | Widgets p. 21 (L27) | Filter the manager request list by status.

import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_text_styles.dart';
import '../models/request_status.dart';

class FilterChipRow extends StatelessWidget
{
    //Selected Filter
    final String selected;

    //Available Filters
    final Map<String, String> options;

    //Filter Selection Action
    final ValueChanged<String> onChanged;

    //Constructor
    const FilterChipRow({
      super.key,
      required this.selected,
      required this.options,
      required this.onChanged,
    });

    Widget build(BuildContext context)
    {
        //Scrollable Filter Row
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,

          child: Row(
            children: [
              //Create a chip for each Filter
              for(final option in options.entries)
                Padding(
                  padding: const EdgeInsets.only(right: 8),

                  child: ChoiceChip(
                    label: Text(option.value),

                    //Check if the Filter is Selected
                    selected: selected == option.key,

                    //Change Selected Filter
                    onSelected: (value){
                      if(value)
                      {
                          onChanged(option.key);
                      }
                    },

                    //Chip Colors
                    selectedColor: AppColors.ink,
                    backgroundColor: AppColors.white,

                    //Text Style
                    labelStyle: AppTextStyles.label.copyWith(
                      color: selected == option.key
                          ? AppColors.white
                          : AppColors.ink,
                    ),

                    //Chip Shape and Border
                    shape: const StadiumBorder(),
                    side: const BorderSide(
                      color: AppColors.lightGrey,
                    ),

                    showCheckmark: false,
                  ),
                )
            ],
          ),
        );
    }
}
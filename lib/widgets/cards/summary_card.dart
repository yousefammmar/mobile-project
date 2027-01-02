// Joanne (Task 2) | Screens 4, 17 | Widgets pp. 15, 28 (L13) | Booking confirmation and completed job summaries. | Shared with Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class SummaryCard extends StatelessWidget
{
  final List<SummaryRow> rows;

  const SummaryCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context)
  {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            for (int i = 0; i < rows.length; i++) ...[
              if (i > 0) const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Divider(height: 1),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(rows[i].label, style: AppTextStyles.small),
                  Text(rows[i].value, style: AppTextStyles.title),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class SummaryRow
{
  final String label;
  final String value;

  const SummaryRow({required this.label, required this.value});
}

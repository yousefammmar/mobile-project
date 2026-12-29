// Member 3 (Task 3) | Screens 2, 9, 11, 15–16 | Widgets pp. 12–13, 20, 22, 26–27 (L12) | Selected service or labelled customer, vehicle and address rows. | Shared with Joanne, Member 4

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';


class InfoCard extends StatelessWidget
{
  final List<Widget> children;

  const InfoCard({super.key, required this.children});

  @override
  Widget build(BuildContext context)
  {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for(int i = 0; i < children.length; i++) ...[
            if(i > 0) const Divider(height: 1, indent: 16, endIndent: 16),
            children[i],
          ],
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget
{
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;
  final VoidCallback? onTap;

  const InfoRow({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context)
  {
    return ListTile(
      minLeadingWidth: 20,
      leading: Icon(icon, color: const Color(0xFF555B66)),
      title: Text(label, style: AppTextStyles.small),
      subtitle: Text(value, style: AppTextStyles.title),
      trailing: trailing,
      onTap: onTap,
    );
  }
}
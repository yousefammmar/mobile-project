import 'package:flutter/material.dart';

class TorqueLogo extends StatelessWidget {
  const TorqueLogo({super.key, this.size = 96});

  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: Image.asset(
        'assets/images/torque_logo.png',
        width: size,
        height: size,
        semanticLabel: 'Torque Auto Care',
      ),
    );
  }
}

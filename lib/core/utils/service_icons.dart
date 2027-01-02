// Joanne (Task 2) | Screens 1–2, 5, 8, 10, 13–14, 17–18 | Widgets pp. 11–13, 16, 19, 21, 24–25, 28–29 (icons p. 7) | Match service identifiers to Material icons. | Shared with Member 4

import 'package:flutter/material.dart';

class ServiceIcons
{
  // Get Material Icon based on Service Key
  static IconData getIcon(String key)
  {
    switch (key.toLowerCase())
    {
      case 'oil':
      case 'oil_change':
        return Icons.oil_barrel_outlined;
      case 'brakes':
      case 'brake_service':
      case 'brake':
        return Icons.car_repair_outlined;
      case 'battery':
        return Icons.battery_charging_full_outlined;
      case 'tires':
      case 'tire_rotation':
        return Icons.tire_repair_outlined;
      case 'engine':
      case 'diagnostic':
        return Icons.settings_outlined;
      default:
        return Icons.build_outlined;
    }
  }
}

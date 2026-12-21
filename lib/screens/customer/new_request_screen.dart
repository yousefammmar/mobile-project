// Joanne (Task 2) | Screen 2 | Widgets pp. 12–13 | Firebase pp. 7, 10 | New request with vehicle, address, phone and appointment fields.

import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../core/utils/duration_formatter.dart';
import '../../core/utils/validators.dart';
import '../../models/address.dart';
import '../../models/service.dart';
import '../../models/service_request.dart';
import '../../models/vehicle.dart';
import '../../services/address_service.dart';
import '../../services/request_service.dart';
import '../../services/vehicle_service.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/notice_card.dart';
import '../../widgets/date_sheet.dart';
import '../../widgets/fields/app_text_field.dart';
import '../../widgets/fields/dropdown_field.dart';
import '../../widgets/fields/phone_field.dart';
import '../../widgets/layout/section_label.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/service_icon_tile.dart';

// Member 4 (Task 4) | Screens 15–16 | Widgets pp. 26–27 | Firebase pp. 7, 10 | Assigned job and in-progress view with timer, start and finish actions.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/utils/date_formatter.dart';
import '../../models/request_status.dart';
import '../../models/service_request.dart';
import '../../services/launcher_service.dart';
import '../../services/request_service.dart';
import '../../widgets/buttons/directions_button.dart';
import '../../widgets/buttons/primary_button.dart';
import '../../widgets/buttons/round_icon_button.dart';
import '../../widgets/buttons/success_button.dart';
import '../../widgets/cards/info_card.dart';
import '../../widgets/cards/status_banner.dart';
import '../../widgets/layout/page_heading.dart';
import '../../widgets/layout/title_bar.dart';
import '../../widgets/status_chip.dart';

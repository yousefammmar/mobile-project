import 'package:flutter_test/flutter_test.dart';
import 'package:torque_auto_care/app.dart';

void main() {
  testWidgets('Torque Auto Care app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TorqueAutoCareApp());
  });
}

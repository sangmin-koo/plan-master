import 'package:flutter_test/flutter_test.dart';
import 'package:plan_master/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const PlanMasterApp());
    expect(find.byType(PlanMasterApp), findsOneWidget);
  });
}

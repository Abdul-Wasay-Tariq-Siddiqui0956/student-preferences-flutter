import 'package:flutter_test/flutter_test.dart';
import 'package:smiu_mobile_lab01/main.dart';

void main() {
  testWidgets('SMIU Student Card test', (WidgetTester tester) async {
    await tester.pumpWidget(const SMIUStudentApp());

    expect(find.text('SMIU Student Card'), findsOneWidget);
    expect(find.text('Complete Lab'), findsOneWidget);
  });
}
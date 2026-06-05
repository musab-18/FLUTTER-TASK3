import 'package:flutter_test/flutter_test.dart';

import 'package:intern_3/app.dart';

void main() {
  testWidgets('shows splash screen on launch', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskManagerApp());

    expect(find.text('Task Manager'), findsOneWidget);
  });
}

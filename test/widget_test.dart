import 'package:flutter_test/flutter_test.dart';

import 'package:mentora/app.dart';

void main() {
  testWidgets('MentoraApp renders HomeScreen shell', (WidgetTester tester) async {
    await tester.pumpWidget(const MentoraApp());

    expect(find.text('MENTORA'), findsOneWidget);
    expect(find.text('Welcome to MENTORA'), findsOneWidget);
  });
}

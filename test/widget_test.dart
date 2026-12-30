import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mentora/app.dart';
import 'package:mentora/theme/app_colors.dart';
import 'package:mentora/theme/app_theme.dart';

void main() {
  testWidgets('MentoraApp applies Material 3 educational theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MentoraApp());

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, isTrue);
    expect(materialApp.darkTheme?.useMaterial3, isTrue);
    expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.lightBackground);
    expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.darkBackground);

    expect(find.text('MENTORA'), findsOneWidget);
    expect(find.text('Welcome to MENTORA'), findsOneWidget);
  });
}

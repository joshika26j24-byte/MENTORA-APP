import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:mentora/app.dart';
import 'package:mentora/routes/app_routes.dart';
import 'package:mentora/screens/add_tutor_screen.dart';
import 'package:mentora/screens/home_screen.dart';
import 'package:mentora/screens/main_shell.dart';
import 'package:mentora/screens/my_records_screen.dart';
import 'package:mentora/screens/splash_screen.dart';
import 'package:mentora/screens/tutor_board_screen.dart';
import 'package:mentora/services/mentora_service.dart';
import 'package:mentora/theme/app_colors.dart';
import 'package:mentora/theme/app_theme.dart';
import 'package:mentora/widgets/mentora_logo.dart';
import 'package:mentora/widgets/tutor_profile_card.dart';
import 'package:mentora/widgets/tutor_summary_card.dart';

Future<void> _pumpAppPastSplash(WidgetTester tester) async {
  await tester.pumpWidget(const MentoraApp());
  await tester.pump(const Duration(milliseconds: 1500));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('SplashScreen displays branding and transitions smoothly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MentoraApp());

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(MentoraLogo), findsOneWidget);
    expect(find.text('MENTORA'), findsOneWidget);
    expect(find.text('Personal Tutoring & Study Hub'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('MentoraApp applies Material 3 educational theme', (
    WidgetTester tester,
  ) async {
    await _pumpAppPastSplash(tester);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.theme?.useMaterial3, isTrue);
    expect(materialApp.darkTheme?.useMaterial3, isTrue);
    expect(AppTheme.light.colorScheme.brightness, Brightness.light);
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.lightBackground);
    expect(AppTheme.dark.scaffoldBackgroundColor, AppColors.darkBackground);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Welcome to MENTORA'), findsOneWidget);
    expect(find.byType(TutorSummaryCard), findsOneWidget);
    expect(find.text('Tutor Board Summary'), findsOneWidget);
    expect(find.text('Mathematics'), findsOneWidget);
  });

  testWidgets('Smooth bottom navigation switches across all four screens', (
    WidgetTester tester,
  ) async {
    await _pumpAppPastSplash(tester);

    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Tutor Board'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TutorBoardScreen), findsOneWidget);
    expect(find.byType(TutorProfileCard), findsWidgets);
    expect(find.text('Dr. Ananya Rao'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Add Tutor'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AddTutorScreen), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('My Records'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MyRecordsScreen), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('Quick navigation, empty board action, and named routes work', (
    WidgetTester tester,
  ) async {
    await _pumpAppPastSplash(tester);

    final boardShortcut = find.text('Browse available tutors and subjects');
    await tester.scrollUntilVisible(boardShortcut, 200);
    await tester.tap(boardShortcut);
    await tester.pumpAndSettle();
    expect(find.byType(TutorBoardScreen), findsOneWidget);
    expect(find.text('Prof. Vikram Menon'), findsOneWidget);

    final BuildContext context = tester.element(find.byType(TutorBoardScreen));
    Navigator.of(context).pushNamed(AppTab.myRecords.routeName);
    await tester.pumpAndSettle();
    expect(find.byType(MyRecordsScreen), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.tutorBoard,
          service: MentoraService(initialTutors: const []),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Register Tutor'));
    await tester.pumpAndSettle();
    expect(find.byType(AddTutorScreen), findsOneWidget);
  });
}

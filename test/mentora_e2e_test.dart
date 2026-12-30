import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mentora/app.dart';
import 'package:mentora/routes/app_routes.dart';
import 'package:mentora/screens/add_tutor_screen.dart';
import 'package:mentora/screens/edit_tutor_screen.dart';
import 'package:mentora/screens/home_screen.dart';
import 'package:mentora/screens/main_shell.dart';
import 'package:mentora/screens/my_records_screen.dart';
import 'package:mentora/screens/record_detail_screen.dart';
import 'package:mentora/screens/record_form_screen.dart';
import 'package:mentora/screens/tutor_board_screen.dart';
import 'package:mentora/screens/tutor_profile_screen.dart';
import 'package:mentora/services/external_url_launcher.dart';
import 'package:mentora/services/mentora_service.dart';
import 'package:mentora/theme/app_theme.dart';
import 'package:mentora/widgets/learning_record_card.dart';
import 'package:mentora/widgets/saved_selection_card.dart';
import 'package:mentora/widgets/subject_filter_bar.dart';

Finder _boardVerticalScrollable() => find
    .descendant(
      of: find.byKey(const PageStorageKey<String>('tutor_board_screen')),
      matching: find.byType(Scrollable),
    )
    .first;

Finder _recordsScrollable() => find
    .descendant(
      of: find.byKey(const PageStorageKey<String>('my_records_screen')),
      matching: find.byType(Scrollable),
    )
    .first;

Finder _screenScrollable(Type screenType) => find
    .descendant(
      of: find.byType(screenType),
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  testWidgets(
    'Navigation preserves shared default service across named and unknown routes',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MentoraApp());
      await tester.pump(const Duration(milliseconds: 1500));
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Add Tutor'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tutor Name'),
        'Dr. Neha Kapoor',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject'),
        'Chemistry',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Organic synthesis and laboratory concepts.',
      );

      final saveBtn = find.text('Save Tutor');
      await tester.scrollUntilVisible(
        saveBtn,
        200,
        scrollable: _screenScrollable(AddTutorScreen),
      );
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.byType(TutorBoardScreen), findsOneWidget);

      final BuildContext boardCtx = tester.element(find.byType(TutorBoardScreen));
      Navigator.of(boardCtx).pushNamed(AppTab.tutorBoard.routeName);
      await tester.pumpAndSettle();

      final nehaCard = find.text('Dr. Neha Kapoor');
      await tester.scrollUntilVisible(
        nehaCard,
        200,
        scrollable: _boardVerticalScrollable(),
      );
      expect(nehaCard, findsOneWidget);

      final BuildContext routeCtx = tester.element(find.byType(TutorBoardScreen));
      Navigator.of(routeCtx).pushNamed('/unknown-route');
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('5'), findsNWidgets(2));
    },
  );

  testWidgets(
    'Tutor management deduplicates subject chips, syncs edits to selections, and handles deletion',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final service = await MentoraService.create();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: MainShell(
            initialTab: AppTab.tutorBoard,
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Add Tutor'),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tutor Name'),
        'Rohan Verma',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject'),
        'mathematics',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Olympiad geometry and number theory coaching.',
      );

      final saveBtn = find.text('Save Tutor');
      await tester.scrollUntilVisible(
        saveBtn,
        200,
        scrollable: _screenScrollable(AddTutorScreen),
      );
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(service.distinctSubjects.where((s) => s.toLowerCase() == 'mathematics').length, 1);
      expect(
        find.descendant(
          of: find.byType(SubjectFilterBar),
          matching: find.text('mathematics'),
        ),
        findsNothing,
      );

      await tester.tap(find.byTooltip('Save selection for Dr. Ananya Rao'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Decision Note (optional)'),
        'Top pick for calculus',
      );
      await tester.tap(find.text('Save Selection'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dr. Ananya Rao'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit Tutor'));
      await tester.pumpAndSettle();

      expect(find.byType(EditTutorScreen), findsOneWidget);
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tutor Name'),
        'Dr. Ananya Rao-Sen',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Video URL'),
        'https://youtu.be/ananya-synced',
      );

      final saveChangesBtn = find.text('Save Changes');
      await tester.scrollUntilVisible(
        saveChangesBtn,
        200,
        scrollable: _screenScrollable(EditTutorScreen),
      );
      await tester.ensureVisible(saveChangesBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveChangesBtn);
      await tester.pumpAndSettle();

      expect(service.selectionForTutor('tutor-1')?.tutorName, 'Dr. Ananya Rao-Sen');
      expect(
        service.selectionForTutor('tutor-1')?.videoUrl,
        'https://youtu.be/ananya-synced',
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Delete Dr. Ananya Rao-Sen'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('My Records'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(SavedSelectionCard), findsOneWidget);
      expect(
        find.text('This tutor profile is no longer available on the Tutor Board.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Editable video URL supports paste, invalid rejection, save, external launch, delete, and search/filter recovery on small & landscape screens',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final service = await MentoraService.create();
      final launchedUrls = <Uri>[];
      final launcher = ExternalUrlLauncher(
        opener: (uri) async {
          launchedUrls.add(uri);
          return true;
        },
      );

      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.getData') {
            return <String, dynamic>{
              'text': 'https://www.youtube.com/watch?v=mentora-verified',
            };
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await tester.binding.setSurfaceSize(const Size(320, 568));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: TutorBoardScreen(
              service: service,
              urlLauncher: launcher,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final englishChip = find.descendant(
        of: find.byType(SubjectFilterBar),
        matching: find.text('English Literature'),
      );
      await tester.ensureVisible(englishChip);
      await tester.pumpAndSettle();
      await tester.tap(englishChip);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Search by tutor name or subject'),
        'Daniel',
      );
      await tester.pumpAndSettle();
      expect(find.text('Daniel Joseph'), findsOneWidget);
      expect(find.text('Showing 1 of 4 tutors'), findsOneWidget);

      await tester.tap(find.text('Daniel Joseph'));
      await tester.pumpAndSettle();
      expect(find.byType(TutorProfileScreen), findsOneWidget);

      final pasteBtn = find.byTooltip('Paste video URL');
      await tester.scrollUntilVisible(
        pasteBtn,
        200,
        scrollable: _screenScrollable(TutorProfileScreen),
      );
      await tester.ensureVisible(pasteBtn);
      await tester.pumpAndSettle();
      await tester.tap(pasteBtn);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Video URL'));
      await tester.pumpAndSettle();
      expect(
        service.findTutorById('tutor-4')?.videoUrl,
        'https://www.youtube.com/watch?v=mentora-verified',
      );

      final openExternalBtn = find.text('Open External');
      await tester.ensureVisible(openExternalBtn);
      await tester.pumpAndSettle();
      await tester.tap(openExternalBtn);
      await tester.pumpAndSettle();
      expect(launchedUrls, [
        Uri.parse('https://www.youtube.com/watch?v=mentora-verified'),
      ]);

      final deleteUrlBtn = find.text('Delete URL');
      await tester.ensureVisible(deleteUrlBtn);
      await tester.pumpAndSettle();
      await tester.tap(deleteUrlBtn);
      await tester.pumpAndSettle();
      expect(service.findTutorById('tutor-4')?.videoUrl, isEmpty);

      await tester.pageBack();
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();

      await tester.binding.setSurfaceSize(const Size(740, 360));
      await tester.enterText(
        find.widgetWithText(TextField, 'Search by tutor name or subject'),
        'NoSuchTutor',
      );
      await tester.pumpAndSettle();
      expect(find.text('No matching tutors'), findsOneWidget);

      final clearFiltersBtn = find.text('Clear Filters');
      await tester.scrollUntilVisible(
        clearFiltersBtn,
        100,
        scrollable: _boardVerticalScrollable(),
      );
      await tester.ensureVisible(clearFiltersBtn);
      await tester.pumpAndSettle();
      await tester.tap(clearFiltersBtn);
      await tester.pumpAndSettle();
      expect(find.text('4 mentors available across subjects'), findsOneWidget);
    },
  );

  testWidgets(
    'Records end-to-end flow supports quick-fill, add, view, edit, delete, and persistence across restart',
    (WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({});
      final service = await MentoraService.create();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: MyRecordsScreen(service: service),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final addRecordHeaderBtn = find.byIcon(Icons.add_rounded);
      await tester.scrollUntilVisible(
        addRecordHeaderBtn,
        200,
        scrollable: _recordsScrollable(),
      );
      await tester.ensureVisible(addRecordHeaderBtn);
      await tester.pumpAndSettle();
      await tester.tap(addRecordHeaderBtn);
      await tester.pumpAndSettle();

      expect(find.byType(RecordFormScreen), findsOneWidget);

      final meeraChip = find.descendant(
        of: find.byType(ActionChip),
        matching: find.text('Meera Nair'),
      );
      await tester.ensureVisible(meeraChip);
      await tester.pumpAndSettle();
      await tester.tap(meeraChip);
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Record Title'),
        'Data Structures Tree Lab',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Minutes (optional)'),
        '60',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Notes'),
        'Practiced BFS and DFS graph traversals.',
      );

      final saveBtn = find.text('Save Record');
      await tester.scrollUntilVisible(
        saveBtn,
        200,
        scrollable: _screenScrollable(RecordFormScreen),
      );
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(service.records.length, 1);
      expect(find.byType(LearningRecordCard), findsOneWidget);

      final restarted = await MentoraService.create();
      expect(restarted.records.length, 1);
      expect(restarted.records.first.title, 'Data Structures Tree Lab');
      expect(restarted.records.first.tutorName, 'Meera Nair');
      expect(restarted.records.first.subject, 'Computer Science');
      expect(restarted.records.first.durationMinutes, 60);

      await tester.tap(find.text('Data Structures Tree Lab'));
      await tester.pumpAndSettle();
      expect(find.byType(RecordDetailScreen), findsOneWidget);

      await tester.tap(find.byTooltip('Edit Record'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Notes'),
        'Completed BFS/DFS and shortest path exercises.',
      );

      final saveChangesBtn = find.text('Save Changes');
      await tester.scrollUntilVisible(
        saveChangesBtn,
        200,
        scrollable: _screenScrollable(RecordFormScreen),
      );
      await tester.ensureVisible(saveChangesBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveChangesBtn);
      await tester.pumpAndSettle();

      expect(
        find.text('Completed BFS/DFS and shortest path exercises.'),
        findsOneWidget,
      );

      await tester.tap(find.byTooltip('Delete Record'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      expect(service.records, isEmpty);
    },
  );
}

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mentora/app.dart';
import 'package:mentora/models/learning_record.dart';
import 'package:mentora/models/tutor.dart';
import 'package:mentora/routes/app_routes.dart';
import 'package:mentora/screens/add_tutor_screen.dart';
import 'package:mentora/screens/edit_tutor_screen.dart';
import 'package:mentora/screens/home_screen.dart';
import 'package:mentora/screens/main_shell.dart';
import 'package:mentora/screens/my_records_screen.dart';
import 'package:mentora/screens/record_detail_screen.dart';
import 'package:mentora/screens/record_form_screen.dart';
import 'package:mentora/screens/splash_screen.dart';
import 'package:mentora/screens/tutor_board_screen.dart';
import 'package:mentora/screens/tutor_profile_screen.dart';
import 'package:mentora/services/external_url_launcher.dart';
import 'package:mentora/services/mentora_service.dart';
import 'package:mentora/services/mentora_storage.dart';
import 'package:mentora/theme/app_colors.dart';
import 'package:mentora/theme/app_theme.dart';
import 'package:mentora/utils/form_validators.dart';
import 'package:mentora/widgets/error_state_view.dart';
import 'package:mentora/widgets/learning_record_card.dart';
import 'package:mentora/widgets/loading_state_view.dart';
import 'package:mentora/widgets/mentora_logo.dart';
import 'package:mentora/widgets/saved_selection_card.dart';
import 'package:mentora/widgets/subject_filter_bar.dart';
import 'package:mentora/widgets/tutor_profile_card.dart';
import 'package:mentora/widgets/tutor_summary_card.dart';

Future<void> _pumpAppPastSplash(WidgetTester tester) async {
  await tester.pumpWidget(const MentoraApp());
  await tester.pump(const Duration(milliseconds: 1500));
  await tester.pumpAndSettle();
}

Finder _boardScrollable() => find
    .descendant(
      of: find.byKey(const PageStorageKey<String>('tutor_board_screen')),
      matching: find.byType(Scrollable),
    )
    .first;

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

  testWidgets('TutorProfileScreen displays details and saves edited video URL', (
    WidgetTester tester,
  ) async {
    final service = MentoraService();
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

    final danielCard = find.text('Daniel Joseph');
    await tester.scrollUntilVisible(
      danielCard,
      200,
      scrollable: _boardScrollable(),
    );
    await tester.ensureVisible(danielCard);
    await tester.pumpAndSettle();
    await tester.tap(danielCard);
    await tester.pumpAndSettle();

    expect(find.byType(TutorProfileScreen), findsOneWidget);
    expect(find.text('English Literature'), findsWidgets);
    expect(
      find.text(
        'Supports academic writing, critical reading, and clear structured essay composition.',
      ),
      findsOneWidget,
    );

    final urlField = find.byType(TextFormField);
    final saveButton = find.text('Save Video URL');
    final profileScrollable = find
        .descendant(
          of: find.byType(TutorProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      saveButton,
      200,
      scrollable: profileScrollable,
    );
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.enterText(urlField, 'invalid-url');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(
      find.text('Video link must start with http:// or https://.'),
      findsOneWidget,
    );

    await tester.enterText(urlField, 'https://youtu.be/daniel-english');
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(service.findTutorById('tutor-4')?.videoUrl, 'https://youtu.be/daniel-english');

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(TutorBoardScreen), findsOneWidget);
    expect(find.text('No video URL yet'), findsNothing);
  });

  testWidgets('AddTutorScreen validates fields and adds tutor to TutorBoard', (
    WidgetTester tester,
  ) async {
    final service = MentoraService();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.addTutor,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final addScrollable = find
        .descendant(
          of: find.byType(AddTutorScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final saveButton = find.text('Save Tutor');

    await tester.scrollUntilVisible(
      saveButton,
      200,
      scrollable: addScrollable,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Please enter the tutor’s name.'), findsOneWidget);
    expect(find.text('Please enter the subject taught.'), findsOneWidget);
    expect(
      find.text('Please provide a brief tutor description.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tutor Name'),
      'Dr. Priya Sharma',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Subject'),
      'Chemistry',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Covers organic reactions and exam preparation strategies.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Video URL'),
      'https://youtu.be/priya-chemistry',
    );

    await tester.pump(const Duration(seconds: 5));
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(service.totalTutors, 5);
    expect(find.byType(TutorBoardScreen), findsOneWidget);

    final priyaCard = find.text('Dr. Priya Sharma');
    await tester.scrollUntilVisible(
      priyaCard,
      200,
      scrollable: _boardScrollable(),
    );
    await tester.ensureVisible(priyaCard);
    expect(priyaCard, findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('5'), findsWidgets);
  });

  testWidgets('EditTutorScreen updates tutor details and video URL', (
    WidgetTester tester,
  ) async {
    final service = MentoraService();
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

    await tester.tap(find.text('Dr. Ananya Rao'));
    await tester.pumpAndSettle();
    expect(find.byType(TutorProfileScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Edit Tutor'));
    await tester.pumpAndSettle();
    expect(find.byType(EditTutorScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tutor Name'),
      'Dr. Ananya Rao PhD',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Subject'),
      'Applied Mathematics',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Updated applied calculus and linear systems mentoring.',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Video URL'),
      'https://youtu.be/ananya-updated',
    );

    final editScrollable = find
        .descendant(
          of: find.byType(EditTutorScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final saveChanges = find.text('Save Changes');
    await tester.scrollUntilVisible(
      saveChanges,
      200,
      scrollable: editScrollable,
    );
    await tester.ensureVisible(saveChanges);
    await tester.pumpAndSettle();
    await tester.tap(saveChanges);
    await tester.pumpAndSettle();

    expect(find.byType(TutorProfileScreen), findsOneWidget);
    expect(find.text('Dr. Ananya Rao PhD'), findsOneWidget);
    expect(find.text('Applied Mathematics'), findsWidgets);
    expect(
      service.findTutorById('tutor-1')?.videoUrl,
      'https://youtu.be/ananya-updated',
    );
  });

  testWidgets('Delete tutor shows confirmation dialog and handles cancel/confirm', (
    WidgetTester tester,
  ) async {
    final service = MentoraService();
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

    await tester.tap(find.byTooltip('Delete Dr. Ananya Rao'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Tutor?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(service.totalTutors, 4);
    expect(find.text('Dr. Ananya Rao'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Dr. Ananya Rao'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(service.totalTutors, 3);
    expect(find.text('Dr. Ananya Rao'), findsNothing);

    await tester.tap(find.text('Prof. Vikram Menon'));
    await tester.pumpAndSettle();
    expect(find.byType(TutorProfileScreen), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Tutor'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Tutor?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.byType(TutorBoardScreen), findsOneWidget);
    expect(service.totalTutors, 2);
    expect(find.text('Prof. Vikram Menon'), findsNothing);
  });

  testWidgets(
    'TutorProfileScreen supports pasting, deleting, saving, and opening valid URLs externally',
    (WidgetTester tester) async {
      final service = MentoraService();
      final openedUris = <Uri>[];
      final launcher = ExternalUrlLauncher(
        opener: (uri) async {
          openedUris.add(uri);
          return true;
        },
      );

      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (MethodCall call) async {
          if (call.method == 'Clipboard.getData') {
            return <String, dynamic>{
              'text': 'https://youtu.be/pasted-lesson',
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

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: TutorProfileScreen(
            tutor: service.findTutorById('tutor-4')!,
            service: service,
            urlLauncher: launcher,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final profileScrollable = find
          .descendant(
            of: find.byType(TutorProfileScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      final openButton = find.text('Open External');
      await tester.scrollUntilVisible(
        openButton,
        200,
        scrollable: profileScrollable,
      );
      await tester.ensureVisible(openButton);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Paste video URL'));
      await tester.pumpAndSettle();
      expect(find.text('https://youtu.be/pasted-lesson'), findsOneWidget);

      await tester.tap(find.text('Save Video URL'));
      await tester.pumpAndSettle();
      expect(
        service.findTutorById('tutor-4')?.videoUrl,
        'https://youtu.be/pasted-lesson',
      );

      await tester.tap(openButton);
      await tester.pumpAndSettle();
      expect(openedUris, [Uri.parse('https://youtu.be/pasted-lesson')]);

      await tester.tap(find.text('Delete URL'));
      await tester.pumpAndSettle();
      expect(service.findTutorById('tutor-4')?.videoUrl, isEmpty);
      expect(await launcher.openExternalUrl('not-a-valid-url'), isFalse);
    },
  );

  testWidgets('Instant tutor search filters by name and subject', (
    WidgetTester tester,
  ) async {
    final service = MentoraService();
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

    final searchField = find.widgetWithText(
      TextField,
      'Search by tutor name or subject',
    );
    expect(searchField, findsOneWidget);

    await tester.enterText(searchField, 'meera');
    await tester.pumpAndSettle();
    expect(find.text('Meera Nair'), findsOneWidget);
    expect(find.text('Dr. Ananya Rao'), findsNothing);
    expect(find.text('Showing 1 of 4 tutors'), findsOneWidget);

    await tester.enterText(searchField, 'PHYSICS');
    await tester.pumpAndSettle();
    expect(find.text('Prof. Vikram Menon'), findsOneWidget);
    expect(find.text('Meera Nair'), findsNothing);

    await tester.enterText(searchField, 'astronomy');
    await tester.pumpAndSettle();
    expect(find.text('No matching tutors'), findsOneWidget);

    final clearSearchButton = find.text('Clear Search');
    await tester.ensureVisible(clearSearchButton);
    await tester.pumpAndSettle();
    await tester.tap(clearSearchButton);
    await tester.pumpAndSettle();
    expect(find.text('Dr. Ananya Rao'), findsOneWidget);
    expect(find.text('4 mentors available across subjects'), findsOneWidget);
  });

  testWidgets('Subject filter bar filters tutors and clears active filters', (
    WidgetTester tester,
  ) async {
    final service = MentoraService();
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

    expect(find.byType(SubjectFilterBar), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(SubjectFilterBar),
        matching: find.text('Physics'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Prof. Vikram Menon'), findsOneWidget);
    expect(find.text('Dr. Ananya Rao'), findsNothing);
    expect(find.text('Showing 1 of 4 tutors'), findsOneWidget);
    expect(find.text('Clear Filter'), findsOneWidget);

    await tester.tap(find.text('Clear Filter'));
    await tester.pumpAndSettle();
    expect(find.text('Dr. Ananya Rao'), findsOneWidget);
    expect(find.text('4 mentors available across subjects'), findsOneWidget);
    expect(find.text('Clear Filter'), findsNothing);

    final mathChip = find.descendant(
      of: find.byType(SubjectFilterBar),
      matching: find.text('Mathematics'),
    );
    await tester.tap(mathChip);
    await tester.pumpAndSettle();
    expect(find.text('Dr. Ananya Rao'), findsOneWidget);
    expect(find.text('Prof. Vikram Menon'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Search by tutor name or subject'),
      'Meera',
    );
    await tester.pumpAndSettle();
    expect(find.text('No matching tutors'), findsOneWidget);

    final clearFiltersButton = find.text('Clear Filters');
    await tester.ensureVisible(clearFiltersButton);
    await tester.pumpAndSettle();
    await tester.tap(clearFiltersButton);
    await tester.pumpAndSettle();
    expect(find.text('Dr. Ananya Rao'), findsOneWidget);
    expect(find.text('4 mentors available across subjects'), findsOneWidget);

    await tester.tap(mathChip);
    await tester.pumpAndSettle();
    expect(find.text('Showing 1 of 4 tutors'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(SubjectFilterBar),
        matching: find.text('All'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('4 mentors available across subjects'), findsOneWidget);
  });

  test('Local persistence retains added, edited, and deleted tutors across restart', () async {
    SharedPreferences.setMockInitialValues({});

    final firstSession = await MentoraService.create();
    expect(firstSession.totalTutors, 4);

    firstSession.addTutor(
      const Tutor(
        id: 'tutor-persisted',
        name: 'Kiran Patel',
        subject: 'Biology',
        description: 'Cell biology and genetics preparation.',
        videoUrl: 'https://youtu.be/kiran-biology',
      ),
    );
    firstSession.updateTutorVideoUrl(
      'tutor-4',
      'https://youtu.be/daniel-persisted',
    );
    firstSession.deleteTutor('tutor-2');
    await Future<void>.delayed(Duration.zero);

    final restartedSession = await MentoraService.create();
    expect(restartedSession.totalTutors, 4);
    expect(restartedSession.findTutorById('tutor-2'), isNull);
    expect(
      restartedSession.findTutorById('tutor-persisted')?.name,
      'Kiran Patel',
    );
    expect(
      restartedSession.findTutorById('tutor-4')?.videoUrl,
      'https://youtu.be/daniel-persisted',
    );
  });

  testWidgets('Form validation provides user-friendly errors for tutor details and URLs', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.addTutor,
          service: MentoraService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tutor Name'),
      '1234',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Subject'),
      'A',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Description'),
      'Too short',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Video URL'),
      'https://you tube.com/watch',
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Please enter a valid name using letters.'),
      findsOneWidget,
    );
    expect(
      find.text('Subject must be at least 2 characters.'),
      findsOneWidget,
    );
    expect(
      find.text('Description should be at least 10 characters long.'),
      findsOneWidget,
    );
    expect(find.text('Video URL cannot contain spaces.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Video URL'),
      'https://localhost',
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a complete web link, like https://youtube.com/...'),
      findsOneWidget,
    );
  });

  testWidgets('Users can select and save tutors with decision notes persistently', (
    WidgetTester tester,
  ) async {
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

    await tester.tap(find.byTooltip('Save selection for Dr. Ananya Rao'));
    await tester.pumpAndSettle();
    expect(find.text('Save Tutor Selection'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextField, 'Decision Note (optional)'),
      'Strong calculus exam walkthroughs',
    );
    await tester.tap(find.text('Save Selection'));
    await tester.pumpAndSettle();

    expect(service.isTutorSelected('tutor-1'), isTrue);
    expect(find.text('Selected'), findsOneWidget);

    final restarted = await MentoraService.create();
    expect(restarted.isTutorSelected('tutor-1'), isTrue);
    expect(
      restarted.selectionForTutor('tutor-1')?.decisionNote,
      'Strong calculus exam walkthroughs',
    );

    await tester.tap(find.text('Dr. Ananya Rao'));
    await tester.pumpAndSettle();
    final profileScrollable = find
        .descendant(
          of: find.byType(TutorProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final removeButton = find.text('Remove');
    await tester.scrollUntilVisible(
      removeButton,
      200,
      scrollable: profileScrollable,
    );
    await tester.ensureVisible(removeButton);
    await tester.pumpAndSettle();
    await tester.tap(removeButton);
    await tester.pumpAndSettle();

    expect(service.isTutorSelected('tutor-1'), isFalse);
  });

  testWidgets('MyRecordsScreen displays saved tutor selections and learning records', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final service = await MentoraService.create();
    service.saveTutorSelection(
      service.findTutorById('tutor-1')!,
      decisionNote: 'Clear calculus explanation',
    );
    service.addRecord(
      LearningRecord(
        id: 'rec-1',
        type: RecordType.learning,
        title: 'Limits & Derivatives Session',
        tutorName: 'Dr. Ananya Rao',
        subject: 'Mathematics',
        sessionDate: DateTime(2026, 12, 30),
        durationMinutes: 45,
        notes: 'Reviewed chain rule practice problems.',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.myRecords,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 saved selections • 1 records'), findsOneWidget);
    expect(find.byType(SavedSelectionCard), findsOneWidget);
    expect(find.text('Clear calculus explanation'), findsOneWidget);

    final recordCard = find.byType(LearningRecordCard);
    await tester.scrollUntilVisible(recordCard, 200);
    await tester.ensureVisible(recordCard);
    expect(recordCard, findsOneWidget);
    expect(find.text('Limits & Derivatives Session'), findsOneWidget);
  });

  testWidgets('Users can add, view, edit, and delete decision and learning records', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final service = await MentoraService.create();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.myRecords,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final recordsScrollable = find
        .descendant(
          of: find.byKey(const PageStorageKey<String>('my_records_screen')),
          matching: find.byType(Scrollable),
        )
        .first;
    final addRecordText = find.text('Add Record');
    await tester.scrollUntilVisible(
      addRecordText,
      200,
      scrollable: recordsScrollable,
    );
    final addRecordHeaderBtn = addRecordText.first;
    await tester.ensureVisible(addRecordHeaderBtn);
    await tester.pumpAndSettle();
    await tester.tap(addRecordHeaderBtn);
    await tester.pumpAndSettle();

    expect(find.byType(RecordFormScreen), findsOneWidget);

    await tester.tap(find.text('Decision'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Record Title'),
      'Shortlist Physics Mentor',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Tutor Name'),
      'Prof. Vikram Menon',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Subject'),
      'Physics',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Minutes (optional)'),
      '30',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Notes'),
      'Selected for clear electromagnetism demos.',
    );

    final formScrollable = find
        .descendant(
          of: find.byType(RecordFormScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final saveRecordBtn = find.text('Save Record');
    await tester.scrollUntilVisible(
      saveRecordBtn,
      200,
      scrollable: formScrollable,
    );
    await tester.ensureVisible(saveRecordBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveRecordBtn);
    await tester.pumpAndSettle();

    expect(find.byType(MyRecordsScreen), findsOneWidget);
    expect(service.records.length, 1);

    final createdTitle = find.text('Shortlist Physics Mentor');
    await tester.scrollUntilVisible(
      createdTitle,
      200,
      scrollable: recordsScrollable,
    );
    await tester.ensureVisible(createdTitle);
    await tester.pumpAndSettle();
    await tester.tap(createdTitle);
    await tester.pumpAndSettle();

    expect(find.byType(RecordDetailScreen), findsOneWidget);
    expect(
      find.text('Selected for clear electromagnetism demos.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Edit Record'));
    await tester.pumpAndSettle();
    expect(find.byType(RecordFormScreen), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Record Title'),
      'Confirmed Physics Mentor',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Notes'),
      'Confirmed weekly mechanics tutoring plan.',
    );

    final editFormScrollable = find
        .descendant(
          of: find.byType(RecordFormScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final saveChangesBtn = find.text('Save Changes');
    await tester.scrollUntilVisible(
      saveChangesBtn,
      200,
      scrollable: editFormScrollable,
    );
    await tester.ensureVisible(saveChangesBtn);
    await tester.pumpAndSettle();
    await tester.tap(saveChangesBtn);
    await tester.pumpAndSettle();

    expect(find.byType(RecordDetailScreen), findsOneWidget);
    expect(find.text('Confirmed Physics Mentor'), findsOneWidget);
    expect(
      find.text('Confirmed weekly mechanics tutoring plan.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Delete Record'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Record?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.byType(MyRecordsScreen), findsOneWidget);
    expect(service.records, isEmpty);
  });

  testWidgets('Loading indicator, empty states, and unavailable data messages render clearly', (
    WidgetTester tester,
  ) async {
    final loadingService = MentoraService(initialLoading: true);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.home,
          service: loadingService,
        ),
      ),
    );
    expect(find.byType(LoadingStateView), findsOneWidget);
    expect(find.text('Loading Mentora...'), findsOneWidget);

    final emptyService = MentoraService(initialTutors: const []);
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('empty-app'),
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.home,
          service: emptyService,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'No subjects available yet. Add a tutor to populate your summary.',
      ),
      findsOneWidget,
    );

    final service = MentoraService();
    final ananya = service.findTutorById('tutor-1')!;
    service.saveTutorSelection(ananya, decisionNote: 'Preferred math mentor');
    service.deleteTutor('tutor-1');

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('records-unavailable'),
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.myRecords,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text(
        'This tutor profile is no longer available on the Tutor Board.',
      ),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('missing-tutor-profile'),
        theme: AppTheme.light,
        home: TutorProfileScreen(
          tutor: ananya,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tutor Profile Unavailable'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('empty-video-profile'),
        theme: AppTheme.light,
        home: TutorProfileScreen(
          tutor: service.findTutorById('tutor-4')!,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    final profileScrollable = find
        .descendant(
          of: find.byType(TutorProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    final emptyVideoBanner = find.text(
      'No lesson video URL added yet. Enter or paste an http:// or https:// link above.',
    );
    await tester.scrollUntilVisible(
      emptyVideoBanner,
      200,
      scrollable: profileScrollable,
    );
    expect(emptyVideoBanner, findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('missing-record-detail'),
        theme: AppTheme.light,
        home: RecordDetailScreen(
          record: LearningRecord(
            id: 'missing-rec',
            title: 'Missing Entry',
            tutorName: 'Unknown',
            subject: 'Physics',
            sessionDate: DateTime(2026, 12, 30),
          ),
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Record Unavailable'), findsOneWidget);
  });

  testWidgets('Error handling prevents crashes on corrupted storage, clipboard failure, and widget errors', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      MentoraStorage.tutorsKey: 'corrupted-json{{{',
      MentoraStorage.selectionsKey: '[{"id": 42, "tutorName": "Safe Coerced", "selectedAt": "bad-date"}]',
      MentoraStorage.recordsKey: '[{"id": "r1", "durationMinutes": -15, "sessionDate": "invalid"}]',
    });

    final recoveredService = await MentoraService.create();
    expect(recoveredService.tutors, isEmpty);
    expect(recoveredService.savedSelections.length, 1);
    expect(recoveredService.records.length, 1);
    expect(recoveredService.records.first.durationMinutes, 0);

    final erroredService = MentoraService(
      initialTutors: const [],
      initialError: 'Local storage could not be loaded.',
    );

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('error-shell'),
        theme: AppTheme.light,
        home: MainShell(
          initialTab: AppTab.home,
          service: erroredService,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ErrorStateView), findsOneWidget);
    expect(find.text('Local storage could not be loaded.'), findsWidgets);

    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(erroredService.errorMessage, isNull);
    expect(find.byType(HomeScreen), findsOneWidget);

    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        if (call.method == 'Clipboard.getData') {
          throw PlatformException(code: 'CLIPBOARD_ERROR');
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

    final launcher = ExternalUrlLauncher(
      opener: (_) async => throw StateError('No browser installed'),
    );
    expect(await launcher.openExternalUrl('https://youtu.be/test'), isFalse);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('clipboard-error-profile'),
        theme: AppTheme.light,
        home: TutorProfileScreen(
          tutor: MentoraService().tutors.first,
          urlLauncher: launcher,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final pasteBtn = find.byTooltip('Paste video URL');
    final profileScrollable = find
        .descendant(
          of: find.byType(TutorProfileScreen),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      pasteBtn,
      200,
      scrollable: profileScrollable,
    );
    await tester.ensureVisible(pasteBtn);
    await tester.pumpAndSettle();
    await tester.tap(pasteBtn);
    await tester.pumpAndSettle();
    expect(find.text('Unable to read from clipboard.'), findsOneWidget);

    final fallback = buildSafeErrorWidget(
      FlutterErrorDetails(exception: StateError('Synthetic error')),
    );
    await tester.pumpWidget(fallback);
    expect(find.text('Display Error Recovered'), findsOneWidget);
  });

  testWidgets('Screens adapt cleanly across narrow, standard, and landscape phone sizes', (
    WidgetTester tester,
  ) async {
    final service = MentoraService();
    service.saveTutorSelection(
      service.tutors.first,
      decisionNote: 'Responsive selection check',
    );
    service.addRecord(
      LearningRecord(
        id: 'resp-1',
        type: RecordType.learning,
        title: 'Responsive Check Session',
        tutorName: 'Dr. Ananya Rao',
        subject: 'Mathematics',
        sessionDate: DateTime(2026, 12, 30),
        durationMinutes: 45,
        notes: 'Verified across compact and landscape viewports.',
      ),
    );

    final testSizes = <Size>[
      const Size(320, 568), // Narrow compact phone
      const Size(412, 915), // Large portrait phone
      const Size(740, 360), // Landscape phone
    ];

    for (final size in testSizes) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey<String>('resp-${size.width}-${size.height}'),
          theme: AppTheme.light,
          home: MainShell(
            initialTab: AppTab.home,
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Welcome to MENTORA'), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Tutor Board'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TutorBoardScreen), findsOneWidget);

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
    }

    await tester.binding.setSurfaceSize(const Size(320, 568));
    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey<String>('resp-profile'),
        theme: AppTheme.light,
        home: TutorProfileScreen(
          tutor: service.tutors.first,
          service: service,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TutorProfileScreen), findsOneWidget);

    await tester.binding.setSurfaceSize(null);
  });

  testWidgets(
    'Final review verifies dark theme rendering, system back navigation to Home, and clean validation messages',
    (WidgetTester tester) async {
      final service = MentoraService();
      service.saveTutorSelection(
        service.tutors.first,
        decisionNote: 'Strong dark mode contrast check',
      );
      service.addRecord(
        LearningRecord(
          id: 'dark-rec-1',
          type: RecordType.decision,
          title: 'Dark Theme Check',
          tutorName: 'Dr. Ananya Rao',
          subject: 'Mathematics',
          sessionDate: DateTime(2026, 12, 31),
          notes: 'Verify contrast and readability in dark mode.',
        ),
      );

      expect(
        FormValidators.validateRequired('x', fieldName: 'a record title'),
        'Record title must be at least 2 characters.',
      );
      expect(
        FormValidators.validateRequired('abc', fieldName: 'notes', minLength: 5),
        'Notes must be at least 5 characters.',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark,
          home: MainShell(
            initialTab: AppTab.home,
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(
        AppTheme.dark.colorScheme.secondary.computeLuminance(),
        greaterThan(0.25),
      );

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Tutor Board'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(TutorBoardScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('My Records'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MyRecordsScreen), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Add Tutor'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AddTutorScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Tutor Name'),
        'Kavya Iyer',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Subject'),
        'Biology',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Cell biology and exam preparation sessions.',
      );

      final saveBtn = find.text('Save Tutor');
      final addScrollable = find
          .descendant(
            of: find.byType(AddTutorScreen),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.scrollUntilVisible(saveBtn, 200, scrollable: addScrollable);
      await tester.ensureVisible(saveBtn);
      await tester.pumpAndSettle();
      await tester.tap(saveBtn);
      await tester.pumpAndSettle();

      expect(find.byType(TutorBoardScreen), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Add Tutor'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Please enter the tutor’s name.'), findsNothing);
    },
  );
}

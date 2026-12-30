# MENTORA

Personal Tutoring & Study Hub — an offline-first Flutter Android application for discovering, managing, comparing, and tracking tutors alongside learning and decision records.

## Description

**MENTORA** helps users organize tutor profiles, review lesson video links, shortlist preferred mentors, and keep structured study or decision logs on Android. Built with Flutter and Material 3 (`ThemeMode.system` light and dark themes), the app stores all data locally on the device using `shared_preferences` and opens validated lesson video URLs in an external browser or video app.

## Features

- **Smooth Startup & Four-Tab Navigation**: Animated `MENTORA` splash screen transitioning into `Home`, `Tutor Board`, `Add Tutor`, and `My Records` tabs with Android system Back navigation returning to `Home`.
- **Home Overview**: Welcome banner, live Tutor Board summary metrics (total tutors, distinct subjects, and linked videos), and quick navigation cards.
- **Tutor Management**: Create, view, edit, and delete tutor profiles with validated fields and a confirmation dialog before deletion.
- **Editable Video URLs**: Edit, paste from clipboard, clear, delete, validate, and save each tutor's lesson video URL, and open valid `http://` or `https://` links externally.
- **Instant Search & Subject Filters**: Filter tutors live by name or subject keyword alongside horizontal subject chips and one-tap filter clearing.
- **Tutor Selections & My Records**: Save tutor shortlists with optional decision notes and add, view, edit, or delete Learning and Decision records (with quick-fill from registered tutors).
- **Local Persistence & Resilience**: Data remains saved across app restarts; includes loading states, friendly empty/unavailable banners, global error recovery (`AppErrorHandler` and `buildSafeErrorWidget`), and responsive layouts for narrow, portrait, and landscape Android screens.

## Technical Flow

1. **Initialization & Error Guards** (`lib/main.dart`, `lib/utils/error_handler.dart`):
   - `main()` wraps startup in `runZonedGuarded`, registers `AppErrorHandler.installGlobalHandlers()`, and sets `ErrorWidget.builder = buildSafeErrorWidget` to avoid blank or crash screens.
   - Calls `MentoraService.create()` before mounting `MentoraApp`.
2. **Local Storage Hydration** (`lib/services/mentora_storage.dart`, `lib/services/mentora_service.dart`):
   - `MentoraStorage.create()` initializes `SharedPreferences` using keys `mentora_tutors_v1`, `mentora_selections_v1`, and `mentora_records_v1`.
   - `MentoraService.loadFromStorage()` restores saved JSON lists (skipping malformed entries safely) or seeds starter tutors on first launch. Storage failures surface a non-blocking banner/error state with retry or dismiss actions.
3. **Navigation Shell & Routing** (`lib/app.dart`, `lib/routes/app_routes.dart`, `lib/screens/splash_screen.dart`, `lib/screens/main_shell.dart`):
   - `MentoraApp` configures `AppTheme.light` and `AppTheme.dark` (`ThemeMode.system`) and displays `SplashScreen`, which animates and replaces itself via `AppRoutes.smoothRoute` with `MainShell`.
   - `AppRoutes.tabFromRoute` resolves `/`, `/tutor-board`, `/add-tutor`, and `/my-records` (defaulting unknown routes to `AppTab.home`), while `PopScope` in `MainShell` returns from sub-tabs to `Home` on Android system Back.
4. **State Management & Persistence Sync** (`MentoraService` + `ListenableBuilder`):
   - Mutations (`addTutor`, `updateTutor`, `updateTutorVideoUrl`, `deleteTutor`, `saveTutorSelection`, `removeTutorSelection`, `addRecord`, `updateRecord`, `deleteRecord`) update in-memory collections, sync updated tutor details into any matching saved selection snapshot, notify UI listeners via `ChangeNotifier`, and persist asynchronously to `MentoraStorage`.
5. **URL Validation & External Launching** (`lib/utils/form_validators.dart`, `lib/services/external_url_launcher.dart`, `android/app/src/main/AndroidManifest.xml`):
   - `FormValidators.validateVideoUrl` and `parseValidHttpUri` enforce space-free `http://` / `https://` URLs with valid hosts.
   - `ExternalUrlLauncher.openExternalUrl` invokes `launchUrl(uri, mode: LaunchMode.externalApplication)`, supported by `<queries>` `ACTION_VIEW` (`http`/`https`) intents in `AndroidManifest.xml`.
6. **Android Release Packaging** (`android/app/build.gradle.kts`, `apk/MENTORA.apk`):
   - Targets Android (`com.mentora.mentora`, `minSdkVersion 24`, `targetSdkVersion 36`, ABIs `arm64-v8a`, `armeabi-v7a`, `x86_64`), with the installable universal release build stored at `apk/MENTORA.apk`.

## End Users

- **Students & Self-Learners**: Comparing tutors across subjects, bookmarking preferred mentors with decision notes, watching linked intro videos externally, and tracking study sessions.
- **Parents & Guardians**: Reviewing tutor backgrounds, descriptions, and sample lesson links in one place before deciding on a tutor.
- **Academic Mentors, Coordinators & Independent Educators**: Maintaining an offline Android directory of tutor profiles, video resources, and mentoring decision notes.

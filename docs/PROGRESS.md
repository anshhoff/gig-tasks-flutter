# Progress

## Done

- **Task 0** (973deac): brief, PROGRESS log, `.gitignore`. Flutter 3.50.1 (Dart 3.14.0) installed with Homebrew; flutterfire_cli 1.5.0. Firebase steps 3–4 were done beforehand.
- **Task 1** (c681096): scaffold, theme, prefs, clock, PhoneFrame, BrandMark, CI, fonts. Tests: 2.
  - API change: Flutter 3.50 deprecates `package:flutter/material.dart`; the app imports `package:material_ui/material_ui.dart` (what `flutter create` now generates) so `flutter analyze` stays at zero issues.
  - `flutter create` produced `com.anshhardaha.task_manager`; renamed to `com.anshhardaha.taskmanager` (Android applicationId/namespace + Kotlin package, iOS bundle id) and re-ran `flutterfire configure`.
  - `flutterfire configure` needed the `xcodeproj` Ruby gem for iOS; installed it with Homebrew Ruby's `gem`.
  - iOS display name set to "Gig Tasks" too (Info.plist), next to the Android label.
  - Fonts: Bricolage Grotesque + Inter variable TTFs with their OFL licences in `assets/fonts/`.
  - "Run in Chrome" replaced by `flutter build web --release` (compiles) for this task; visual checks run through the screenshot test from Task 6 on.
- **Task 2** (7b374c4): Task entity, filter + sort, due-date sections, today summary + counts. Tests: 18 total (16 domain).
- **Task 3** (342414d): AppFailure hierarchy, AppUser, AuthRepository, FirebaseAuthRepository, mapAuthError. Tests: 22 total.
- **Task 4** (bfeb8e1): TaskRepository, TaskMapper, FirestoreTaskRepository. `firestore.rules` and `firebase.json` already matched the plan and were deployed beforehand, so the rules were not re-deployed. Tests: 25 total.
- **Task 5** (88df371): auth/task providers, AuthController, TaskActions, write-error notifier, fakes. Tests: 35 total.
  - Fake change: `FakeTaskRepository.watchTasks` and `FakeAuthRepository.authStateChanges` use a StreamController that subscribes to changes on listen instead of an `async*` generator. Riverpod 3 pauses stream subscriptions briefly; a paused generator sits at its first `yield` and misses broadcast events (2 provider tests failed this way). Interfaces unchanged.
  - `retry: (_, _) => null` works as written in Riverpod 3.5. Dart 3.14 lints `(_, __)` as unnecessary, so tests use `(_, _)`.
- **Task 6** (see git log): OnboardingScreen, AppGate, AuthScreen, `pumpApp` helper, screenshot harness. Tests: 41 total (+12 screenshot renders, skipped by default).
  - Screenshot harness: `flutter test --update-goldens --dart-define=SCREENSHOTS=true test/screenshots` writes `docs/screenshots/raw/*.png` (git-ignored, regenerate any time). Skipped in the normal run because font rendering differs between machines, so CI would fail on pixel diffs. Fonts are loaded from `FontManifest.json`.
  - Reviewed onboarding, log-in and sign-up-with-error in light/dark at 390×844 and 320×568: nothing clipped. Onboarding now scrolls when it cannot fit (large text).
  - Added `AppText.label` (14/18 w600) for the field labels above inputs.
  - Auth panel: ink in light mode, `surface` in dark mode (ink on the dark background would barely show).
  - Live Firebase check (register, wrong password) is done once after Task 8 with the full flow.

## Needs Ansh

- Firebase console → Project settings: delete the stale apps created before the id rename: Android `1:3777628787:android:151aeed4b95654d3377806` (package `com.anshhardaha.task_manager`) and iOS `1:3777628787:ios:421f91656ae927ce377806` (bundle `com.anshhardaha.taskManager`). The apps in use are `...android:56faeae5ebd52abb377806` and `...ios:edd74e664727e1d1377806`.

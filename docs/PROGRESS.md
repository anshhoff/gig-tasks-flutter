# Progress

**Status (2026-11-27):** Tasks 0–9 done and committed locally (nothing pushed or deployed). 59 tests green, `flutter analyze` clean, `flutter build web --release` builds. Next: the "Needs Ansh" items below, then Task 10 (ship) and Task 11.

Look at the UI without running the app:
`flutter test --update-goldens --dart-define=SCREENSHOTS=true test/screenshots` → `docs/screenshots/raw/`.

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
- **Task 6** (a65ec67): OnboardingScreen, AppGate, AuthScreen, `pumpApp` helper, screenshot harness. Tests: 41 total (+12 screenshot renders, skipped by default).
  - Screenshot harness: `flutter test --update-goldens --dart-define=SCREENSHOTS=true test/screenshots` writes `docs/screenshots/raw/*.png` (git-ignored, regenerate any time). Skipped in the normal run because font rendering differs between machines, so CI would fail on pixel diffs. Fonts are loaded from `FontManifest.json`.
  - Reviewed onboarding, log-in and sign-up-with-error in light/dark at 390×844 and 320×568: nothing clipped. Onboarding now scrolls when it cannot fit (large text).
  - Added `AppText.label` (14/18 w600) for the field labels above inputs.
  - Auth panel: ink in light mode, `surface` in dark mode (ink on the dark background would barely show).
  - Live Firebase check (register, wrong password) is done once after Task 8 with the full flow.
- **Task 7** (8e62aca): TaskListScreen, TodayHeader, FilterBar + FilterPill, TaskTile (swipe complete / delete + undo), PriorityChip, EmptyState, AccountSheet, sample tasks, editor stand-in. Tests: 54 total (+3 `dueLabel` unit tests, +1 theme-mode test).
  - Section headers stay title case ('Today', not 'TODAY') because the plan's test finds `find.text('Today')`. The date label above the headline is upper case.
  - Empty state: the plan's `app_gate` test requires the 'New task' pill even with no tasks, so the empty state does not repeat an 'Add your first task' button (it would sit under the pill on a 320 px phone). It says 'Tap New task…' and offers 'Load sample tasks'. Search and filter chips are hidden until the first task exists (nothing to filter: no dead controls).
  - Added `ThemeModeNotifier.setDark(bool)` for the switch: `toggle()` from 'system' on a dark phone would pick dark again and look broken. `toggle()` kept.
  - All `DateFormat` use goes through `shortDate()` in `lib/core/time/date_labels.dart`. A security hook on this machine flags `.format(` as SQL building (false positive), so the call lives in one file.
  - Screenshot harness turns real shadows on (`debugDisableShadows = false`). Reviewed home (samples, empty, all clear, filtered, no match, swipe-delete) and the account sheet in light/dark at 390×844 and 320×568.
- **Task 8** (cf54544): TaskEditorSheet (create + edit, Today / Tomorrow / Pick date, priority pills, Completed switch, delete with Undo). Tests: 59 total.
  - `taskActionsProvider` now keeps the auth stream subscribed (`ref.listen`, not `watch`, so a pending Undo's Ref stays valid). Without it, a screen that does not itself watch auth had no user id and the save was dropped. The editor test caught this.
  - The sheet's heading uses the section-label style ('New task' / 'Edit task') because the title field below is already title-sized; two title-sized lines competed.
  - Title field wraps up to 3 lines (long titles were cut off). `FilterPill` now has a fixed 40 px height (it was squashed inside a `Wrap`).
  - Reviewed the create and edit sheets in light/dark at both sizes.
  - Live Firebase check in Chrome not possible from this session (see Needs Ansh).
- **Task 9** (1c624ab): polish pass. Tests: 59 (+98 screenshot renders, run on demand).
  - Design QA: rendered onboarding, log-in, sign-up with error, home (samples / empty / all clear / filtered / no match / swipe-delete), editor create + edit, account sheet in light and dark at 390×844, 320×568, 768×1024 (through PhoneFrame) and 390×844 with 1.3× text. No overflow at any size; two passes in a row found nothing new.
  - Contrast: every text/background pair in both themes is ≥ 4.5:1 (lowest 5.18). The spec's 60 % opacity on completed cards would have put their text near 3:1, so done cards now use the paper background, a faded priority rail, muted struck-through title and the lime check instead.
  - No `Colors.white`/`Colors.black`, hex values or raw font sizes in widget files (onboarding's 40 px line became `AppText.hero`). Layer rules checked: domain imports nothing; only the two `*_providers.dart` files in presentation import Firebase.
  - BrandMark draws its check with a bold rounded stroke (the Material glyph was too thin for a launcher icon). Icon PNGs are rendered from BrandMark by the screenshot test and fed to flutter_launcher_icons (Android adaptive + legacy, iOS, web). Reverted flutter_launcher_icons' edit to `project.pbxproj` (known bug: it writes `AppIcon` into `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS`).
  - Web: title, manifest name and description set to Gig Tasks, ink theme colour, ink page background while loading.
  - `docs/architecture.md` added (layer diagram, data flow, rules).
  - Steps 6–8 (offline, live auth edge cases, Rules Playground) need a real browser and console: see Needs Ansh.

## Needs Ansh

- Firebase console → Project settings: delete the stale apps created before the id rename: Android `1:3777628787:android:151aeed4b95654d3377806` (package `com.anshhardaha.task_manager`) and iOS `1:3777628787:ios:421f91656ae927ce377806` (bundle `com.anshhardaha.taskManager`). The apps in use are `...android:56faeae5ebd52abb377806` and `...ios:edd74e664727e1d1377806`.
- Live check against real Firebase in Chrome (Tasks 6 and 8): the browser could not reach a local server started from Claude's sandboxed shell. Run `flutter run -d chrome`, then: register an account and confirm it in the Firebase console → Authentication; log in with a wrong password (expect "Email or password is incorrect."); load sample tasks; create, edit, complete, delete + Undo; reload and confirm the tasks are still there; in Firestore check `users/{uid}/tasks/{id}` has exactly `title, description, dueDate, priority, isCompleted, updatedAt`.
- Task 9 step 6, offline check (needs a real browser + Firebase): Chrome DevTools → Network → Offline: add a task (it appears at once), edit it, go back online, confirm it reaches the Firebase console. Reload while offline: cached tasks still show.
- Task 9 step 7, auth edge cases against real Firebase: wrong password, unknown email, existing email on sign-up, 5-character password, password-reset email arrives, sign out then sign in as a second account and confirm the first account's tasks are not visible.
- Task 9 step 8, Rules Playground in the Firebase console: as uid B, `get /users/A/tasks/x` → denied; unauthenticated read → denied; create with `priority: 'urgent'` → denied.
- One look at the real launcher icon on a phone (Task 10 APK pass): generated from `assets/icon/icon.png` (iOS/legacy Android/web) and `assets/icon/icon-foreground.png` on an ink adaptive background.

# Gig Task Manager (WhatBytes assignment) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Ship a Flutter task manager for gig workers (Firebase email login, task create/edit/delete/complete, priority + status filters, list sorted by due date) that a WhatBytes reviewer can try in 10 seconds and that reads as the cleanest submission in the pile.

**Architecture:** Feature-first clean architecture. Each feature (`auth`, `tasks`) has three layers: `domain` (pure Dart entities, repository interfaces, use-case functions), `data` (Firebase implementations and mappers) and `presentation` (Riverpod providers, controllers, widgets). Presentation depends on domain only; Riverpod's provider graph is the dependency-injection container, so every Firebase dependency can be swapped for an in-memory fake in tests.

**Tech Stack:** Flutter stable (3.50.x) / Dart 3, flutter_riverpod 3.x (no code generation), firebase_core, firebase_auth, cloud_firestore, shared_preferences, flutter_slidable, intl. Dev: flutter_test, flutter_lints, flutter_launcher_icons. GitHub Actions for CI and the APK. Firebase Hosting for the live web demo.

**Spec:** `docs/brief.md` (requirements copied from the WhatBytes email, no names or addresses) and the two reference screens in `design/reference-auth.png` and `design/reference-tasks.png` (kept out of git, see Global Constraints). The reference screens define the expected flow only; the look is defined by the "Design direction" section.

## Unattended run rules (read first)

This plan is meant to be executed in one overnight run with nobody at the keyboard.

- **Scope of the unattended run: Tasks 0 to 9.** The result is a finished, tested app committed to the local git repo. Task 10 (public repo, hosting deploy, APK, video, email) and Task 11 need Ansh and are done with him afterwards.
- **Never wait for a person.** If a step needs Ansh (marked 🧑) or is blocked, write one line in `docs/PROGRESS.md` under "Needs Ansh" and move to the next step that can be done.
- **Do not publish anything:** no `git push`, no `gh repo create`, no hosting deploy, no email. Local commits only. The one allowed remote change is `firebase deploy --only firestore:rules` to the project named in `docs/firebase-project.txt`, if that file exists.
- **Progress log.** After every task, tick its boxes in this file and append to `docs/PROGRESS.md`: task number, commit hash, test count, anything skipped and why. Commit both.
- **Resuming.** A new or restarted session starts by reading `docs/PROGRESS.md` and `git log --oneline`, runs `flutter test` to confirm the tree is green, then continues from the first unticked box. Never redo a committed task.
- **Firebase prerequisite.** If `docs/firebase-project.txt` holds a project id and `firebase projects:list` shows it, use it everywhere `<project id>` appears. If not, do not create a project: write a temporary `lib/firebase_options.dart` whose `DefaultFirebaseOptions.currentPlatform` throws `UnsupportedError('Run flutterfire configure')`, skip the `flutterfire configure` and rules-deploy steps, skip every "run in Chrome" check, and log all of that under "Needs Ansh". Everything else (all code, all tests) still gets built.
- **Looking at the UI without a person.** Add `test/screenshots/screenshots_test.dart`: it loads the bundled font files with `FontLoader`, pumps each screen at 390 × 844 with the fakes, and writes PNGs with `matchesGoldenFile('../../docs/screenshots/raw/<name>.png')`. Run it with `flutter test --update-goldens test/screenshots`, open the PNGs with the Read tool, and judge them against the six principles and screen specs in "Design direction" (hierarchy, spacing, contrast, nothing clipped). Do this in light and dark. Use this for every "check in Chrome" visual step. Checks that need a real browser or real Firebase (offline mode, live auth errors, the Rules Playground) go under "Needs Ansh" if no browser tool is available.
- **8 GB Mac:** one heavy command at a time, no parallel subagents running builds or tests.
- **Already done before this run (do not redo):** the Firebase project `whatbytes-task-manager-41e48` exists and its id is in `docs/firebase-project.txt`; the Firebase CLI default account is the owner's personal account; Email/Password sign-in is enabled; the Firestore database `(default)` exists in `asia-south1`; `firestore.rules` and `firebase.json` are already in the project root and the rules are deployed. So Task 0 steps 3 and 4 are complete, and in Task 4 step 3 only re-deploy the rules if the file changes. When `flutterfire configure` rewrites `firebase.json`, keep the existing `firestore` and `hosting` blocks.
- **If a library API differs from this plan** (Riverpod, FlutterFire, flutter_slidable), fix the call site, keep the interfaces and test intent, and note the change in `docs/PROGRESS.md`. Do not stop.

## The brief, line by line

| # | Requirement from the email | Where it is met |
|---|---|---|
| R1 | Register and log in with Firebase Authentication (email/password) | Tasks 3, 6 |
| R2 | Appropriate error messages for invalid credentials | Task 3 (`mapAuthError`), Task 6 |
| R3 | Create, edit, delete and view tasks | Tasks 4, 7, 8 |
| R4 | Task fields: title, description, due date, priority (low, medium, high) | Task 2 |
| R5 | Tasks stored on Firebase or another backend | Task 4 (Cloud Firestore) |
| R6 | Mark tasks complete / incomplete | Tasks 5, 7 |
| R7 | Filter by priority and by status | Tasks 2, 5, 7 |
| R8 | List format, sorted by due date, earliest first | Task 2 (`applyTaskFilter`), Task 4 (`orderBy`) |
| R9 | Clean, responsive Material UI that looks good on iOS and Android | Tasks 1, 6–9 |
| R10 | Clean architecture + BLoC or Riverpod | Whole plan (Riverpod) |
| R11 | "Local data storage" (overview paragraph) | Task 4 (Firestore offline cache), Task 1 (`shared_preferences`) |
| R12 | Reference screens attached, "feel free to change anything in the UI" | Same flow, redesigned look: "Design direction", Tasks 1, 6–9 |
| R13 | Submit with Reply All | Task 10 |

## What "outstanding" means here

A reviewer gives each submission 5 to 10 minutes: README, run the app, skim `lib/`, maybe the commit log. The plan is built around that.

1. **Zero-friction review.** README opens with a live web link, an APK download, a 90-second video and a demo login. Most candidates send a repo and nothing else.
2. **Clearly better design than the reference.** The brief says "feel free to change anything in the UI", so the reference's flow is kept and its look is replaced by the design direction below: built for a gig worker using one thumb, outdoors, in a hurry. The README explains each change.
3. **No dead controls.** Every icon in the UI does something. The reference shows social-login buttons and a calendar tab; a fake button is worse than no button, so anything not built is removed, not stubbed.
4. **Visibly clean code.** `domain / data / presentation` per feature, small files, 50+ fast tests, green CI badge.
5. **Things reviewers do not expect from an intern:** Firestore security rules that isolate each user's data, offline support (add a task in airplane mode, it syncs later), undo on delete, friendly auth errors, dark mode.
6. **Honest README.** A short "Decisions and trade-offs" section and a "What I would do next" list.

Polish beats features. Nothing outside this plan is added until Task 10 is finished.

## Global Constraints

- Flutter project name `task_manager`; Android/iOS id `com.anshhardaha.taskmanager`; app display name **Gig Tasks**.
- State management: **Riverpod only** (flutter_riverpod 3.x, `Notifier` / `AsyncNotifier` / `StreamProvider`). No code generation, no `build_runner`, no `freezed`: every line must be explainable in the interview.
- Layer rule: nothing under `domain/` imports Flutter, Firebase or Riverpod. Nothing under `presentation/` imports `firebase_*` or `cloud_firestore`, except the two `*_providers.dart` composition-root files.
- Firestore data lives at `users/{uid}/tasks/{taskId}` with exactly these fields: `title` (string, 1–100), `description` (string, 0–1000), `dueDate` (timestamp, local midnight of the due day), `priority` (`'low' | 'medium' | 'high'`), `isCompleted` (bool), `updatedAt` (server timestamp).
- Firestore writes are **never awaited by the UI** (they only complete on server acknowledgement, so awaiting them freezes the app offline). The UI closes immediately; the snapshot listener shows the local write.
- Every interactive widget that a test touches has the `ValueKey` named in this plan.
- Colours and type come from `context.palette` / `AppTheme` / `AppText` only. No hex values and no raw `TextStyle(fontSize: ...)` in widget files. Fonts: Bricolage Grotesque (display) + Inter (body), bundled as assets (no runtime font download).
- The "Design direction" section is the UI spec. The reference screens in `design/` show the expected flow only; do not copy their look.
- Lime (`accent`) is a fill only, never a text or icon colour on a light surface.
- Priority is never shown by colour alone: chips always carry the text label.
- `design/` and the WhatBytes email are **not committed** (`design/` is in `.gitignore`); the repo is public and the reference art is not ours.
- Each task ends with `dart format lib test`, `flutter analyze` (zero issues) and `flutter test` (all green), then one commit.
- 8 GB Mac: one heavy job at a time. Development runs in Chrome (`flutter run -d chrome`). No local Android or iOS builds; the APK is built by GitHub Actions.
- Needs Ansh (marked 🧑): Firebase project creation, approving the public GitHub repo, one launch of the APK on a real phone, recording the video, sending the email.

## File structure

```
lib/
  main.dart                        Firebase init, Firestore offline cache, load prefs, ProviderScope
  app.dart                         MaterialApp, light/dark theme, phone-width frame, AppGate as home
  firebase_options.dart            generated by flutterfire configure
  core/
    error/app_failure.dart         sealed AppFailure hierarchy
    prefs/app_prefs.dart           onboardingSeen + themeMode on shared_preferences
    time/clock.dart                clockProvider (injectable "now")
    theme/app_colors.dart          AppPalette theme extension (light + dark tokens)
    theme/app_theme.dart           ThemeData light + dark, AppText scale
    widgets/brand_mark.dart        lime rounded square with an ink check (logo)
    widgets/phone_frame.dart       centres the app at max 480 px on wide screens
  features/
    onboarding/presentation/onboarding_screen.dart
    auth/
      domain/app_user.dart
      domain/auth_repository.dart
      data/auth_error_mapper.dart
      data/firebase_auth_repository.dart
      presentation/auth_providers.dart
      presentation/auth_controller.dart
      presentation/app_gate.dart
      presentation/auth_screen.dart
    tasks/
      domain/task.dart
      domain/task_repository.dart
      domain/usecases/filter_tasks.dart
      domain/usecases/group_tasks_by_due.dart
      domain/usecases/task_summary.dart
      data/task_mapper.dart
      data/firestore_task_repository.dart
      presentation/task_providers.dart
      presentation/task_actions.dart
      presentation/sample_tasks.dart
      presentation/task_list_screen.dart
      presentation/task_editor_sheet.dart
      presentation/account_sheet.dart
      presentation/widgets/today_header.dart
      presentation/widgets/filter_bar.dart
      presentation/widgets/task_tile.dart
      presentation/widgets/priority_chip.dart
      presentation/widgets/empty_state.dart
test/
  fakes/fake_auth_repository.dart
  fakes/fake_task_repository.dart
  helpers/pump_app.dart
  core/..., features/...           mirrors lib/
firestore.rules  firebase.json  analysis_options.yaml  .github/workflows/ci.yml  README.md
docs/brief.md  docs/architecture.md
```

## Design direction (replaces the reference look)

The brief says "feel free to change anything in the UI". The reference is a generic purple template: decorative blobs, tiny grey text, fake social buttons, a bottom bar with one real destination. We keep its **flow** (onboarding → auth → sectioned task list → add) so the reviewer recognises the brief, and replace its **look and interaction** with something designed for the actual user.

**Who it is for:** a gig worker (delivery rider, freelancer, shift worker) checking the phone with one thumb, often outdoors, between jobs.

**Six principles (every screen is checked against these in Task 9):**

1. **Today first.** The top of the home screen answers "what is left today?" in one glance: a big headline ("3 left today", "2 overdue", "All clear") and a progress bar.
2. **One thumb.** Primary actions live in the bottom half: the "New task" pill at the bottom centre, the check circle on the right edge of each card, the editor as a bottom sheet. Nothing important sits in the top corners.
3. **Readable outdoors.** Near-black text on warm paper, body text never below 16 px, meta text never below 13 px, no thin grey-on-white. Contrast ≥ 4.5:1 everywhere.
4. **Three-tap capture.** New task → type the title → Add. Due date defaults to today; "Today / Tomorrow / Pick date" and priority are one-tap chips, not form pages.
5. **One accent.** Hi-vis lime, the colour of a safety vest. It is only ever a **fill** (buttons, checked circle, progress, selected chip) with ink text on top. It is never used as text or icon colour on a light surface.
6. **Dark mode is a first-class theme,** not an afterthought: true dark surfaces for night shifts and battery.

**Not doing:** gradients, blobs, glass effects, heavy drop shadows, emoji as icons, stock illustrations, a bottom navigation bar with a single destination, any button that does nothing.

### Tokens (`AppPalette`)

| Token | Light | Dark | Used for |
|---|---|---|---|
| `background` | `#F6F4EF` (paper) | `#0F1012` | Scaffold |
| `surface` | `#FFFFFF` | `#1A1B1F` | Cards, sheets, fields |
| `ink` | `#14151A` | `#F2F1EC` | Text, icons, focused borders |
| `muted` | `#5F626A` | `#A3A5AC` | Secondary text |
| `hairline` | `#E7E3DA` | `#2A2B31` | 1 px borders, dividers |
| `accent` | `#C8F031` | `#C8F031` | Fills only |
| `onAccent` | `#14151A` | `#14151A` | Text/icons on accent |
| `high` / `highText` | `#E5482D` / `#B93A22` | `#FF6B4F` / `#FF8B73` | High priority rail / label, overdue, delete |
| `medium` / `mediumText` | `#F5A524` / `#8A5A00` | `#F5B544` / `#F7C56B` | Medium priority |
| `low` / `lowText` | `#64748B` / `#475569` | `#8A99AD` / `#A9B5C5` | Low priority |

`app_colors.dart` exposes these as a `ThemeExtension<AppPalette>` with a `light` and a `dark` instance, read in widgets with `Theme.of(context).extension<AppPalette>()!` (helper: `context.palette`). The Material `ColorScheme` is built by hand, not with `fromSeed` (a lime seed gives muddy greens): `primary = accent`, `onPrimary = onAccent`, `surface`, `onSurface = ink`, `error = high`, `outline = hairline`. Because `primary` is lime, `TextButton`, text selection, cursor and focused input borders are themed explicitly to `ink`.

### Type

- **Display:** Bricolage Grotesque (weights 600–700) for the headline, screen titles and the brand line. It has character without being quirky.
- **Body:** Inter (400 / 500 / 600) for everything else. Numbers use tabular figures so counts and dates do not jitter.
- Both are OFL, bundled as assets from `github.com/google/fonts` (`ofl/bricolagegrotesque`, `ofl/inter`). They ship as variable fonts: the `AppText` helper sets both `fontWeight` and `fontVariations: [FontVariation('wght', w)]` so weights render correctly on every platform.
- Scale (size / line height): headline 34/38 w700, title 22/28 w600, section label 13/16 w600 uppercase +0.6 tracking in `muted`, body 16/22 w400, body-strong 16/22 w600, meta 13/18 w500, button 16/20 w600.

### Shape, spacing, motion

- 4-pt spacing grid; screen side padding 20; card padding 16; 12 between cards.
- Radii: cards 18, fields 14, chips and buttons fully rounded.
- Depth by 1 px `hairline` borders, not shadows. The only shadow is under the "New task" pill.
- Motion: implicit animations only (`AnimatedContainer`, `AnimatedSwitcher`, `AnimatedDefaultTextStyle`, `TweenAnimationBuilder`), 150–250 ms, `Curves.easeOutCubic`. Skipped when `MediaQuery.disableAnimationsOf(context)` is true. `HapticFeedback.lightImpact()` on complete and on delete.
- Tap targets ≥ 48 × 48. Text scales to 1.3 without clipping.

### Screens

**Onboarding (one screen, shown once).** Ink background. Lime brand mark (rounded square, ink check). Headline "Get things done." in display type, paper colour. Three short lines with small icons: "See what's left today at a glance", "Add a task in three taps", "Works offline, syncs when you're back". Full-width lime pill button "Get started" at the bottom (thumb zone).

**Auth (one screen, two modes).** Top third: ink panel with the brand mark and the title ("Welcome back!" / "Let's get started!") in display type. Below, on paper: labels above the fields (not floating), 56 px fields with hairline borders that turn ink on focus, show/hide password, "Forgot password?" (log-in mode), an inline error row with an icon, a full-width lime button, and a footer link to switch mode. In sign-up mode a hint under the password reads "At least 6 characters" and gains a tick when met.

**Home ("today board").**
- Top block on paper (no coloured header): date label ("TUE 1 DEC") in section-label style; headline from `TodaySummary.headline` ("2 overdue" in `highText`, otherwise ink); a 6 px progress bar (lime on hairline, animated) for today's done / due; on the right an avatar circle with the user's initial that opens the account sheet.
- Search pill ("Search tasks") with a clear button.
- Filter row (horizontal scroll): status chips **All 8 · Active 6 · Done 2** with live counts, a thin divider, then priority chips **● High 2 · ● Medium 4 · ● Low 2**. Selected chip = ink fill with paper text (lime is kept for actions).
- Sectioned list: "Overdue" (shown in `highText` when the earlier group has unfinished tasks, otherwise "Earlier"), "Today", "Tomorrow", "This week", "Later"; each header shows its count.
- Task card: surface card with a 4 px priority rail on the left edge; title (body-strong, one line); optional description preview (one line, muted); meta row with the due label ("Due today", "Due tomorrow", "Mon 30 Nov", or "2 days late" in `highText`) and a priority label (dot + word). On the right edge a 32 px check circle inside a 48 px target. Completed: circle fills lime with an ink tick, title gets an animated strike-through, card drops to 60 % opacity.
- Swipe right on a card = complete / un-complete (lime panel with a tick). Swipe left = reveals a round delete button (`high` fill). Delete shows an Undo snackbar.
- Bottom centre: an extended pill button "＋ New task" (lime, ink text), floating above the list.

**Editor (bottom sheet, create and edit).** Drag handle; title "New task" / "Edit task"; big borderless title field (autofocus on create); "Add details" description field; **Due** chips: Today · Tomorrow · Pick date (the chosen date shows as a selected chip, e.g. "Fri 4 Dec"); **Priority** chips: Low · Medium · High with their dots; edit mode adds a "Completed" switch and a delete icon; full-width lime button "Add task" / "Save changes" pinned above the keyboard.

**Account sheet.** The signed-in email, a "Dark mode" switch, "Sign out".

**States.** Loading: three skeleton cards. No tasks at all: headline "Nothing on your plate", one line of help, primary "Add your first task", secondary "Load sample tasks". All of today done: headline reads "All clear" and the progress bar is full. Filters match nothing: "No tasks match your filters" + "Clear filters". Stream error: the failure message + "Try again".

### What changed from the reference, and why (goes in the README)

| Reference | This app | Why |
|---|---|---|
| Purple header with blobs, "My tasks" | Plain top block with "3 left today" and a progress bar | The first thing a worker needs is the count, not a title |
| Check circle on the left, tiny text | Check circle on the right edge, 16 px text | Right-thumb reach; readable in sunlight |
| Tag chips | Priority rail + priority label | The brief has priority, not tags; never colour alone |
| Bottom bar with list / calendar icons | One "New task" pill | One destination does not need a nav bar |
| Full-page forms | Bottom-sheet editor with one-tap chips | Three-tap capture |
| Social-login buttons | Removed | Not in the brief; no dead controls |
| Decorative onboarding with an arrow | One screen that says what the app does | Sets expectations in five seconds |
| No filters shown | Always-visible filter chips with counts | Filtering is a graded requirement |
| Light only | Light + true dark | Night shifts, battery |

---

### Task 0: Brief, toolchain, Firebase project

**Files:**
- Create: `docs/brief.md`, `.gitignore` entries
- No app code yet

**Interfaces:**
- Produces: a working `flutter` + `flutterfire` on PATH, a Firebase project id, Email/Password auth enabled, Firestore created.

- [x] **Step 1: Write `docs/brief.md`** with the requirement table above (R1–R13). No names, no email addresses. Create `docs/PROGRESS.md` with the headings "Done" and "Needs Ansh".

- [x] **Step 2: Install Flutter** (one download, nothing else running)

```bash
brew install --cask flutter
flutter --version          # note the exact version; it is pinned in CI in Task 1
flutter config --no-analytics
dart pub global activate flutterfire_cli
echo 'export PATH="$PATH:$HOME/.pub-cache/bin"' >> ~/.zshrc && source ~/.zshrc
flutter devices            # must list "Chrome (web)"
```

Expected: Flutter 3.50.x, Chrome listed. `flutter doctor` warnings about Android toolchain and iOS simulators are fine (not used locally).

- [x] **Step 3 🧑: Point the Firebase CLI at your own Google account.** It is currently logged in as the HobbyFi team account, and this project must not live there.

```bash
firebase login:add          # choose your personal Google account in the browser
firebase login:use <that account's email>
```

- [x] **Step 4 🧑: Create the Firebase project** at https://console.firebase.google.com (about 8 minutes)
  1. Add project, name `gig-tasks`, Google Analytics off.
  2. Build → Authentication → Get started → Email/Password → Enable.
  3. Authentication → Settings → User actions: leave "Email enumeration protection" on (the app's error messages are written for it).
  4. Build → Firestore Database → Create database → **production mode** → region `asia-south1 (Mumbai)`.
  5. Save the project id as the only line of `docs/firebase-project.txt`.

  Steps 3 and 4 are done by Ansh **before** the unattended run starts. If `docs/firebase-project.txt` is missing, follow the "Firebase prerequisite" rule at the top.

- [x] **Step 5: Commit** (`git init` first)

```bash
git init -b main
printf 'design/\n' >> .gitignore
git add docs .gitignore && git commit -m "docs: add assignment brief and build plan"
```

---

### Task 1: Scaffold, theme, prefs, CI

**Files:**
- Create: everything from `flutter create`, `analysis_options.yaml`, `lib/main.dart`, `lib/app.dart`, `lib/core/theme/app_colors.dart`, `lib/core/theme/app_theme.dart`, `lib/core/prefs/app_prefs.dart`, `lib/core/time/clock.dart`, `lib/core/widgets/phone_frame.dart`, `lib/core/widgets/brand_mark.dart`, `assets/fonts/` (Bricolage Grotesque + Inter variable TTFs), `.github/workflows/ci.yml`, `firebase.json`
- Modify: `pubspec.yaml`, `android/app/src/main/AndroidManifest.xml`
- Test: `test/core/prefs/app_prefs_test.dart`

**Interfaces:**
- Produces:
  - `AppPalette` theme extension (`AppPalette.light`, `AppPalette.dark`; fields `background, surface, ink, muted, hairline, accent, onAccent, high, highText, medium, mediumText, low, lowText`) and `context.palette`
  - `AppTheme.light`, `AppTheme.dark` (`ThemeData`), `AppText` text-style helpers
  - `sharedPreferencesProvider` (`Provider<SharedPreferences>`, overridden in `main`), `appPrefsProvider` (`Provider<AppPrefs>`), `AppPrefs.onboardingSeen` (bool getter), `AppPrefs.setOnboardingSeen()`, `themeModeProvider` (`NotifierProvider<ThemeModeNotifier, ThemeMode>`, method `toggle()`)
  - `clockProvider` (`Provider<DateTime Function()>`)
  - `PhoneFrame({required Widget child})`, `BrandMark({double size = 96})`

- [x] **Step 1: Create the project in place**

```bash
flutter create --org com.anshhardaha --project-name task_manager --platforms android,ios,web .
flutter pub add flutter_riverpod firebase_core firebase_auth cloud_firestore shared_preferences flutter_slidable intl
flutter pub add --dev flutter_launcher_icons
flutterfire configure --project=<project id> --platforms=android,ios,web --yes
```

Expected: `lib/firebase_options.dart` exists; `android/app/google-services.json` exists. `firebase_options.dart` is committed on purpose: Firebase client keys are identifiers, not secrets; access is controlled by the security rules (README says so).

- [x] **Step 2: Lints** in `analysis_options.yaml`

```yaml
include: package:flutter_lints/flutter.yaml
analyzer:
  language:
    strict-casts: true
    strict-raw-types: true
linter:
  rules:
    prefer_const_constructors: true
    prefer_final_locals: true
    require_trailing_commas: true
    avoid_print: true
    unawaited_futures: true
```

- [x] **Step 3: Android manifest.** In `android/app/src/main/AndroidManifest.xml` add `<uses-permission android:name="android.permission.INTERNET"/>` above `<application>` and set `android:label="Gig Tasks"`. (The template only grants INTERNET to debug builds; the release APK is what the reviewer installs.)

- [x] **Step 4: Fonts, palette, theme.** Download the Bricolage Grotesque and Inter variable TTFs (OFL) from `github.com/google/fonts` (`ofl/bricolagegrotesque/`, `ofl/inter/`) into `assets/fonts/` and register the families `Bricolage` and `Inter` in `pubspec.yaml`. If a download fails, fall back to Poppins (`ofl/poppins`, static files) for display and note it in `docs/PROGRESS.md`.

`app_colors.dart` holds the palette from the "Tokens" table as a theme extension:

```dart
import 'package:flutter/material.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.ink,
    required this.muted,
    required this.hairline,
    required this.accent,
    required this.onAccent,
    required this.high,
    required this.highText,
    required this.medium,
    required this.mediumText,
    required this.low,
    required this.lowText,
  });

  final Color background, surface, ink, muted, hairline, accent, onAccent;
  final Color high, highText, medium, mediumText, low, lowText;

  static const light = AppPalette(
    background: Color(0xFFF6F4EF),
    surface: Color(0xFFFFFFFF),
    ink: Color(0xFF14151A),
    muted: Color(0xFF5F626A),
    hairline: Color(0xFFE7E3DA),
    accent: Color(0xFFC8F031),
    onAccent: Color(0xFF14151A),
    high: Color(0xFFE5482D),
    highText: Color(0xFFB93A22),
    medium: Color(0xFFF5A524),
    mediumText: Color(0xFF8A5A00),
    low: Color(0xFF64748B),
    lowText: Color(0xFF475569),
  );

  static const dark = AppPalette(
    background: Color(0xFF0F1012),
    surface: Color(0xFF1A1B1F),
    ink: Color(0xFFF2F1EC),
    muted: Color(0xFFA3A5AC),
    hairline: Color(0xFF2A2B31),
    accent: Color(0xFFC8F031),
    onAccent: Color(0xFF14151A),
    high: Color(0xFFFF6B4F),
    highText: Color(0xFFFF8B73),
    medium: Color(0xFFF5B544),
    mediumText: Color(0xFFF7C56B),
    low: Color(0xFF8A99AD),
    lowText: Color(0xFFA9B5C5),
  );

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) =>
      t < 0.5 ? this : (other as AppPalette? ?? this);
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
```

`app_theme.dart`: `AppTheme.light` / `AppTheme.dark` built from the matching palette. Material 3; hand-built `ColorScheme` (`primary: accent`, `onPrimary: onAccent`, `surface`, `onSurface: ink`, `error: high`, `outline: hairline`); `scaffoldBackgroundColor: background`; `fontFamily: 'Inter'`; `extensions: [palette]`. Component themes: `FilledButton` = lime pill, min height 54, button text style; `TextButton` foreground `ink`; `InputDecorationTheme` = filled `surface`, 14 radius, 1 px `hairline` border, 1.5 px `ink` when focused, `high` when in error, label above the field; `textSelectionTheme` cursor and handles `ink`; `ChipThemeData` fully rounded with hairline border; `BottomSheetThemeData` surface with 24 top radius and drag handle; `SnackBarThemeData` floating, ink background. Also an `AppText` class with the scale from "Type" (`AppText.headline(context)`, `.title`, `.section`, `.body`, `.bodyStrong`, `.meta`), each setting `fontFamily`, `fontWeight` and `fontVariations: [FontVariation('wght', w)]`, with `FontFeature.tabularFigures()` on `meta` and `headline`.

- [x] **Step 5: Write the failing prefs test** `test/core/prefs/app_prefs_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/core/prefs/app_prefs.dart';

void main() {
  test('onboardingSeen is false first, true after setOnboardingSeen', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPrefs(await SharedPreferences.getInstance());
    expect(prefs.onboardingSeen, isFalse);
    await prefs.setOnboardingSeen();
    expect(prefs.onboardingSeen, isTrue);
  });

  test('themeMode round-trips', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = AppPrefs(await SharedPreferences.getInstance());
    expect(prefs.themeMode, 'system');
    await prefs.setThemeMode('dark');
    expect(prefs.themeMode, 'dark');
  });
}
```

Run: `flutter test test/core/prefs/app_prefs_test.dart` → FAIL (file missing).

- [x] **Step 6: Implement** `lib/core/prefs/app_prefs.dart` and `lib/core/time/clock.dart`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppPrefs {
  AppPrefs(this._prefs);
  final SharedPreferences _prefs;

  bool get onboardingSeen => _prefs.getBool('onboardingSeen') ?? false;
  Future<void> setOnboardingSeen() => _prefs.setBool('onboardingSeen', true);

  String get themeMode => _prefs.getString('themeMode') ?? 'system';
  Future<void> setThemeMode(String mode) => _prefs.setString('themeMode', mode);
}

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('overridden in main()'),
);

final appPrefsProvider = Provider<AppPrefs>(
  (ref) => AppPrefs(ref.watch(sharedPreferencesProvider)),
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() =>
      ThemeMode.values.byName(ref.read(appPrefsProvider).themeMode);

  void toggle() {
    final dark = state == ThemeMode.dark;
    state = dark ? ThemeMode.light : ThemeMode.dark;
    ref.read(appPrefsProvider).setThemeMode(state.name);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
```

```dart
// lib/core/time/clock.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Now" is injected so date-section logic can be tested with a fixed clock.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
```

Run the test → PASS.

- [x] **Step 7: `main.dart`, `app.dart`, `PhoneFrame`, `BrandMark`**

```dart
// lib/main.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/prefs/app_prefs.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // Local data storage: tasks stay readable and writable offline and sync later.
  FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: true);
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const TaskManagerApp(),
    ),
  );
}
```

`app.dart`: `TaskManagerApp` is a `ConsumerWidget` returning `MaterialApp(title: 'Gig Tasks', theme: AppTheme.light, darkTheme: AppTheme.dark, themeMode: ref.watch(themeModeProvider), builder: (_, child) => PhoneFrame(child: child!), home: const Scaffold(body: Center(child: BrandMark())))` (home becomes `AppGate` in Task 6).
`PhoneFrame`: `ColoredBox` in `ink`, `Center`, `ConstrainedBox(maxWidth: 480)`, `ClipRect`, child. On phones it is invisible; on the web demo the app sits as a phone-width column.
`BrandMark`: a lime (`accent`) rounded square (26 % radius) with an `onAccent` `Icons.check_rounded` at 58 % of the size. No dots, no shadow. Pure widgets, no image asset.

- [x] **Step 8: CI** `.github/workflows/ci.yml` (replace `FLUTTER_VERSION` with the version from Task 0)

```yaml
name: CI
on:
  push:
    branches: [main]
    tags: ['v*']
  pull_request:
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: 'FLUTTER_VERSION', channel: stable, cache: true }
      - run: flutter pub get
      - run: dart format --output=none --set-exit-if-changed lib test
      - run: flutter analyze
      - run: flutter test --coverage
  apk:
    needs: test
    if: startsWith(github.ref, 'refs/tags/v')
    runs-on: ubuntu-latest
    permissions: { contents: write }
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with: { distribution: temurin, java-version: '17' }
      - uses: subosito/flutter-action@v2
        with: { flutter-version: 'FLUTTER_VERSION', channel: stable, cache: true }
      - run: flutter build apk --release
      - uses: softprops/action-gh-release@v2
        with:
          files: build/app/outputs/flutter-apk/app-release.apk
```

- [x] **Step 9: Run it**

```bash
dart format lib test && flutter analyze && flutter test
flutter run -d chrome        # lime brand mark on paper, centred, fonts loaded
```

- [x] **Step 10: Commit** `git add -A && git commit -m "chore: scaffold app, theme, prefs and CI"`

---

### Task 2: Task domain (entity, filter + sort, date sections)

**Files:**
- Create: `lib/features/tasks/domain/task.dart`, `lib/features/tasks/domain/usecases/filter_tasks.dart`, `lib/features/tasks/domain/usecases/group_tasks_by_due.dart`, `lib/features/tasks/domain/usecases/task_summary.dart`
- Test: `test/features/tasks/domain/task_test.dart`, `filter_tasks_test.dart`, `group_tasks_by_due_test.dart`, `task_summary_test.dart`

**Interfaces:**
- Produces:
  - `enum TaskPriority { low, medium, high }` with `String get label` ("Low" / "Medium" / "High")
  - `class Task { id, title, description, dueDate, priority, isCompleted }`, `copyWith`, value equality, `static String? validateTitle(String?)`, `static DateTime dateOnly(DateTime)`
  - `enum StatusFilter { all, active, done }`
  - `class TaskFilter { priority (TaskPriority?), status, query }`, `isActive`, `matches(Task)`, `copyWith`, `clearPriority()`
  - `List<Task> applyTaskFilter(List<Task> tasks, TaskFilter filter)`: filtered copy, sorted by due date ascending
  - `enum DueSection { earlier, today, tomorrow, thisWeek, later }` with `label`
  - `DueSection sectionFor(DateTime due, DateTime now)`, `Map<DueSection, List<Task>> groupTasksByDue(List<Task> sorted, DateTime now)`
  - `TaskCounts countTasks(List<Task>)` (`all, active, done, byPriority`), `TodaySummary summarizeToday(List<Task>, DateTime now)` (`total, overdue, leftToday, doneToday, dueToday, progress, hasOverdue, headline`)

- [x] **Step 1: Write the failing tests**

```dart
// test/features/tasks/domain/filter_tasks_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/usecases/filter_tasks.dart';

Task t(
  String id,
  int day, {
  TaskPriority p = TaskPriority.medium,
  bool done = false,
  String description = '',
}) =>
    Task(
      id: id,
      title: id,
      description: description,
      dueDate: DateTime(2026, 12, day),
      priority: p,
      isCompleted: done,
    );

void main() {
  test('sorts by due date, earliest first', () {
    final out = applyTaskFilter([t('c', 9), t('a', 1), t('b', 5)], const TaskFilter());
    expect(out.map((e) => e.id), ['a', 'b', 'c']);
  });

  test('same due date: higher priority first, then title A to Z', () {
    final out = applyTaskFilter(
      [t('b', 1), t('a', 1), t('z', 1, p: TaskPriority.high)],
      const TaskFilter(),
    );
    expect(out.map((e) => e.id), ['z', 'a', 'b']);
  });

  test('priority filter keeps only that priority', () {
    final out = applyTaskFilter(
      [t('a', 1, p: TaskPriority.high), t('b', 2), t('c', 3, p: TaskPriority.low)],
      const TaskFilter(priority: TaskPriority.high),
    );
    expect(out.map((e) => e.id), ['a']);
  });

  test('status filter: active hides completed, done shows only completed', () {
    final tasks = [t('a', 1, done: true), t('b', 2)];
    expect(
      applyTaskFilter(tasks, const TaskFilter(status: StatusFilter.active)).single.id,
      'b',
    );
    expect(
      applyTaskFilter(tasks, const TaskFilter(status: StatusFilter.done)).single.id,
      'a',
    );
  });

  test('priority and status combine', () {
    final tasks = [
      t('a', 1, p: TaskPriority.high, done: true),
      t('b', 2, p: TaskPriority.high),
      t('c', 3),
    ];
    final out = applyTaskFilter(
      tasks,
      const TaskFilter(priority: TaskPriority.high, status: StatusFilter.active),
    );
    expect(out.single.id, 'b');
  });

  test('query matches title or description, ignoring case', () {
    final tasks = [t('Invoice', 1), t('b', 2, description: 'send INVOICE copy'), t('c', 3)];
    final out = applyTaskFilter(tasks, const TaskFilter(query: 'invoice'));
    expect(out.map((e) => e.id), ['Invoice', 'b']);
  });

  test('does not mutate the input list', () {
    final input = [t('b', 5), t('a', 1)];
    applyTaskFilter(input, const TaskFilter());
    expect(input.map((e) => e.id), ['b', 'a']);
  });

  test('isActive is false for the default filter and true otherwise', () {
    expect(const TaskFilter().isActive, isFalse);
    expect(const TaskFilter(status: StatusFilter.done).isActive, isTrue);
    expect(const TaskFilter(priority: TaskPriority.low).isActive, isTrue);
  });
}
```

```dart
// test/features/tasks/domain/group_tasks_by_due_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/usecases/group_tasks_by_due.dart';

void main() {
  final now = DateTime(2026, 12, 1, 23, 30); // late evening on purpose

  test('section boundaries use calendar days, not 24-hour windows', () {
    expect(sectionFor(DateTime(2026, 11, 30), now), DueSection.earlier);
    expect(sectionFor(DateTime(2026, 12, 1), now), DueSection.today);
    expect(sectionFor(DateTime(2026, 12, 2), now), DueSection.tomorrow);
    expect(sectionFor(DateTime(2026, 12, 3), now), DueSection.thisWeek);
    expect(sectionFor(DateTime(2026, 12, 7), now), DueSection.thisWeek);
    expect(sectionFor(DateTime(2026, 12, 8), now), DueSection.later);
  });

  test('groups keep section order and task order, and skip empty sections', () {
    Task t(String id, DateTime due) => Task(id: id, title: id, dueDate: due);
    final grouped = groupTasksByDue(
      [
        t('a', DateTime(2026, 12, 1)),
        t('b', DateTime(2026, 12, 1)),
        t('c', DateTime(2026, 12, 20)),
      ],
      now,
    );
    expect(grouped.keys.toList(), [DueSection.today, DueSection.later]);
    expect(grouped[DueSection.today]!.map((e) => e.id), ['a', 'b']);
  });
}
```

```dart
// test/features/tasks/domain/task_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';

void main() {
  test('validateTitle rejects empty and over-long titles', () {
    expect(Task.validateTitle('   '), isNotNull);
    expect(Task.validateTitle('a' * 101), isNotNull);
    expect(Task.validateTitle('Submit weekly invoice'), isNull);
  });

  test('copyWith changes only the given fields and keeps equality by value', () {
    final a = Task(id: '1', title: 'x', dueDate: DateTime(2026, 12, 1));
    expect(a.copyWith(isCompleted: true).isCompleted, isTrue);
    expect(a.copyWith(), a);
  });

  test('dateOnly drops the time of day', () {
    expect(Task.dateOnly(DateTime(2026, 12, 1, 18, 45)), DateTime(2026, 12, 1));
  });
}
```

- [x] **Step 2: Run** `flutter test test/features/tasks/domain` → FAIL (files missing).

- [x] **Step 3: Implement**

```dart
// lib/features/tasks/domain/task.dart
enum TaskPriority {
  low('Low'),
  medium('Medium'),
  high('High');

  const TaskPriority(this.label);
  final String label;
}

class Task {
  const Task({
    required this.id,
    required this.title,
    required this.dueDate,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String description;

  /// Local midnight of the due day (the app has no time-of-day).
  final DateTime dueDate;
  final TaskPriority priority;
  final bool isCompleted;

  static const maxTitleLength = 100;
  static const maxDescriptionLength = 1000;

  static String? validateTitle(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Give the task a title';
    if (v.length > maxTitleLength) return 'Keep the title under 100 characters';
    return null;
  }

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    bool? isCompleted,
  }) =>
      Task(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        dueDate: dueDate ?? this.dueDate,
        priority: priority ?? this.priority,
        isCompleted: isCompleted ?? this.isCompleted,
      );

  @override
  bool operator ==(Object other) =>
      other is Task &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.dueDate == dueDate &&
      other.priority == priority &&
      other.isCompleted == isCompleted;

  @override
  int get hashCode =>
      Object.hash(id, title, description, dueDate, priority, isCompleted);
}
```

```dart
// lib/features/tasks/domain/usecases/filter_tasks.dart
import '../task.dart';

enum StatusFilter { all, active, done }

class TaskFilter {
  const TaskFilter({this.priority, this.status = StatusFilter.all, this.query = ''});

  /// null means "any priority".
  final TaskPriority? priority;
  final StatusFilter status;
  final String query;

  bool get isActive =>
      priority != null || status != StatusFilter.all || query.trim().isNotEmpty;

  bool matches(Task task) {
    if (priority != null && task.priority != priority) return false;
    final statusOk = switch (status) {
      StatusFilter.all => true,
      StatusFilter.active => !task.isCompleted,
      StatusFilter.done => task.isCompleted,
    };
    if (!statusOk) return false;
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return task.title.toLowerCase().contains(q) ||
        task.description.toLowerCase().contains(q);
  }

  TaskFilter copyWith({TaskPriority? priority, StatusFilter? status, String? query}) =>
      TaskFilter(
        priority: priority ?? this.priority,
        status: status ?? this.status,
        query: query ?? this.query,
      );

  TaskFilter clearPriority() => TaskFilter(status: status, query: query);

  @override
  bool operator ==(Object other) =>
      other is TaskFilter &&
      other.priority == priority &&
      other.status == status &&
      other.query == query;

  @override
  int get hashCode => Object.hash(priority, status, query);
}

/// Earliest due date first; on the same day high priority first, then A to Z.
int compareTasks(Task a, Task b) {
  final byDate = a.dueDate.compareTo(b.dueDate);
  if (byDate != 0) return byDate;
  final byPriority = b.priority.index.compareTo(a.priority.index);
  if (byPriority != 0) return byPriority;
  return a.title.toLowerCase().compareTo(b.title.toLowerCase());
}

List<Task> applyTaskFilter(List<Task> tasks, TaskFilter filter) =>
    tasks.where(filter.matches).toList()..sort(compareTasks);
```

```dart
// lib/features/tasks/domain/usecases/group_tasks_by_due.dart
import '../task.dart';

enum DueSection {
  earlier('Earlier'),
  today('Today'),
  tomorrow('Tomorrow'),
  thisWeek('This week'),
  later('Later');

  const DueSection(this.label);
  final String label;
}

DueSection sectionFor(DateTime due, DateTime now) {
  // UTC dates so the day difference is never thrown off by daylight saving.
  final days = DateTime.utc(due.year, due.month, due.day)
      .difference(DateTime.utc(now.year, now.month, now.day))
      .inDays;
  if (days < 0) return DueSection.earlier;
  if (days == 0) return DueSection.today;
  if (days == 1) return DueSection.tomorrow;
  if (days <= 6) return DueSection.thisWeek;
  return DueSection.later;
}

/// [sorted] must already be in due-date order; order is preserved.
Map<DueSection, List<Task>> groupTasksByDue(List<Task> sorted, DateTime now) {
  final groups = <DueSection, List<Task>>{};
  for (final section in DueSection.values) {
    final inSection =
        sorted.where((t) => sectionFor(t.dueDate, now) == section).toList();
    if (inSection.isNotEmpty) groups[section] = inSection;
  }
  return groups;
}
```

- [x] **Step 3b: Today summary and counts (drives the home headline and the chip counts).** Test first:

```dart
// test/features/tasks/domain/task_summary_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/usecases/task_summary.dart';

void main() {
  final now = DateTime(2026, 12, 1, 14);
  Task t(String id, int month, int day, {bool done = false, TaskPriority p = TaskPriority.medium}) =>
      Task(id: id, title: id, dueDate: DateTime(2026, month, day), isCompleted: done, priority: p);

  test('summarizeToday counts overdue, left today and done today', () {
    final s = summarizeToday(
      [
        t('late', 11, 29),
        t('late-done', 11, 29, done: true),
        t('a', 12, 1),
        t('b', 12, 1, done: true),
        t('future', 12, 9),
      ],
      now,
    );
    expect(s.overdue, 1);
    expect(s.leftToday, 1);
    expect(s.doneToday, 1);
    expect(s.dueToday, 2);
    expect(s.progress, 0.5);
    expect(s.total, 5);
  });

  test('headline: overdue wins, then left today, then all clear, then nothing planned', () {
    expect(summarizeToday([t('late', 11, 29), t('a', 12, 1)], now).headline, '1 overdue');
    expect(summarizeToday([t('a', 12, 1), t('b', 12, 1)], now).headline, '2 left today');
    expect(summarizeToday([t('b', 12, 1, done: true)], now).headline, 'All clear');
    expect(summarizeToday([], now).headline, 'Nothing planned');
  });

  test('countTasks counts by status and by priority', () {
    final c = countTasks([
      t('a', 12, 1, p: TaskPriority.high),
      t('b', 12, 1, done: true, p: TaskPriority.high),
      t('c', 12, 2, p: TaskPriority.low),
    ]);
    expect(c.all, 3);
    expect(c.active, 2);
    expect(c.done, 1);
    expect(c.byPriority[TaskPriority.high], 2);
    expect(c.byPriority[TaskPriority.medium], 0);
    expect(c.byPriority[TaskPriority.low], 1);
  });
}
```

Run → FAIL. Then implement:

```dart
// lib/features/tasks/domain/usecases/task_summary.dart
import '../task.dart';

class TaskCounts {
  const TaskCounts({
    required this.all,
    required this.active,
    required this.done,
    required this.byPriority,
  });

  final int all;
  final int active;
  final int done;
  final Map<TaskPriority, int> byPriority;
}

TaskCounts countTasks(List<Task> tasks) => TaskCounts(
      all: tasks.length,
      active: tasks.where((t) => !t.isCompleted).length,
      done: tasks.where((t) => t.isCompleted).length,
      byPriority: {
        for (final p in TaskPriority.values)
          p: tasks.where((t) => t.priority == p).length,
      },
    );

class TodaySummary {
  const TodaySummary({
    required this.total,
    required this.overdue,
    required this.leftToday,
    required this.doneToday,
  });

  /// Every task the user has.
  final int total;

  /// Not completed and due before today.
  final int overdue;
  final int leftToday;
  final int doneToday;

  int get dueToday => leftToday + doneToday;
  double get progress => dueToday == 0 ? 0 : doneToday / dueToday;
  bool get hasOverdue => overdue > 0;

  String get headline {
    if (overdue > 0) return '$overdue overdue';
    if (leftToday > 0) return '$leftToday left today';
    if (total == 0) return 'Nothing planned';
    return 'All clear';
  }
}

TodaySummary summarizeToday(List<Task> tasks, DateTime now) {
  final today = Task.dateOnly(now);
  var overdue = 0;
  var left = 0;
  var done = 0;
  for (final task in tasks) {
    final due = Task.dateOnly(task.dueDate);
    if (due.isBefore(today)) {
      if (!task.isCompleted) overdue++;
    } else if (due == today) {
      if (task.isCompleted) {
        done++;
      } else {
        left++;
      }
    }
  }
  return TodaySummary(
    total: tasks.length,
    overdue: overdue,
    leftToday: left,
    doneToday: done,
  );
}
```

- [x] **Step 4: Run** `flutter test test/features/tasks/domain` → PASS (16 tests).
- [x] **Step 5: Commit** `git add -A && git commit -m "feat(tasks): task entity, filter + sort and due-date sections"`

---

### Task 3: Failures and the auth feature (domain + data)

**Files:**
- Create: `lib/core/error/app_failure.dart`, `lib/features/auth/domain/app_user.dart`, `lib/features/auth/domain/auth_repository.dart`, `lib/features/auth/data/auth_error_mapper.dart`, `lib/features/auth/data/firebase_auth_repository.dart`
- Test: `test/features/auth/data/auth_error_mapper_test.dart`

**Interfaces:**
- Produces:
  - `sealed class AppFailure implements Exception { String message }` with `AuthFailure(message)`, `NetworkFailure()`, `PermissionFailure()`, `UnknownFailure()`
  - `class AppUser { String id; String email }` (value equality)
  - `abstract interface class AuthRepository { Stream<AppUser?> authStateChanges(); Future<void> signIn({required String email, required String password}); Future<void> signUp({required String email, required String password}); Future<void> sendPasswordReset(String email); Future<void> signOut(); }`
  - `AppFailure mapAuthError(String code)`
  - `class FirebaseAuthRepository implements AuthRepository` (constructor takes `FirebaseAuth`)

- [x] **Step 1: Failing test**

```dart
// test/features/auth/data/auth_error_mapper_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/auth/data/auth_error_mapper.dart';

void main() {
  test('wrong email or password gives one clear message', () {
    for (final code in ['invalid-credential', 'wrong-password', 'user-not-found']) {
      expect(mapAuthError(code).message, 'Email or password is incorrect.');
    }
  });

  test('known sign-up errors are specific', () {
    expect(
      mapAuthError('email-already-in-use').message,
      'An account already exists for this email. Try logging in.',
    );
    expect(
      mapAuthError('weak-password').message,
      'Use a password with at least 6 characters.',
    );
    expect(mapAuthError('invalid-email').message, 'That email address is not valid.');
  });

  test('network and rate-limit errors map to their own failures', () {
    expect(mapAuthError('network-request-failed'), isA<NetworkFailure>());
    expect(
      mapAuthError('too-many-requests').message,
      'Too many attempts. Wait a minute and try again.',
    );
  });

  test('unknown codes never leak raw Firebase text', () {
    expect(mapAuthError('some-new-code'), isA<UnknownFailure>());
  });
}
```

Run → FAIL.

- [x] **Step 2: Implement**

```dart
// lib/core/error/app_failure.dart
sealed class AppFailure implements Exception {
  const AppFailure(this.message);

  /// Safe to show to the user.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class AuthFailure extends AppFailure {
  const AuthFailure(super.message);
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure()
      : super("You're offline. Check your connection and try again.");
}

final class PermissionFailure extends AppFailure {
  const PermissionFailure() : super("You don't have access to do that.");
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure() : super('Something went wrong. Please try again.');
}
```

```dart
// lib/features/auth/data/auth_error_mapper.dart
import '../../../core/error/app_failure.dart';

/// Turns a FirebaseAuthException.code into a message a person can act on.
AppFailure mapAuthError(String code) => switch (code) {
      'invalid-credential' ||
      'wrong-password' ||
      'user-not-found' =>
        const AuthFailure('Email or password is incorrect.'),
      'email-already-in-use' => const AuthFailure(
          'An account already exists for this email. Try logging in.',
        ),
      'weak-password' =>
        const AuthFailure('Use a password with at least 6 characters.'),
      'invalid-email' => const AuthFailure('That email address is not valid.'),
      'user-disabled' => const AuthFailure('This account has been disabled.'),
      'too-many-requests' =>
        const AuthFailure('Too many attempts. Wait a minute and try again.'),
      'network-request-failed' => const NetworkFailure(),
      _ => const UnknownFailure(),
    };
```

```dart
// lib/features/auth/domain/app_user.dart
class AppUser {
  const AppUser({required this.id, required this.email});
  final String id;
  final String email;

  @override
  bool operator ==(Object other) =>
      other is AppUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}
```

```dart
// lib/features/auth/domain/auth_repository.dart
import 'app_user.dart';

/// Implementations throw [AppFailure] and nothing else.
abstract interface class AuthRepository {
  Stream<AppUser?> authStateChanges();
  Future<void> signIn({required String email, required String password});
  Future<void> signUp({required String email, required String password});
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
}
```

```dart
// lib/features/auth/data/firebase_auth_repository.dart
import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/error/app_failure.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';
import 'auth_error_mapper.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);
  final FirebaseAuth _auth;

  @override
  Stream<AppUser?> authStateChanges() => _auth.authStateChanges().map(
        (u) => u == null ? null : AppUser(id: u.uid, email: u.email ?? ''),
      );

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() => _auth.signInWithEmailAndPassword(email: email, password: password));

  @override
  Future<void> signUp({required String email, required String password}) =>
      _guard(
        () => _auth.createUserWithEmailAndPassword(email: email, password: password),
      );

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email));

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<void> _guard(Future<Object?> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw mapAuthError(e.code);
    } catch (_) {
      throw const UnknownFailure();
    }
  }
}
```

- [x] **Step 3: Run** `flutter test test/features/auth` → PASS (4 tests). `flutter analyze` clean.
- [x] **Step 4: Commit** `feat(auth): auth repository, user entity and friendly error mapping`

---

### Task 4: Task data layer and security rules

**Files:**
- Create: `lib/features/tasks/domain/task_repository.dart`, `lib/features/tasks/data/task_mapper.dart`, `lib/features/tasks/data/firestore_task_repository.dart`, `firestore.rules`
- Modify: `firebase.json`
- Test: `test/features/tasks/data/task_mapper_test.dart`

**Interfaces:**
- Consumes: `Task`, `TaskPriority`, `AppFailure` subclasses
- Produces:
  - `abstract interface class TaskRepository { String newTaskId(String uid); Stream<List<Task>> watchTasks(String uid); Future<void> saveTask(String uid, Task task); Future<void> deleteTask(String uid, String taskId); Future<void> setCompleted(String uid, String taskId, {required bool completed}); }`
  - `TaskMapper.toMap(Task) → Map<String, Object?>` (no id, no `updatedAt`), `TaskMapper.fromMap(String id, Map<String, Object?>) → Task`
  - `class FirestoreTaskRepository implements TaskRepository` (constructor takes `FirebaseFirestore`)

- [x] **Step 1: Failing test**

```dart
// test/features/tasks/data/task_mapper_test.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/data/task_mapper.dart';
import 'package:task_manager/features/tasks/domain/task.dart';

void main() {
  final task = Task(
    id: 'abc',
    title: 'Submit weekly invoice',
    description: 'Before 6 pm',
    dueDate: DateTime(2026, 12, 4),
    priority: TaskPriority.high,
    isCompleted: true,
  );

  test('toMap writes exactly the fields the security rules allow', () {
    final map = TaskMapper.toMap(task);
    expect(map.keys.toSet(), {
      'title',
      'description',
      'dueDate',
      'priority',
      'isCompleted',
    });
    expect(map['priority'], 'high');
    expect(map['dueDate'], isA<Timestamp>());
  });

  test('fromMap(toMap(task)) returns an equal task', () {
    expect(TaskMapper.fromMap('abc', TaskMapper.toMap(task)), task);
  });

  test('unknown priority and missing fields fall back to safe defaults', () {
    final t = TaskMapper.fromMap('x', {
      'title': 'Old doc',
      'dueDate': Timestamp.fromDate(DateTime(2026, 12, 1)),
      'priority': 'urgent',
    });
    expect(t.priority, TaskPriority.medium);
    expect(t.description, '');
    expect(t.isCompleted, isFalse);
  });
}
```

Run → FAIL.

- [x] **Step 2: Implement**

```dart
// lib/features/tasks/domain/task_repository.dart
import 'task.dart';

/// Implementations throw [AppFailure] and nothing else.
abstract interface class TaskRepository {
  /// A new unique id, created locally (no network call).
  String newTaskId(String uid);

  /// Live list of the user's tasks, in due-date order.
  Stream<List<Task>> watchTasks(String uid);

  /// Creates the task, or replaces it if the id already exists.
  Future<void> saveTask(String uid, Task task);
  Future<void> deleteTask(String uid, String taskId);
  Future<void> setCompleted(String uid, String taskId, {required bool completed});
}
```

```dart
// lib/features/tasks/data/task_mapper.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/task.dart';

abstract final class TaskMapper {
  static Map<String, Object?> toMap(Task task) => {
        'title': task.title,
        'description': task.description,
        'dueDate': Timestamp.fromDate(task.dueDate),
        'priority': task.priority.name,
        'isCompleted': task.isCompleted,
      };

  static Task fromMap(String id, Map<String, Object?> map) {
    final due = map['dueDate'];
    final priorityName = map['priority'];
    return Task(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      dueDate: due is Timestamp
          ? Task.dateOnly(due.toDate())
          : Task.dateOnly(DateTime.now()),
      priority: TaskPriority.values.firstWhere(
        (p) => p.name == priorityName,
        orElse: () => TaskPriority.medium,
      ),
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }
}
```

```dart
// lib/features/tasks/data/firestore_task_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/app_failure.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import 'task_mapper.dart';

class FirestoreTaskRepository implements TaskRepository {
  FirestoreTaskRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _tasks(String uid) =>
      _db.collection('users').doc(uid).collection('tasks');

  @override
  String newTaskId(String uid) => _tasks(uid).doc().id;

  @override
  Stream<List<Task>> watchTasks(String uid) => _tasks(uid)
      .orderBy('dueDate')
      .snapshots()
      .map(
        (snap) => [
          for (final doc in snap.docs) TaskMapper.fromMap(doc.id, doc.data()),
        ],
      )
      .handleError((Object e) => throw _toFailure(e));

  @override
  Future<void> saveTask(String uid, Task task) => _guard(
        () => _tasks(uid).doc(task.id).set({
          ...TaskMapper.toMap(task),
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  @override
  Future<void> deleteTask(String uid, String taskId) =>
      _guard(() => _tasks(uid).doc(taskId).delete());

  @override
  Future<void> setCompleted(String uid, String taskId, {required bool completed}) =>
      _guard(
        () => _tasks(uid).doc(taskId).update({
          'isCompleted': completed,
          'updatedAt': FieldValue.serverTimestamp(),
        }),
      );

  Future<void> _guard(Future<void> Function() write) async {
    try {
      await write();
    } catch (e) {
      throw _toFailure(e);
    }
  }

  AppFailure _toFailure(Object e) {
    if (e is AppFailure) return e;
    if (e is FirebaseException) {
      return switch (e.code) {
        'permission-denied' => const PermissionFailure(),
        'unavailable' => const NetworkFailure(),
        _ => const UnknownFailure(),
      };
    }
    return const UnknownFailure();
  }
}
```

- [x] **Step 3: Security rules** `firestore.rules`

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    function isOwner(userId) {
      return request.auth != null && request.auth.uid == userId;
    }

    function isValidTask(data) {
      return data.keys().hasOnly(
               ['title', 'description', 'dueDate', 'priority', 'isCompleted', 'updatedAt'])
          && data.title is string
          && data.title.size() > 0 && data.title.size() <= 100
          && data.description is string && data.description.size() <= 1000
          && data.dueDate is timestamp
          && data.priority in ['low', 'medium', 'high']
          && data.isCompleted is bool;
    }

    match /users/{userId}/tasks/{taskId} {
      allow read, delete: if isOwner(userId);
      allow create, update: if isOwner(userId) && isValidTask(request.resource.data);
    }

    // Everything else is closed.
    match /{document=**} {
      allow read, write: if false;
    }
  }
}
```

Merge into `firebase.json` (keep the `flutter` block that `flutterfire configure` wrote):

```json
{
  "firestore": { "rules": "firestore.rules" },
  "hosting": {
    "public": "build/web",
    "ignore": ["firebase.json", "**/.*"],
    "rewrites": [{ "source": "**", "destination": "/index.html" }]
  }
}
```

Deploy: `firebase deploy --only firestore:rules --project <project id>` → "Deploy complete".

- [x] **Step 4: Run** `flutter test test/features/tasks/data` → PASS (3 tests). `flutter analyze` clean.
- [x] **Step 5: Commit** `feat(tasks): Firestore repository, mapper and per-user security rules`

---

### Task 5: State layer (providers, controllers, fakes)

**Files:**
- Create: `lib/features/auth/presentation/auth_providers.dart`, `lib/features/auth/presentation/auth_controller.dart`, `lib/features/tasks/presentation/task_providers.dart`, `lib/features/tasks/presentation/task_actions.dart`, `test/fakes/fake_auth_repository.dart`, `test/fakes/fake_task_repository.dart`
- Test: `test/features/auth/presentation/auth_controller_test.dart`, `test/features/tasks/presentation/task_providers_test.dart`

**Interfaces:**
- Consumes: everything from Tasks 2–4, `clockProvider`
- Produces:
  - `authRepositoryProvider` (`Provider<AuthRepository>`), `authStateProvider` (`StreamProvider<AppUser?>`)
  - `authControllerProvider` (`AsyncNotifierProvider<AuthController, void>`): `signIn(email, password)`, `signUp(email, password)`, `sendPasswordReset(email)`, `signOut()`; each returns `Future<bool>` (true on success) and leaves the error in `state`
  - `taskRepositoryProvider` (`Provider<TaskRepository>`), `tasksStreamProvider` (`StreamProvider<List<Task>>`), `taskFilterProvider` (`NotifierProvider<TaskFilterNotifier, TaskFilter>`: `setPriority(TaskPriority?)`, `setStatus(StatusFilter)`, `setQuery(String)`, `clear()`), `visibleTasksProvider` (`Provider<AsyncValue<List<Task>>>`), `groupedTasksProvider` (`Provider<AsyncValue<Map<DueSection, List<Task>>>>`), `taskCountsProvider` (`Provider<TaskCounts>`), `todaySummaryProvider` (`Provider<TodaySummary>`)
  - `taskActionsProvider` (`Provider<TaskActions>`): `String newId()`, `void save(Task)`, `void delete(String id)`, `void setCompleted(String id, {required bool completed})`
  - `taskWriteErrorProvider` (`NotifierProvider<TaskWriteErrorNotifier, AppFailure?>`: `report(AppFailure)`, `clear()`)
  - Fakes: `FakeAuthRepository({AppUser? user, AppFailure? failWith})` with `calls` log; `FakeTaskRepository()` with `seed(uid, tasks)`, `tasksOf(uid)`, `failWith`

- [x] **Step 1: Fakes**

```dart
// test/fakes/fake_task_repository.dart
import 'dart:async';

import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/task_repository.dart';

class FakeTaskRepository implements TaskRepository {
  final _store = <String, Map<String, Task>>{};
  final _changes = StreamController<String>.broadcast();
  var _nextId = 0;

  /// When set, every write throws this.
  AppFailure? failWith;

  void seed(String uid, List<Task> tasks) {
    _store[uid] = {for (final t in tasks) t.id: t};
    _changes.add(uid);
  }

  List<Task> tasksOf(String uid) => _sorted(uid);

  List<Task> _sorted(String uid) => (_store[uid]?.values.toList() ?? [])
    ..sort((a, b) => a.dueDate.compareTo(b.dueDate));

  @override
  String newTaskId(String uid) => 'fake-${_nextId++}';

  @override
  Stream<List<Task>> watchTasks(String uid) async* {
    yield _sorted(uid);
    await for (final changed in _changes.stream) {
      if (changed == uid) yield _sorted(uid);
    }
  }

  @override
  Future<void> saveTask(String uid, Task task) async {
    if (failWith != null) throw failWith!;
    (_store[uid] ??= {})[task.id] = task;
    _changes.add(uid);
  }

  @override
  Future<void> deleteTask(String uid, String taskId) async {
    if (failWith != null) throw failWith!;
    _store[uid]?.remove(taskId);
    _changes.add(uid);
  }

  @override
  Future<void> setCompleted(String uid, String taskId, {required bool completed}) async {
    if (failWith != null) throw failWith!;
    final t = _store[uid]![taskId]!;
    _store[uid]![taskId] = t.copyWith(isCompleted: completed);
    _changes.add(uid);
  }
}
```

```dart
// test/fakes/fake_auth_repository.dart
import 'dart:async';

import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/auth/domain/app_user.dart';
import 'package:task_manager/features/auth/domain/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AppUser? user, this.failWith}) : _user = user;

  AppUser? _user;
  AppFailure? failWith;
  final calls = <String>[];
  final _changes = StreamController<AppUser?>.broadcast();

  @override
  Stream<AppUser?> authStateChanges() async* {
    yield _user;
    yield* _changes.stream;
  }

  void _set(AppUser? user) {
    _user = user;
    _changes.add(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    calls.add('signIn:$email');
    if (failWith != null) throw failWith!;
    _set(AppUser(id: 'u1', email: email));
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    calls.add('signUp:$email');
    if (failWith != null) throw failWith!;
    _set(AppUser(id: 'u1', email: email));
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    calls.add('reset:$email');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<void> signOut() async {
    calls.add('signOut');
    _set(null);
  }
}
```

- [x] **Step 2: Failing tests**

```dart
// test/features/tasks/presentation/task_providers_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/core/time/clock.dart';
import 'package:task_manager/features/auth/domain/app_user.dart';
import 'package:task_manager/features/auth/presentation/auth_providers.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/domain/usecases/filter_tasks.dart';
import 'package:task_manager/features/tasks/domain/usecases/group_tasks_by_due.dart';
import 'package:task_manager/features/tasks/presentation/task_actions.dart';
import 'package:task_manager/features/tasks/presentation/task_providers.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../fakes/fake_task_repository.dart';

void main() {
  late FakeTaskRepository repo;
  late ProviderContainer container;

  Task t(String id, int day, {TaskPriority p = TaskPriority.medium}) =>
      Task(id: id, title: id, dueDate: DateTime(2026, 12, day), priority: p);

  setUp(() async {
    repo = FakeTaskRepository()
      ..seed('u1', [t('b', 5), t('a', 1, p: TaskPriority.high)])
      ..seed('other', [t('x', 1)]);
    container = ProviderContainer(
      retry: (_, __) => null,
      overrides: [
        authRepositoryProvider.overrideWithValue(
          FakeAuthRepository(user: const AppUser(id: 'u1', email: 'a@b.c')),
        ),
        taskRepositoryProvider.overrideWithValue(repo),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 1, 9)),
      ],
    );
    addTearDown(container.dispose);
    container.listen(authStateProvider, (_, __) {});
    await container.read(authStateProvider.future);
    container.listen(groupedTasksProvider, (_, __) {});
    await container.read(tasksStreamProvider.future);
  });

  List<String> visibleIds() =>
      container.read(visibleTasksProvider).requireValue.map((e) => e.id).toList();

  test('shows only the signed-in user\'s tasks, earliest due first', () {
    expect(visibleIds(), ['a', 'b']);
  });

  test('changing the filter changes the visible list', () {
    container.read(taskFilterProvider.notifier).setPriority(TaskPriority.high);
    expect(visibleIds(), ['a']);
    container.read(taskFilterProvider.notifier).clear();
    expect(visibleIds(), ['a', 'b']);
  });

  test('grouped view puts tasks under their date section', () {
    final grouped = container.read(groupedTasksProvider).requireValue;
    expect(grouped.keys.toList(), [DueSection.today, DueSection.thisWeek]);
  });

  test('setCompleted + status filter', () async {
    container.read(taskActionsProvider).setCompleted('a', completed: true);
    await Future<void>.delayed(Duration.zero);
    container.read(taskFilterProvider.notifier).setStatus(StatusFilter.done);
    expect(visibleIds(), ['a']);
  });

  test('delete then save with the same id restores the task (undo)', () async {
    final removed = repo.tasksOf('u1').firstWhere((e) => e.id == 'a');
    container.read(taskActionsProvider).delete('a');
    await Future<void>.delayed(Duration.zero);
    expect(visibleIds(), ['b']);
    container.read(taskActionsProvider).save(removed);
    await Future<void>.delayed(Duration.zero);
    expect(visibleIds(), ['a', 'b']);
  });

  test('a failed write is reported, not thrown', () async {
    repo.failWith = const PermissionFailure();
    container.read(taskActionsProvider).delete('a');
    await Future<void>.delayed(Duration.zero);
    expect(container.read(taskWriteErrorProvider), isA<PermissionFailure>());
  });

  test('summary and counts ignore the active filter', () {
    container.read(taskFilterProvider.notifier).setPriority(TaskPriority.high);
    expect(container.read(taskCountsProvider).all, 2);
    expect(container.read(todaySummaryProvider).headline, '1 left today');
  });
}
```

```dart
// test/features/auth/presentation/auth_controller_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/auth/presentation/auth_controller.dart';
import 'package:task_manager/features/auth/presentation/auth_providers.dart';

import '../../../fakes/fake_auth_repository.dart';

void main() {
  ProviderContainer containerWith(FakeAuthRepository repo) {
    final c = ProviderContainer(
      retry: (_, __) => null,
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('signIn success returns true and trims the email', () async {
    final repo = FakeAuthRepository();
    final c = containerWith(repo);
    final ok = await c.read(authControllerProvider.notifier).signIn(' a@b.c ', 'secret1');
    expect(ok, isTrue);
    expect(repo.calls, ['signIn:a@b.c']);
    expect(c.read(authControllerProvider).hasError, isFalse);
  });

  test('signIn failure returns false and exposes the failure', () async {
    final repo = FakeAuthRepository(
      failWith: const AuthFailure('Email or password is incorrect.'),
    );
    final c = containerWith(repo);
    final ok = await c.read(authControllerProvider.notifier).signIn('a@b.c', 'nope');
    expect(ok, isFalse);
    expect(c.read(authControllerProvider).error, isA<AuthFailure>());
  });

  test('signUp calls the repository', () async {
    final repo = FakeAuthRepository();
    final c = containerWith(repo);
    await c.read(authControllerProvider.notifier).signUp('a@b.c', 'secret1');
    expect(repo.calls, ['signUp:a@b.c']);
  });
}
```

Run → FAIL.

- [x] **Step 3: Implement**

```dart
// lib/features/auth/presentation/auth_providers.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/firebase_auth_repository.dart';
import '../domain/app_user.dart';
import '../domain/auth_repository.dart';

// Composition root: the one place the auth feature touches Firebase.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance),
);

final authStateProvider = StreamProvider<AppUser?>(
  (ref) => ref.watch(authRepositoryProvider).authStateChanges(),
);
```

```dart
// lib/features/auth/presentation/auth_controller.dart
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';

class AuthController extends AsyncNotifier<void> {
  @override
  FutureOr<void> build() {}

  Future<bool> signIn(String email, String password) => _run(
        () => ref
            .read(authRepositoryProvider)
            .signIn(email: email.trim(), password: password),
      );

  Future<bool> signUp(String email, String password) => _run(
        () => ref
            .read(authRepositoryProvider)
            .signUp(email: email.trim(), password: password),
      );

  Future<bool> sendPasswordReset(String email) =>
      _run(() => ref.read(authRepositoryProvider).sendPasswordReset(email.trim()));

  Future<bool> signOut() => _run(() => ref.read(authRepositoryProvider).signOut());

  Future<bool> _run(Future<void> Function() action) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(action);
    return !state.hasError;
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, void>(AuthController.new);
```

```dart
// lib/features/tasks/presentation/task_providers.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../auth/presentation/auth_providers.dart';
import '../data/firestore_task_repository.dart';
import '../domain/task.dart';
import '../domain/task_repository.dart';
import '../domain/usecases/filter_tasks.dart';
import '../domain/usecases/group_tasks_by_due.dart';
import '../domain/usecases/task_summary.dart';

// Composition root for the tasks feature (the one Firebase import here).
final taskRepositoryProvider = Provider<TaskRepository>(
  (ref) => FirestoreTaskRepository(FirebaseFirestore.instance),
);

/// Live tasks of whoever is signed in. Rebuilds when the user changes, which
/// also cancels the previous user's Firestore listener before sign-out.
final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) return Stream.value(const <Task>[]);
  return ref.watch(taskRepositoryProvider).watchTasks(user.id);
});

class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => const TaskFilter();

  void setPriority(TaskPriority? priority) => state =
      priority == null ? state.clearPriority() : state.copyWith(priority: priority);
  void setStatus(StatusFilter status) => state = state.copyWith(status: status);
  void setQuery(String query) => state = state.copyWith(query: query);
  void clear() => state = const TaskFilter();
}

final taskFilterProvider =
    NotifierProvider<TaskFilterNotifier, TaskFilter>(TaskFilterNotifier.new);

final visibleTasksProvider = Provider<AsyncValue<List<Task>>>((ref) {
  final filter = ref.watch(taskFilterProvider);
  return ref
      .watch(tasksStreamProvider)
      .whenData((tasks) => applyTaskFilter(tasks, filter));
});

final groupedTasksProvider =
    Provider<AsyncValue<Map<DueSection, List<Task>>>>((ref) {
  final now = ref.watch(clockProvider)();
  return ref
      .watch(visibleTasksProvider)
      .whenData((tasks) => groupTasksByDue(tasks, now));
});

/// Counts for the filter chips. Computed from ALL tasks, not the filtered list.
final taskCountsProvider = Provider<TaskCounts>(
  (ref) => countTasks(ref.watch(tasksStreamProvider).asData?.value ?? const []),
);

/// Drives the home headline and progress bar.
final todaySummaryProvider = Provider<TodaySummary>((ref) {
  final now = ref.watch(clockProvider)();
  return summarizeToday(
    ref.watch(tasksStreamProvider).asData?.value ?? const [],
    now,
  );
});
```

```dart
// lib/features/tasks/presentation/task_actions.dart
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../../auth/presentation/auth_providers.dart';
import '../domain/task.dart';
import 'task_providers.dart';

class TaskWriteErrorNotifier extends Notifier<AppFailure?> {
  @override
  AppFailure? build() => null;
  void report(AppFailure failure) => state = failure;
  void clear() => state = null;
}

final taskWriteErrorProvider =
    NotifierProvider<TaskWriteErrorNotifier, AppFailure?>(
  TaskWriteErrorNotifier.new,
);

/// Writes are fired, not awaited: Firestore applies them to the local cache at
/// once and the list stream updates, even offline. The Future only completes
/// when the server confirms, so a failure arrives later and is reported here.
class TaskActions {
  TaskActions(this._ref);
  final Ref _ref;

  String? get _uid => _ref.read(authStateProvider).asData?.value?.id;

  String newId() => _ref.read(taskRepositoryProvider).newTaskId(_uid ?? '');

  void save(Task task) =>
      _fire((uid) => _ref.read(taskRepositoryProvider).saveTask(uid, task));

  void delete(String taskId) =>
      _fire((uid) => _ref.read(taskRepositoryProvider).deleteTask(uid, taskId));

  void setCompleted(String taskId, {required bool completed}) => _fire(
        (uid) => _ref
            .read(taskRepositoryProvider)
            .setCompleted(uid, taskId, completed: completed),
      );

  void _fire(Future<void> Function(String uid) write) {
    final uid = _uid;
    if (uid == null) return;
    unawaited(
      write(uid).catchError((Object e) {
        _ref
            .read(taskWriteErrorProvider.notifier)
            .report(e is AppFailure ? e : const UnknownFailure());
      }),
    );
  }
}

final taskActionsProvider = Provider<TaskActions>(TaskActions.new);
```

- [x] **Step 4: Run** `flutter test test/features` → PASS (about 29 tests so far).
  Riverpod 3 note: failed providers retry automatically with a timer; tests pass `retry: (_, __) => null` so no timer is left pending. If the installed version rejects that parameter, read the Riverpod 3 migration page and adjust the test helper, not the app.
- [x] **Step 5: Commit** `feat: Riverpod state layer for auth and tasks, with in-memory fakes`

---

### Task 6: Onboarding, AppGate and the auth screen

**Files:**
- Create: `lib/features/onboarding/presentation/onboarding_screen.dart`, `lib/features/auth/presentation/app_gate.dart`, `lib/features/auth/presentation/auth_screen.dart`, `test/helpers/pump_app.dart`
- Modify: `lib/app.dart` (home → `const AppGate()`)
- Test: `test/features/auth/presentation/auth_screen_test.dart`, `test/features/auth/presentation/app_gate_test.dart`

**Interfaces:**
- Consumes: `authStateProvider`, `authControllerProvider`, `appPrefsProvider`, `BrandMark`, `AppFailure`
- Produces: `AppGate`, `AuthScreen`, `OnboardingScreen({required VoidCallback onDone})`, and the test helper `pumpApp`
- Keys: `onboarding-next`, `auth-email`, `auth-password`, `auth-toggle-visibility`, `auth-submit`, `auth-toggle-mode`, `auth-forgot`, `auth-error`

- [x] **Step 1: Test helper**

```dart
// test/helpers/pump_app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_manager/core/prefs/app_prefs.dart';
import 'package:task_manager/core/theme/app_theme.dart';
import 'package:task_manager/core/time/clock.dart';
import 'package:task_manager/features/auth/domain/app_user.dart';
import 'package:task_manager/features/auth/presentation/auth_providers.dart';
import 'package:task_manager/features/tasks/presentation/task_providers.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_task_repository.dart';

const demoUser = AppUser(id: 'u1', email: 'demo@example.com');

Future<void> pumpApp(
  WidgetTester tester,
  Widget child, {
  FakeAuthRepository? auth,
  FakeTaskRepository? tasks,
  bool onboardingSeen = true,
  DateTime? now,
}) async {
  SharedPreferences.setMockInitialValues({'onboardingSeen': onboardingSeen});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, __) => null,
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider
            .overrideWithValue(auth ?? FakeAuthRepository(user: demoUser)),
        taskRepositoryProvider.overrideWithValue(tasks ?? FakeTaskRepository()),
        clockProvider.overrideWithValue(() => now ?? DateTime(2026, 12, 1, 10)),
      ],
      child: MaterialApp(theme: AppTheme.light, home: child),
    ),
  );
  await tester.pumpAndSettle();
}
```

- [x] **Step 2: Failing widget tests**

```dart
// test/features/auth/presentation/auth_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/core/error/app_failure.dart';
import 'package:task_manager/features/auth/presentation/auth_screen.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  const email = ValueKey('auth-email');
  const password = ValueKey('auth-password');
  const submit = ValueKey('auth-submit');

  testWidgets('starts in log-in mode and toggles to sign-up', (tester) async {
    await pumpApp(tester, const AuthScreen(), auth: FakeAuthRepository());
    expect(find.text('Welcome back!'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
    await tester.pumpAndSettle();
    expect(find.text("Let's get started!"), findsOneWidget);
    expect(find.byKey(const ValueKey('auth-forgot')), findsNothing);
  });

  testWidgets('validates before calling Firebase', (tester) async {
    final repo = FakeAuthRepository();
    await pumpApp(tester, const AuthScreen(), auth: repo);
    await tester.enterText(find.byKey(email), 'not-an-email');
    await tester.enterText(find.byKey(password), '123');
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password needs at least 6 characters'), findsOneWidget);
    expect(repo.calls, isEmpty);
  });

  testWidgets('shows the failure message for wrong credentials', (tester) async {
    final repo = FakeAuthRepository(
      failWith: const AuthFailure('Email or password is incorrect.'),
    );
    await pumpApp(tester, const AuthScreen(), auth: repo);
    await tester.enterText(find.byKey(email), 'a@b.co');
    await tester.enterText(find.byKey(password), 'secret1');
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth-error')), findsOneWidget);
    expect(find.text('Email or password is incorrect.'), findsOneWidget);
  });

  testWidgets('sign-up mode calls signUp', (tester) async {
    final repo = FakeAuthRepository();
    await pumpApp(tester, const AuthScreen(), auth: repo);
    await tester.tap(find.byKey(const ValueKey('auth-toggle-mode')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(email), 'new@b.co');
    await tester.enterText(find.byKey(password), 'secret1');
    await tester.tap(find.byKey(submit));
    await tester.pumpAndSettle();
    expect(repo.calls, ['signUp:new@b.co']);
  });
}
```

```dart
// test/features/auth/presentation/app_gate_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/auth/presentation/app_gate.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('first launch shows onboarding, then the auth screen', (tester) async {
    await pumpApp(
      tester,
      const AppGate(),
      auth: FakeAuthRepository(),
      onboardingSeen: false,
    );
    expect(find.text('Get things done.'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('onboarding-next')));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back!'), findsOneWidget);
  });

  testWidgets('signed-in user lands on the task list', (tester) async {
    await pumpApp(tester, const AppGate());
    expect(find.byKey(const ValueKey('add-task-fab')), findsOneWidget);
  });
}
```

(The second `app_gate` test passes against a stand-in until Task 7: a `TaskListScreen` that is just a `Scaffold` with a `FloatingActionButton(key: ValueKey('add-task-fab'))`, replaced by the real screen in Task 7.)

Run → FAIL.

- [x] **Step 3: Implement to the "Design direction" specs for Onboarding and Auth**

`AppGate` (`ConsumerStatefulWidget`):
```dart
@override
Widget build(BuildContext context) {
  if (!_onboardingSeen) {
    return OnboardingScreen(
      onDone: () {
        ref.read(appPrefsProvider).setOnboardingSeen();
        setState(() => _onboardingSeen = true);
      },
    );
  }
  return ref.watch(authStateProvider).when(
        data: (user) => user == null ? const AuthScreen() : const TaskListScreen(),
        loading: () => const Scaffold(body: Center(child: BrandMark())),
        error: (_, __) => const AuthScreen(),
      );
}
```
`_onboardingSeen` is initialised in `initState` from `ref.read(appPrefsProvider).onboardingSeen`.

`OnboardingScreen`: `Scaffold` with the light palette's `ink` as background in both themes (it is the brand screen). `SafeArea`, 24 px padding, `Column`: `BrandMark(size: 72)` at the top left; `Spacer`; headline "Get things done." (`AppText.headline`, paper colour, size 40); 20 px gap; three rows, each a 20 px lime-tinted icon + one line in paper at 80 % opacity: `Icons.bolt_rounded` "Add a task in three taps", `Icons.today_rounded` "See what's left today at a glance", `Icons.cloud_off_rounded` "Works offline, syncs when you're back"; `Spacer`; full-width `FilledButton` "Get started" with key `onboarding-next`.

`AuthScreen` (`ConsumerStatefulWidget`), local state `_isSignUp = false`, `_obscure = true`, a `GlobalKey<FormState>`, two controllers disposed in `dispose`:
- `Scaffold(resizeToAvoidBottomInset: true)` → `SingleChildScrollView` → `Column`:
  - **Top panel:** `ink` container, bottom corners radius 28, `SafeArea(bottom: false)`, padding 24: `BrandMark(size: 56)`, 24 gap, title in `AppText.headline` (paper colour) inside an `AnimatedSwitcher`: `_isSignUp ? "Let's get started!" : 'Welcome back!'`, then one muted line: "Create an account to keep your tasks in sync." / "Log in to pick up where you left off."
  - **Form** (padding 24, `ConstrainedBox(maxWidth: 440)`, `AutofillGroup`, `Form`):
    - Label "Email" above the field. `TextFormField` (key `auth-email`, `keyboardType: emailAddress`, `autofillHints: [AutofillHints.email]`, `textInputAction: next`), validator: trimmed value must match `^[^@\s]+@[^@\s]+\.[^@\s]+$` else `'Enter a valid email address'`.
    - Label "Password". `TextFormField` (key `auth-password`, `obscureText: _obscure`, suffix `IconButton` key `auth-toggle-visibility` with a Semantics label, `onFieldSubmitted: (_) => _submit()`), validator: length ≥ 6 else `'Password needs at least 6 characters'`.
    - Sign-up mode: a hint row under the password, "At least 6 characters", with a small tick that turns from `muted` to `ink` once the rule is met (listen to the controller).
    - Log-in mode: right-aligned `TextButton` "Forgot password?" (key `auth-forgot`): validates the email alone, calls `sendPasswordReset`, shows a `SnackBar` "Password reset email sent to <email>" on success.
    - Error row: when `ref.watch(authControllerProvider)` has an `AppFailure` error, a rounded container tinted with `high` at 10 % holding `Icons.error_outline_rounded` and `Text(failure.message)` in `highText`, key `auth-error`, `Semantics(liveRegion: true)`.
    - Full-width `FilledButton` (key `auth-submit`, "Create account" / "Log in"); while `isLoading` it is disabled and shows a 20 px `CircularProgressIndicator` in `onAccent`.
    - Footer: centred `TextButton` (key `auth-toggle-mode`): "Already have an account? Log in" / "New here? Create an account". Toggling clears the form error and calls `ref.invalidate(authControllerProvider)` so a stale error does not follow into the other mode.
- `_submit()`: `if (!_formKey.currentState!.validate()) return;` then `signUp` or `signIn` on the controller. No navigation: `AppGate` swaps the screen when the auth stream emits.
- No social buttons.

- [x] **Step 4: Run** `flutter test test/features/auth` → PASS. `flutter run -d chrome`: register a real account and confirm it appears in the Firebase console; try a wrong password and confirm the message.
- [x] **Step 5: Commit** `feat(auth): onboarding, auth gate and log-in / sign-up screen`

---

### Task 7: Task list screen

**Files:**
- Create: `lib/features/tasks/presentation/task_list_screen.dart`, `lib/features/tasks/presentation/account_sheet.dart`, `widgets/today_header.dart`, `widgets/filter_bar.dart`, `widgets/task_tile.dart`, `widgets/priority_chip.dart`, `widgets/empty_state.dart`, `lib/features/tasks/presentation/sample_tasks.dart`
- Modify: `lib/features/auth/presentation/app_gate.dart` (real `TaskListScreen`)
- Test: `test/features/tasks/presentation/task_list_screen_test.dart`

**Interfaces:**
- Consumes: `groupedTasksProvider`, `tasksStreamProvider`, `taskCountsProvider`, `todaySummaryProvider`, `taskFilterProvider`, `taskActionsProvider`, `taskWriteErrorProvider`, `authControllerProvider`, `authStateProvider`, `themeModeProvider`, `clockProvider`
- Produces: `TaskListScreen`, `TaskTile({required Task task, required DateTime now})`, `PriorityChip(TaskPriority)`, `AccountSheet.show(BuildContext)`, `List<Task> sampleTasks(DateTime now, String Function() newId)`; opens `TaskEditorSheet.show(context, task: ...)` (built in Task 8; until then a stand-in static method that does nothing)
- Keys: `task-complete-<id>` (swipe-right action), `task-search`, `filter-status-all`, `filter-status-active`, `filter-status-done`, `filter-priority-low|medium|high`, `filter-clear`, `task-tile-<id>`, `task-check-<id>`, `task-delete-<id>`, `add-task-fab`, `menu-button`, `menu-theme`, `menu-sign-out`, `empty-state`, `add-samples`

- [x] **Step 1: Failing widget tests**

```dart
// test/features/tasks/presentation/task_list_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/presentation/task_list_screen.dart';

import '../../../fakes/fake_auth_repository.dart';
import '../../../fakes/fake_task_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  FakeTaskRepository seeded() => FakeTaskRepository()
    ..seed('u1', [
      Task(
        id: 'rent',
        title: 'Pay bike rent',
        dueDate: DateTime(2026, 12, 1),
        priority: TaskPriority.high,
      ),
      Task(id: 'invoice', title: 'Submit weekly invoice', dueDate: DateTime(2026, 12, 2)),
      Task(
        id: 'tax',
        title: 'File GST return',
        dueDate: DateTime(2026, 12, 20),
        priority: TaskPriority.low,
        isCompleted: true,
      ),
    ]);

  testWidgets('lists tasks under date sections in due-date order', (tester) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    expect(find.text('Later'), findsOneWidget);
    final rentY = tester.getTopLeft(find.text('Pay bike rent')).dy;
    final invoiceY = tester.getTopLeft(find.text('Submit weekly invoice')).dy;
    final taxY = tester.getTopLeft(find.text('File GST return')).dy;
    expect(rentY < invoiceY && invoiceY < taxY, isTrue);
  });

  testWidgets('priority chip filters the list', (tester) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    await tester.tap(find.byKey(const ValueKey('filter-priority-high')));
    await tester.pumpAndSettle();
    expect(find.text('Pay bike rent'), findsOneWidget);
    expect(find.text('Submit weekly invoice'), findsNothing);
  });

  testWidgets('status filter Done shows only completed tasks', (tester) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    await tester.tap(find.byKey(const ValueKey('filter-status-done')));
    await tester.pumpAndSettle();
    expect(find.text('File GST return'), findsOneWidget);
    expect(find.text('Pay bike rent'), findsNothing);
  });

  testWidgets('tapping the circle marks a task complete', (tester) async {
    final repo = seeded();
    await pumpApp(tester, const TaskListScreen(), tasks: repo);
    await tester.tap(find.byKey(const ValueKey('task-check-rent')));
    await tester.pumpAndSettle();
    expect(repo.tasksOf('u1').firstWhere((t) => t.id == 'rent').isCompleted, isTrue);
  });

  testWidgets('search narrows by title', (tester) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    await tester.enterText(find.byKey(const ValueKey('task-search')), 'invoice');
    await tester.pumpAndSettle();
    expect(find.text('Submit weekly invoice'), findsOneWidget);
    expect(find.text('Pay bike rent'), findsNothing);
  });

  testWidgets('delete shows Undo, and Undo restores the task', (tester) async {
    final repo = seeded();
    await pumpApp(tester, const TaskListScreen(), tasks: repo);
    await tester.drag(
      find.byKey(const ValueKey('task-tile-rent')),
      const Offset(-300, 0),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('task-delete-rent')));
    await tester.pumpAndSettle();
    expect(find.text('Pay bike rent'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Pay bike rent'), findsOneWidget);
  });

  testWidgets('no tasks: empty state offers sample tasks', (tester) async {
    final repo = FakeTaskRepository();
    await pumpApp(tester, const TaskListScreen(), tasks: repo);
    expect(find.byKey(const ValueKey('empty-state')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('add-samples')));
    await tester.pumpAndSettle();
    expect(repo.tasksOf('u1'), isNotEmpty);
  });

  testWidgets('filters that match nothing show "No tasks match" with a clear button',
      (tester) async {
    await pumpApp(tester, const TaskListScreen(), tasks: seeded());
    await tester.enterText(find.byKey(const ValueKey('task-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('No tasks match your filters'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('filter-clear')));
    await tester.pumpAndSettle();
    expect(find.text('Pay bike rent'), findsOneWidget);
  });

  testWidgets('sign out from the menu calls the repository', (tester) async {
    final auth = FakeAuthRepository(user: demoUser);
    await pumpApp(tester, const TaskListScreen(), auth: auth, tasks: seeded());
    await tester.tap(find.byKey(const ValueKey('menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('menu-sign-out')));
    await tester.pumpAndSettle();
    expect(auth.calls, contains('signOut'));
  });
}
```

Run → FAIL.

- [x] **Step 2: Implement to the "Home" spec in "Design direction"**

`TaskListScreen` (`ConsumerWidget`): `Scaffold` with `floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat` and a `FloatingActionButton.extended` (key `add-task-fab`, icon `Icons.add_rounded`, label "New task", lime fill, ink text, stadium shape) that calls `TaskEditorSheet.show(context)`. No app bar, no bottom bar.

Body: `SafeArea(bottom: false)` → `Column`:

- **`TodayHeader`** (padding 20, 16, 20, 12):
  - Row: left `Column` with the date label (`DateFormat('EEE d MMM').format(now).toUpperCase()`, `AppText.section`) and the headline (`todaySummary.headline`, `AppText.headline`, colour `highText` when `hasOverdue`, else `ink`, wrapped in `AnimatedSwitcher`). Right: a 44 px avatar circle (surface fill, hairline border, the first letter of the email in body-strong) inside a 48 px `InkResponse`, key `menu-button`, Semantics label "Account", opening `AccountSheet.show(context)`.
  - Under it: the progress bar. `TweenAnimationBuilder<double>` to `summary.progress`, drawn as a 6 px fully rounded track in `hairline` with a lime fill; hidden (zero height) when `summary.dueToday == 0`. Right of it, in `AppText.meta`: "${doneToday} of ${dueToday} done".
  - Search: `TextField` (key `task-search`, hint "Search tasks", prefix `Icons.search_rounded`, suffix clear `IconButton` when non-empty, `textInputAction: search`, `onChanged` → `setQuery`).
- **`FilterBar`**: horizontal `ListView`, height 44, side padding 20, 8 px gaps. Status chips (keys `filter-status-all`, `filter-status-active`, `filter-status-done`) labelled "All", "Active", "Done", each followed by its count from `taskCountsProvider` in a lighter weight. A 1 px × 20 px hairline divider. Priority chips (keys `filter-priority-high`, `filter-priority-medium`, `filter-priority-low`): 8 px colour dot + label + count; tapping the selected one again calls `setPriority(null)`. Selected chip: `ink` fill, `background`-coloured text, no border. Unselected: `surface` fill, hairline border. Built as one small private `_FilterPill` widget (`selected`, `onTap`, `leading`, `label`, `count`), not Material `FilterChip`, so the look is exact. Each pill is a `Semantics(button: true, selected: ...)`.
- **Content** (`Expanded`) from `ref.watch(groupedTasksProvider).when(...)`:
  - `loading`: three skeleton cards (surface blocks at the card size, no shimmer package).
  - `error`: centred failure message + `FilledButton.tonal` "Try again" → `ref.invalidate(tasksStreamProvider)`.
  - `data`, empty, and the user has no tasks at all: `EmptyState` (key `empty-state`): title "Nothing on your plate" (`AppText.title`), body "Add your first task, or load a few samples to look around.", `FilledButton` "Add your first task" → `TaskEditorSheet.show`, `TextButton` "Load sample tasks" (key `add-samples`) → `taskActions.save` for each of `sampleTasks(now, taskActions.newId)`.
  - `data`, empty, but tasks exist: "No tasks match your filters" + `TextButton` "Clear filters" (key `filter-clear`) → `taskFilterProvider.notifier.clear()` and clears the search controller.
  - `data`: `ListView` (padding 20, 4, 20, 120 so the pill never covers the last card). For each section: a header row with the label (`AppText.section`) and the count on the right; the `earlier` section's label reads "Overdue" in `highText` when any of its tasks is unfinished, otherwise "Earlier". Then its `TaskTile`s with 12 px gaps.
- **Write errors:** `ref.listen(taskWriteErrorProvider, (_, failure) { if (failure != null) { show SnackBar(failure.message); ref.read(taskWriteErrorProvider.notifier).clear(); } })`.

**`TaskTile`:** `Slidable` (key `task-tile-<id>`, `groupTag: 'tasks'` under a `SlidableAutoCloseBehavior` so only one row is open):
- `startActionPane` (swipe right): one `CustomSlidableAction` (key `task-complete-<id>`), lime fill, ink `Icons.check_rounded`, toggles completion.
- `endActionPane` (swipe left, `motion: const BehindMotion()`, `extentRatio: 0.24`): one `CustomSlidableAction` (key `task-delete-<id>`) drawn as a 48 px round `high` button with a white bin icon and Semantics label "Delete ${task.title}".
- Child: `AnimatedOpacity` (1.0, or 0.6 when completed) around a surface card (radius 18, hairline border, `clipBehavior: antiAlias`). `InkWell` → `TaskEditorSheet.show(context, task: task)`. `IntrinsicHeight` `Row`: a 4 px rail in the priority colour; 14 px gap; `Expanded` `Column` (padding 14 vertical): title (`AppText.bodyStrong`, one line, ellipsis, `AnimatedDefaultTextStyle` adding line-through + `muted` when completed); description preview if not empty (`AppText.meta`, `muted`, one line); 6 px gap; a `Wrap` meta row: due label + `PriorityChip`. Right: the check button (key `task-check-<id>`): 48 px target holding a 30 px circle, 2 px `ink` border when open, lime fill with an ink tick when completed (`AnimatedContainer` + `AnimatedSwitcher`), `Semantics(checked: task.isCompleted, label: 'Mark ${task.title} complete')`; on tap `HapticFeedback.lightImpact()` then `taskActions.setCompleted(task.id, completed: !task.isCompleted)`.
- Due label rules (a pure top-level function `String dueLabel(Task task, DateTime now)` in `task_tile.dart`, with its own small unit test): due today → "Due today"; tomorrow → "Due tomorrow"; past and not completed → "1 day late" / "N days late" (shown in `highText`); otherwise `DateFormat('EEE d MMM').format(task.dueDate)`.
- Delete flow: capture the task; `HapticFeedback.lightImpact()`; `taskActions.delete(task.id)`; `ScaffoldMessenger.of(context)..clearSnackBars()..showSnackBar(SnackBar(content: Text('"${task.title}" deleted'), action: SnackBarAction(label: 'Undo', onPressed: () => taskActions.save(task))))`. Because ids are created on the client, undo is just a save with the same id.

**`PriorityChip`:** no background pill: an 8 px dot in the priority colour + the label in the matching `*Text` colour (`AppText.meta`).

**`AccountSheet`** (`showModalBottomSheet`): the signed-in email (`AppText.bodyStrong`), a `SwitchListTile` "Dark mode" (key `menu-theme`, → `themeModeProvider.notifier.toggle()`), a `ListTile` "Sign out" (key `menu-sign-out`, `Icons.logout_rounded`). Sign out: `Navigator.of(context).popUntil((r) => r.isFirst)` first, then `authControllerProvider.notifier.signOut()`.

`sample_tasks.dart`: seven gig-work tasks spread over the sections, mixed priorities, one completed, one overdue:
"Collect cash float from hub" (yesterday, high), "Pick up parcel batch from hub" (today, high), "Submit weekly invoice" (today, medium), "Renew bike insurance" (tomorrow, high), "Upload delivery proofs" (tomorrow, low, completed), "Call client about weekend shift" (+3 days, medium), "File quarterly GST return" (+12 days, low).

- [x] **Step 3: Run** `flutter test` → all PASS (about 50 tests). Regenerate the screenshots (light and dark, 390 × 844 and 320 × 568) and look at them: nothing overflows, the headline is the first thing the eye lands on.
- [x] **Step 4: Commit** `feat(tasks): task list with sections, filters, search, complete and undoable delete`

---

### Task 8: Task editor sheet (create and edit)

**Files:**
- Create: `lib/features/tasks/presentation/task_editor_sheet.dart`
- Test: `test/features/tasks/presentation/task_editor_sheet_test.dart`

**Interfaces:**
- Consumes: `Task`, `Task.validateTitle`, `taskActionsProvider`, `clockProvider`
- Produces: `TaskEditorSheet({Task? task})` (null = create) and `static Future<void> TaskEditorSheet.show(BuildContext context, {Task? task})`
- Keys: `form-title`, `form-description`, `form-due-today`, `form-due-tomorrow`, `form-due-pick`, `form-priority-low|medium|high`, `form-completed`, `form-save`, `form-delete`

- [x] **Step 1: Failing widget tests**

```dart
// test/features/tasks/presentation/task_editor_sheet_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/features/tasks/domain/task.dart';
import 'package:task_manager/features/tasks/presentation/task_editor_sheet.dart';

import '../../../fakes/fake_task_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  Future<void> pumpEditor(
    WidgetTester tester,
    FakeTaskRepository repo, {
    Task? task,
  }) =>
      pumpApp(tester, Scaffold(body: TaskEditorSheet(task: task)), tasks: repo);

  testWidgets('create: empty title is rejected, nothing is saved', (tester) async {
    final repo = FakeTaskRepository();
    await pumpEditor(tester, repo);
    await tester.tap(find.byKey(const ValueKey('form-save')));
    await tester.pumpAndSettle();
    expect(find.text('Give the task a title'), findsOneWidget);
    expect(repo.tasksOf('u1'), isEmpty);
  });

  testWidgets('create: title only, due date defaults to today, priority to medium',
      (tester) async {
    final repo = FakeTaskRepository();
    await pumpEditor(tester, repo);
    await tester.enterText(find.byKey(const ValueKey('form-title')), '  Renew insurance ');
    await tester.tap(find.byKey(const ValueKey('form-save')));
    await tester.pumpAndSettle();
    final saved = repo.tasksOf('u1').single;
    expect(saved.title, 'Renew insurance');
    expect(saved.dueDate, DateTime(2026, 12, 1));
    expect(saved.priority, TaskPriority.medium);
    expect(saved.isCompleted, isFalse);
  });

  testWidgets('create: Tomorrow chip, High priority and description are saved',
      (tester) async {
    final repo = FakeTaskRepository();
    await pumpEditor(tester, repo);
    await tester.enterText(find.byKey(const ValueKey('form-title')), 'Service the scooter');
    await tester.enterText(find.byKey(const ValueKey('form-description')), 'Oil + brakes');
    await tester.tap(find.byKey(const ValueKey('form-due-tomorrow')));
    await tester.tap(find.byKey(const ValueKey('form-priority-high')));
    await tester.tap(find.byKey(const ValueKey('form-save')));
    await tester.pumpAndSettle();
    final saved = repo.tasksOf('u1').single;
    expect(saved.dueDate, DateTime(2026, 12, 2));
    expect(saved.priority, TaskPriority.high);
    expect(saved.description, 'Oil + brakes');
  });

  testWidgets('edit: fields are pre-filled and saving keeps the id', (tester) async {
    final existing = Task(
      id: 'rent',
      title: 'Pay bike rent',
      description: 'UPI',
      dueDate: DateTime(2026, 12, 5),
      priority: TaskPriority.low,
    );
    final repo = FakeTaskRepository()..seed('u1', [existing]);
    await pumpEditor(tester, repo, task: existing);
    expect(find.text('Pay bike rent'), findsOneWidget);
    expect(find.text('Edit task'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('form-title')), 'Pay scooter rent');
    await tester.tap(find.byKey(const ValueKey('form-completed')));
    await tester.tap(find.byKey(const ValueKey('form-save')));
    await tester.pumpAndSettle();
    final saved = repo.tasksOf('u1').single;
    expect(saved.id, 'rent');
    expect(saved.title, 'Pay scooter rent');
    expect(saved.isCompleted, isTrue);
    expect(saved.dueDate, DateTime(2026, 12, 5));
  });

  testWidgets('edit: delete removes the task', (tester) async {
    final existing = Task(id: 'rent', title: 'Pay bike rent', dueDate: DateTime(2026, 12, 5));
    final repo = FakeTaskRepository()..seed('u1', [existing]);
    await pumpEditor(tester, repo, task: existing);
    await tester.tap(find.byKey(const ValueKey('form-delete')));
    await tester.pumpAndSettle();
    expect(repo.tasksOf('u1'), isEmpty);
  });
}
```

Run → FAIL.

- [x] **Step 2: Implement to the "Editor" spec in "Design direction"**

`TaskEditorSheet` (`ConsumerStatefulWidget`). State: title + description controllers, `late DateTime _due`, `late TaskPriority _priority`, `late bool _completed`, `GlobalKey<FormState>`. `initState`: from `widget.task` or defaults (`_due = Task.dateOnly(ref.read(clockProvider)())`, medium, not completed).

```dart
static Future<void> show(BuildContext context, {Task? task}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        // Lifts the sheet above the keyboard.
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: TaskEditorSheet(task: task),
      ),
    );
```

Layout: `SingleChildScrollView(padding: 20, 0, 20, 20)` → `Form` → `Column(mainAxisSize: min, crossAxisAlignment: start)`:
- Header row: "New task" / "Edit task" (`AppText.title`); in edit mode, on the right, an `IconButton` (key `form-delete`, `Icons.delete_outline_rounded`, `highText` colour, Semantics label "Delete task").
- Title `TextFormField` (key `form-title`, hint "What needs doing?", `AppText.title` sized text, no border, `autofocus` only when creating, `maxLength: Task.maxTitleLength` with the counter hidden, `textCapitalization: sentences`, `validator: Task.validateTitle`, `textInputAction: next`).
- Description `TextFormField` (key `form-description`, hint "Add details", `minLines: 1`, `maxLines: 4`, `maxLength: Task.maxDescriptionLength` with the counter hidden).
- Section label "DUE". A `Wrap` of pills in the same style as the home filter pills: "Today" (key `form-due-today`), "Tomorrow" (key `form-due-tomorrow`), and a third pill (key `form-due-pick`) that reads "Pick date" with a calendar icon, or the chosen date (`DateFormat('EEE d MMM').format(_due)`) and is selected when `_due` is neither today nor tomorrow. It opens `showDatePicker(firstDate: DateTime(2020), lastDate: DateTime(2100), initialDate: _due)`; the result is stored with `Task.dateOnly`. Past dates are allowed (a worker may log something already late).
- Section label "PRIORITY". Three pills (keys `form-priority-low|medium|high`), each with its colour dot.
- Edit mode only: `SwitchListTile` "Completed" (key `form-completed`, zero content padding).
- Full-width `FilledButton` (key `form-save`, "Add task" / "Save changes").

```dart
void _save() {
  if (!_formKey.currentState!.validate()) return;
  final actions = ref.read(taskActionsProvider);
  actions.save(
    Task(
      id: widget.task?.id ?? actions.newId(),
      title: _title.text.trim(),
      description: _description.text.trim(),
      dueDate: _due,
      priority: _priority,
      isCompleted: _completed,
    ),
  );
  // Not awaited: works offline, the list updates from the local cache.
  Navigator.of(context).maybePop();
}

void _delete() {
  final task = widget.task!;
  final actions = ref.read(taskActionsProvider);
  final messenger = ScaffoldMessenger.of(context);
  actions.delete(task.id);
  Navigator.of(context).maybePop();
  messenger
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text('"${task.title}" deleted'),
        action: SnackBarAction(label: 'Undo', onPressed: () => actions.save(task)),
      ),
    );
}
```

Replace the Task 7 stand-in `TaskEditorSheet.show` with this one.

- [x] **Step 3: Run** `flutter test` → all PASS (about 56 tests). Regenerate the screenshots including the open editor (create and edit) in light and dark. If a browser tool and a Firebase project are available: create, edit, complete, delete + undo in Chrome, reload and confirm the data is still there, and confirm the Firestore document shape matches Global Constraints.
- [x] **Step 4: Commit** `feat(tasks): bottom-sheet task editor with one-tap due and priority chips`

---

### Task 9: Polish pass

**Files:**
- Modify: theme, widgets as needed; `pubspec.yaml` (launcher icons); `web/index.html`, `web/manifest.json`
- Create: `assets/icon/icon.png` (1024 px brand mark render), `docs/architecture.md`

**Interfaces:** none new.

Work through the checklist; each item is verified in Chrome before ticking.

- [x] **Step 1: Design QA.** Regenerate every screenshot (onboarding, auth log-in, auth sign-up with an error, home with sample tasks, home empty, home all clear, home with a filter, editor create, editor edit, account sheet) in light and dark. Go through the six principles and the screen specs in "Design direction" one by one and fix what falls short: weak hierarchy, uneven spacing (off the 4-pt grid), text below the minimum sizes, lime used as text, anything clipped or crowded. Then a taste pass: if a screen still looks like a default Material template, it is not done. Repeat until two passes in a row find nothing.
- [x] **Step 2: Dark mode.** Toggle from the menu: every screen readable, no hard-coded white or black left (search `Colors.white` / `Colors.black` in `lib/features`).
- [x] **Step 3: Responsive.** 320 × 568 (small phone), 390 × 844, 768 × 1024 (tablet, app stays a centred 480 px column), keyboard open on the form and auth screens (content scrolls, button reachable), text scale 1.3 (no overflow stripes).
- [x] **Step 4: Accessibility.** Tap targets ≥ 48 px, `Semantics` labels on icon-only buttons (menu, delete, check, password visibility, onboarding arrow), contrast of chip text ≥ 4.5:1.
- [x] **Step 5: Motion, small and cheap.** `AnimatedSwitcher` on the auth title, strike-through on completion via `AnimatedDefaultTextStyle`, default page transitions. No animation packages.
- [x] *(handed to Ansh, see docs/PROGRESS.md)* **Step 6: Offline check.** Chrome DevTools → Network → Offline: add a task (appears at once), edit it, go back online, confirm it reaches the Firebase console. Reload while offline: cached tasks still show.
- [x] *(handed to Ansh, see docs/PROGRESS.md)* **Step 7: Auth edge cases against real Firebase.** Wrong password, unknown email, existing email on sign-up, 5-character password, password reset email arrives, sign out then sign in as a second account and confirm the first account's tasks are not visible.
- [x] *(handed to Ansh, see docs/PROGRESS.md)* **Step 8: Rules check from a second account.** In the Firebase console Rules Playground: authenticated as uid B, `get /users/A/tasks/x` → denied; unauthenticated read → denied; create with `priority: 'urgent'` → denied.
- [x] **Step 9: App icon and names.**

```yaml
# pubspec.yaml
flutter_launcher_icons:
  android: true
  ios: true
  web: { generate: true }
  image_path: assets/icon/icon.png
  adaptive_icon_background: "#14151A"
  adaptive_icon_foreground: assets/icon/icon.png
```

Run `dart run flutter_launcher_icons`. The icon is the lime brand mark on ink. Set the web title and manifest name to "Gig Tasks", the manifest background to ink and the theme colour to ink.
- [x] **Step 10: `docs/architecture.md`.** One page: the layer diagram (ASCII), the data flow "tap → TaskActions → TaskRepository → Firestore → snapshots → tasksStreamProvider → filter use case → UI", and the rule "domain imports nothing".
- [x] **Step 11:** `dart format lib test && flutter analyze && flutter test`, then commit `polish: dark mode, responsive fixes, accessibility, app icon, architecture doc`.

---

### Task 10: Ship

**Files:**
- Create: `README.md`, `docs/screenshots/*.png`
- No app code changes unless the device check finds a bug

- [ ] **Step 1 🧑: Approve the public repo.** Then:

```bash
gh repo create anshhoff/gig-tasks-flutter --public --source=. --remote=origin --push
```

Check the Actions tab: the `test` job is green.

- [ ] **Step 2: Live web demo**

```bash
flutter build web --release
firebase deploy --only hosting --project <project id>
```

Open the printed `https://<project id>.web.app` in a private window, register, add a task.

- [ ] **Step 3: Demo account.** Register a demo user in the deployed app and load the sample tasks. Its credentials go in the README only.

- [ ] **Step 4: APK from CI**

```bash
git tag v1.0.0 && git push origin v1.0.0
```

Wait for the `apk` job; the release page now has `app-release.apk`.

- [ ] **Step 5 🧑: One real launch of the APK.** Install it on an Android phone (yours or a friend's): register, add, edit, complete, delete + undo, airplane mode add, sign out. If no Android phone is available, upload the APK to Appetize.io (free tier, runs in the browser) and do the same pass there. Any bug found here is fixed, re-tagged `v1.0.1`, and re-checked.

- [ ] **Step 6 🧑: Record the walkthrough (60 to 90 seconds).** Phone screen recording or Chrome at phone size, no voice needed. Shot list: onboarding → sign up → wrong-password error on log in → add two tasks → filter by High → filter by Done → mark complete → swipe delete → Undo → edit → dark mode → offline add → sign out. Upload as an unlisted video or attach to the GitHub release.

- [ ] **Step 7: Screenshots.** Six images at 390 × 844 from Chrome into `docs/screenshots/`: onboarding, log in, task list, filters active, task form, dark mode.

- [ ] **Step 8: README.** Sections, in this order:
  1. Title, one-line description, CI badge.
  2. **Try it in 10 seconds:** live demo link, APK link, video link, demo login.
  3. Screenshot strip.
  4. **What it does:** the brief's requirements as a ticked checklist (R1–R12), then "Beyond the brief": offline support, security rules, undo delete, search, dark mode, onboarding, password reset, CI.
  5. **Design notes:** who the app is for, the six principles in one line each, and the "What changed from the reference, and why" table. Three sentences, one table: it shows the UI changes were deliberate.
  6. **Architecture:** the folder tree, the three-layer rule, the data-flow line, link to `docs/architecture.md`.
  7. **Decisions and trade-offs:** Riverpod over BLoC (less boilerplate; providers double as DI, so fakes replace Firebase in tests); filter on the client (per-user lists are small; server-side filters would need a composite index per combination and a new query per chip tap); writes not awaited (offline-first); no code generation (readability); no social login (out of scope); `firebase_options.dart` committed (client ids are public by design, rules protect data).
  8. **Testing:** how to run, what is covered (domain logic, mappers, controllers, widget flows), test count.
  9. **Run it yourself:** `flutter pub get`, `flutterfire configure` with your own project, `firebase deploy --only firestore:rules`, `flutter run`.
  10. **What I would do next:** calendar view, due-date reminders, emulator-based rules tests, golden tests, iOS device pass.
  11. Honest platform note: "Tested on Android (<device>) and web. iOS builds from the same code and is configured, but was not run on a device."

- [ ] **Step 9: Final gate.** Fresh clone into a temp folder → `flutter pub get && flutter analyze && flutter test` green. Open the README on github.com and click every link.

- [ ] **Step 10 🧑: Send with Reply All** from your own Gmail, in the original thread (it goes to the sender and the two people in the To line). Draft:

> Hi team,
>
> Here is my submission for the Flutter Developer Intern assignment.
>
> - Live demo (opens in the browser, nothing to install): <hosting link>
> - Android APK: <release link>
> - Source code: <repo link>
> - 90-second walkthrough: <video link>
>
> A demo login is in the README, or you can register a new account.
>
> It covers everything in the brief: Firebase email/password sign-up and log-in with clear error messages, create / edit / delete / complete tasks stored in Cloud Firestore, filters by priority and status, and a list sorted by due date. It is built with clean architecture (domain, data, presentation) and Riverpod. You said the UI could be changed, so I redesigned it for one-handed use on the move (the README explains each change). I also added offline support, Firestore security rules so each user can only read their own tasks, undo on delete, search, dark mode and <N> automated tests that run in CI.
>
> I am available 11 am to 8 pm IST, Monday to Saturday, and can start immediately.
>
> Thanks,
> Ansh Hardaha

- [ ] **Step 11:** Tick the WhatBytes row in the tracker's "My To-dos" tab.

---

### Task 11: Interview walkthrough (60 minutes, after sending)

An interview follows a good submission, and they will ask about this code. Walk through the repo with Claude until each answer below comes out in your own words, without notes.

- [ ] What are the three layers, and what is each allowed to import?
- [ ] Trace one tap: the check circle on a task → which classes run → how the list updates.
- [ ] Why Riverpod and not BLoC? What would change if they asked for BLoC? (Controllers become Cubits; domain and data stay untouched. That is the point of the layering.)
- [ ] What is a `Provider`, a `StreamProvider`, a `Notifier`, an `AsyncNotifier`? Where is each used here?
- [ ] Why are Firestore writes not awaited? What happens offline? What happens if the server rejects a write?
- [ ] Why filter and sort on the client? When would you move it to the server, and what would that need?
- [ ] Walk through `firestore.rules`. What stops user A reading user B's tasks? What stops a bad `priority` value?
- [ ] How does undo-delete work, and why did client-generated ids make it simple?
- [ ] How are the tests able to run without Firebase?
- [ ] Why did you change the reference UI? Walk through three changes and the reason for each.
- [ ] Why one `AuthScreen` with a mode toggle instead of two routes?
- [ ] Why is `firebase_options.dart` in the repo? Is that a leak?
- [ ] What would you add with one more week?
- [ ] Flutter basics they may probe: `StatelessWidget` vs `StatefulWidget` vs `ConsumerWidget`, `BuildContext`, `const` constructors, keys, `async`/`await` vs `Stream`, hot reload vs hot restart, how you came from Swift/iOS and what maps across.

---

## Stretch (only after Task 10 is sent-ready, in this order)

- **S1 Calendar tab:** week strip with dots on days that have tasks; right bottom-bar icon becomes Calendar. About 90 minutes.
- **S2 Rules tests in CI:** `@firebase/rules-unit-testing` with the Firestore emulator in a third CI job. About 60 minutes.
- **S3 Golden tests** for the task tile in light and dark. About 30 minutes.

## Order of work

1. **Unattended run:** Tasks 0 to 9, in order, one commit per task.
2. **With Ansh:** anything listed under "Needs Ansh" in `docs/PROGRESS.md`, then Task 10 (ship) and Task 11 (walkthrough).

## Self-review

- **Spec coverage:** R1–R13 each map to a task in the table at the top. R11 ("local data storage") is met twice (Firestore offline cache, `shared_preferences`) and is called out in the README.
- **Type consistency:** `TaskRepository` method names (`newTaskId`, `watchTasks`, `saveTask`, `deleteTask`, `setCompleted`) match across Task 4, the fake in Task 5 and `TaskActions`. `TaskActions` methods (`newId`, `save`, `delete`, `setCompleted`) match their uses in Tasks 7 and 8. The editor is `TaskEditorSheet` everywhere (file `task_editor_sheet.dart`). `StatusFilter` values are `all / active / done` everywhere, matching the `filter-status-*` keys.
- **Known deviation from the plan template:** domain, data and state tasks carry full code. UI tasks (6–9) carry the widget tests as the contract plus a precise widget spec, and the widgets are written to the "Design direction" section during execution, because pixel-level layout cannot be verified until the app is running.
- **Version risk:** written against Flutter 3.50 / Riverpod 3 / current FlutterFire, none of it compiled yet (Flutter is not installed on this Mac). Task 1 pins what `flutter pub add` resolves; if an API name differs, fix the call site and keep the interface in this plan.

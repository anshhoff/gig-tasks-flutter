# Gig Tasks

A task manager for gig workers, built in Flutter with Firebase: see what's left today at a glance and add a task in three taps, one-handed.

[![CI](https://github.com/anshhoff/gig-tasks-flutter/actions/workflows/ci.yml/badge.svg)](https://github.com/anshhoff/gig-tasks-flutter/actions/workflows/ci.yml)

## Try it in 10 seconds

| | |
|---|---|
| Live web demo (nothing to install) | https://whatbytes-task-manager-41e48.web.app |
| Android APK | [app-release.apk (v1.0.1)](https://github.com/anshhoff/gig-tasks-flutter/releases/download/v1.0.1/app-release.apk) |
| 90-second walkthrough (Android phone) | [Google Drive video](https://drive.google.com/file/d/182sABo00wZd2stOG_0zOmTUIXrSNC9BN/view?usp=sharing) |

Create an account with any email and a password of 6+ characters, then tap **Load sample tasks** to see a full list.

## Screenshots

<p>
<img src="docs/screenshots/onboarding-light.png" width="150" alt="Onboarding">
<img src="docs/screenshots/auth-login-light.png" width="150" alt="Log in">
<img src="docs/screenshots/home-samples-light.png" width="150" alt="Task list">
<img src="docs/screenshots/home-filter-high-light.png" width="150" alt="Filtered by High priority">
<img src="docs/screenshots/editor-create-light.png" width="150" alt="New task sheet">
<img src="docs/screenshots/home-samples-dark.png" width="150" alt="Dark mode">
</p>

## What it does

The brief, point by point:

- [x] Register and log in with Firebase Authentication (email and password)
- [x] Clear error messages for invalid credentials ("Email or password is incorrect.", email already in use, weak password)
- [x] Create, edit, delete and view tasks
- [x] Each task has a title, description, due date and priority (low, medium, high)
- [x] Tasks stored in Cloud Firestore, per user
- [x] Mark tasks complete or incomplete
- [x] Filter by priority and by status (all, active, done)
- [x] List sorted by due date, earliest first, grouped into Overdue / Today / Tomorrow / This week / Later
- [x] Responsive Material UI for Android and iOS (also runs on the web)
- [x] Clean architecture (domain, data, presentation) with Riverpod
- [x] Local data storage: Firestore's offline cache for tasks, `shared_preferences` for onboarding and theme
- [x] Reference UI redesigned (the brief allowed changing anything in the UI; see Design notes)

Beyond the brief: offline support (add or edit in airplane mode, it syncs when you are back online), Firestore security rules so each user can only read and write their own tasks, undo after delete, search, dark mode, onboarding, password reset, and CI that runs the tests and builds the APK.

## Design notes

The app is for someone doing deliveries or field work: one hand free, outdoors, in a hurry. So the home screen answers "what is left today?" first, every main action is in thumb reach at the bottom, and text stays large and high-contrast. Hi-vis lime (a safety-vest colour) is the single accent, and dark mode is a full theme for night shifts.

| Reference | This app | Why |
|---|---|---|
| Purple header with blobs, "My tasks" | Plain top block with "3 left today" and a progress bar | The first thing a worker needs is the count, not a title |
| Check circle on the left, small text | Check circle on the right edge, 16 px text | Right-thumb reach; readable in sunlight |
| Tag chips | Priority rail + priority label | The brief has priority, not tags; never colour alone |
| Bottom bar with list / calendar icons | One "New task" pill | One destination does not need a nav bar |
| Full-page forms | Bottom-sheet editor with one-tap chips | Three-tap capture |
| Social-login buttons | Removed | Not in the brief; no buttons that do nothing |
| Decorative onboarding | One screen that says what the app does | Sets expectations in five seconds |
| No filters shown | Always-visible filter chips with counts | Filtering is a core requirement |
| Light only | Light + true dark | Night shifts, battery |

## Architecture

```
lib/
  core/            shared: AppFailure, theme, prefs, clock, common widgets
  features/
    auth/          domain / data / presentation
    onboarding/    presentation
    tasks/         domain (+ usecases) / data / presentation (+ widgets)
```

- **domain** holds entities (`Task`, `AppUser`), repository interfaces and pure use cases (`applyTaskFilter`, `groupTasksByDue`). It imports nothing: no Flutter, no Firebase, no Riverpod.
- **data** implements those interfaces with Firebase (`FirestoreTaskRepository`, `FirebaseAuthRepository`) and turns Firebase errors into `AppFailure`.
- **presentation** is widgets plus Riverpod providers and controllers. Only the two `*_providers.dart` files import Firebase, to build the data layer.

Data flow for ticking a task: check circle → `TaskActions.setCompleted` → `TaskRepository` → Firestore (local cache updates at once) → `snapshots()` → `tasksStreamProvider` → `applyTaskFilter` / `groupTasksByDue` → the list rebuilds. More detail in [docs/architecture.md](docs/architecture.md).

## Decisions and trade-offs

- **Riverpod over BLoC:** less boilerplate, and providers double as dependency injection, so tests swap Firebase for in-memory fakes.
- **Filter and sort on the client:** one user's task list is small. Server-side filters would need a composite index per combination and a new query per chip tap.
- **Writes are not awaited by the UI:** Firestore only completes a write on server acknowledgement, so awaiting would freeze the app offline. The UI closes at once and the snapshot listener shows the local write.
- **No code generation:** no `build_runner` or `freezed`, so every line is plain Dart.
- **No social login:** not in the brief.
- **`firebase_options.dart` is committed:** Firebase client ids are public by design. The security rules protect the data.

## Testing

```
flutter test
```

59 tests: domain logic (filtering, sorting, date grouping), mappers, auth error mapping, controllers with fake repositories, and widget flows (onboarding, auth gate, task list, editor). They run without Firebase. CI runs format, analyze and tests on every push, and builds the release APK on every `v*` tag.

## Run it yourself

```
flutter pub get
flutterfire configure            # point it at your own Firebase project
firebase deploy --only firestore:rules
flutter run
```

Enable Email/Password sign-in in your Firebase console first.

## What I would do next

- Calendar view with a week strip
- Due-date reminders (local notifications)
- Security-rules tests against the Firestore emulator in CI
- Golden tests for the task card in light and dark
- A pass on a real iOS device

Tested on an Android phone and in Chrome. iOS builds from the same code and is configured, but has not been run on a device.

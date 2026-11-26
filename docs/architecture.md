# Architecture

Feature-first clean architecture with Riverpod. Each feature (`auth`, `tasks`) has three layers, and dependencies only point inwards.

```
 lib/features/<feature>/

 ┌──────────────────────────── presentation ────────────────────────────┐
 │ Widgets (screens, sheets, tiles)                                     │
 │ Riverpod providers + controllers (AuthController, TaskActions, ...)  │
 │ *_providers.dart = composition root: the ONLY presentation files     │
 │ that import Firebase, to build the data-layer implementations.       │
 └───────────────┬──────────────────────────────────────┬───────────────┘
                 │ depends on                           │ builds
                 ▼                                      ▼
 ┌────────────── domain ──────────────┐   ┌──────────────── data ────────────────┐
 │ Entities: Task, AppUser            │◄──│ FirestoreTaskRepository              │
 │ Interfaces: TaskRepository,        │   │ FirebaseAuthRepository               │
 │             AuthRepository         │   │ TaskMapper, mapAuthError             │
 │ Use cases: applyTaskFilter,        │   │ (implements the domain interfaces,   │
 │   groupTasksByDue, summarizeToday  │   │  turns Firebase errors into          │
 │ Imports NOTHING: no Flutter,       │   │  AppFailure)                         │
 │ no Firebase, no Riverpod.          │   └──────────────────────────────────────┘
 └────────────────────────────────────┘
```

`lib/core/` holds what features share: `AppFailure`, the theme (`AppPalette`, `AppTheme`, `AppText`), `AppPrefs` (shared_preferences), the injectable clock, `PhoneFrame`, `BrandMark`.

## Data flow: ticking a task

```
tap check circle
  → TaskActions.setCompleted(id)                 presentation (fire and forget)
  → TaskRepository.setCompleted(uid, id)         domain interface
  → FirestoreTaskRepository → Firestore          data; local cache updated at once
  → snapshots() emits the new list               works offline, syncs later
  → tasksStreamProvider                          StreamProvider<List<Task>>
  → visibleTasksProvider = applyTaskFilter(...)  domain use case (filter + sort)
  → groupedTasksProvider = groupTasksByDue(...)  domain use case (date sections)
  → TaskListScreen rebuilds
```

Writes are never awaited by the UI. Firestore applies a write to its local cache straight away and the snapshot listener shows it, even offline. The returned Future only completes when the server confirms, so a rejected write arrives later through `taskWriteErrorProvider` and shows as a snackbar.

## Rules

- **domain imports nothing.** Entities and use cases are plain Dart and are unit tested without Flutter.
- **presentation never imports Firebase**, except the two composition-root files `auth_providers.dart` and `task_providers.dart`.
- **Riverpod is the dependency-injection container.** Tests override `authRepositoryProvider`, `taskRepositoryProvider` and `clockProvider` with in-memory fakes and a fixed clock, so the whole UI runs in widget tests without Firebase.
- **Every error that reaches the UI is an `AppFailure`** with a message that is safe to show.

## Storage

- Cloud Firestore at `users/{uid}/tasks/{taskId}`: `title`, `description`, `dueDate` (local midnight), `priority` (`low | medium | high`), `isCompleted`, `updatedAt` (server time). Offline persistence is on.
- `firestore.rules` lets each user read and write only their own tasks and checks the shape of every write.
- `shared_preferences` keeps device settings: onboarding seen, theme mode.

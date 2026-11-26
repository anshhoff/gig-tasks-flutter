# Assignment brief: Flutter task manager for gig workers

Requirements copied from the assignment email (no names or addresses).

| # | Requirement | Where it is met |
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
| R12 | Reference screens attached, "feel free to change anything in the UI" | Same flow, redesigned look |
| R13 | Submit with Reply All | Task 10 |

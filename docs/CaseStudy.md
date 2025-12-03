# Study Planner — Case Study

**Title:** Study Planner (Personal Study Planner)

**Author:** Project: WT Case Study — Study Planner

**Date:** 2025-12-03

---

## Abstract / Executive Summary

This case study documents the design, implementation, and deployment of "Study Planner", a minimal Flutter application that helps users manage study subjects, topics, and tasks. The project demonstrates state management with Provider, local persistence using Hive, and platform-conditional notifications using a notification service abstraction. The deliverable includes a web build suitable for static hosting.

## Introduction & Problem Statement

Students and self-learners often need a lightweight tool to manage study tasks, set reminders, and track progress. The Study Planner app is a compact solution focused on straightforward task entry, due dates, completion tracking, and reminder notifications.

## Objectives

- Provide a simple, usable UI to add and complete study tasks.
- Persist tasks locally using a lightweight database (Hive).
- Schedule reminders with platform-conditional notifications.
- Support web deployment (static `build/web`) while keeping native notifications safely abstracted.
- Deliver clear documentation and a reproducible build/deploy workflow.

## Technology Stack

- Flutter (Dart)
- Provider (state management)
- Hive + hive_flutter (local storage)
- flutter_local_notifications (native notifications — used on non-web)
- timezone (for zoned scheduling)
- Web build: static `build/web` folder (hostable on Firebase/Netlify/GitHub Pages)

## System Design / Architecture

- `main.dart` — app entrypoint; initializes Hive and timezone and registers adapters.
- `models/task_model.dart` — Hive model for `Task` and generated adapter.
- `providers/study_provider.dart` — ChangeNotifier that manages tasks and delegates notification scheduling to `notificationService`.
- `services/notification_service.dart` (conditional export) — chooses a web no-op or IO implementation.
- `screens/home_screen.dart` — main UI to view, add, and complete tasks.

High-level flow:

1. App starts; Hive box `tasks` is opened and adapters registered.
2. `StudyProvider` reads tasks and exposes `tasks` and `progress` to UI.
3. When tasks are added with a due date, `StudyProvider` calls `notificationService.schedule(...)` (no-op on web).
4. The `notification_service` abstraction ensures web builds don't import native-only plugins.

## Data Model

Task (fields):
- `subject` (String)
- `description` (String)
- `dueDate` (DateTime?)
- `isDone` (bool)

The model is stored as a Hive type with a generated adapter (`lib/models/task_model.g.dart`).

## Implementation Details

Key files and responsibilities:

- `lib/main.dart`
  - Initialize Hive: `await Hive.initFlutter()` and open box `tasks`.
  - Register the `TaskAdapter()`.
  - Initialize timezone data used for scheduling.

- `lib/models/task_model.dart` + `task_model.g.dart`
  - Annotated Hive model with fields and generated adapter.

- `lib/providers/study_provider.dart`
  - Holds a `Box<Task>` reference and exposes `List<Task> get tasks` and `double get progress`.
  - `addTask`, `toggleTaskAt`, `removeTaskAt` operations update Hive and call `notifyListeners()`.
  - `_scheduleNotificationIfNeeded` calls `notificationService.schedule(...)` unless `kIsWeb`.

- `lib/services/notification_service.dart`
  - Conditional export to either `notification_service_io.dart` (native) or `notification_service_web.dart` (no-op) using Dart conditional import/export.

Notes about notifications:
- Native notifications use `flutter_local_notifications` and `timezone` to schedule zoned notifications.
- Web builds use a no-op implementation to avoid compile-time errors and to keep the web artifact independent of native plugins.

## Running & Deployment

Development (hot reload in Chrome):

```powershell
cd C:\wtcasestudy
flutter pub get
flutter run -d chrome
```

Production web build (static files in `build/web`):

```powershell
cd C:\wtcasestudy
flutter pub get
flutter build web --release
```

Serve the built site locally (example using Python 3):

```powershell
cd C:\wtcasestudy
python -m http.server 8000 --directory build\web
Start-Process "http://localhost:8000"
```

Hosting suggestions:
- Firebase Hosting (simple `firebase init` + `firebase deploy`).
- Netlify / Vercel: connect repo or drag-and-drop `build/web` folder.

## Testing & Verification

- Manual test steps:
  1. Run app in Chrome using `flutter run -d chrome`.
  2. Add a task with title/subject, optional description, and a due date in the near future.
  3. Verify the task appears in the list and progress updates when marked done.
  4. Build release and serve statically; verify UI loads and persistence works across reloads.

- Notes about notifications: native scheduled notifications will only appear on Android/iOS when running on a device/emulator with notification permissions; web will not show platform notifications via this app (no-op).

## Limitations & Security

- The web build does not include push notifications — implementing web push requires a different architecture (service workers, push subscriptions, server keys).
- The app stores data locally using Hive; no remote sync or authentication is included.

## Future Work

- Add edit/delete UI for tasks (delete is present in provider but UI may be enhanced).
- Add optional cloud sync (Firebase Firestore or similar) with user accounts.
- Add advanced scheduling options and repeat rules.

## Appendix

Repository: https://github.com/pujareddy2/Studyplanner

Important paths:
- `lib/main.dart`
- `lib/models/task_model.dart`
- `lib/providers/study_provider.dart`
- `lib/screens/home_screen.dart`
- `lib/services/notification_service*.dart`

Commands used during development:

```powershell
flutter pub get
flutter analyze
flutter run -d chrome
flutter build web --release
```

Android manifest note:
- A sample `AndroidManifest.xml` with `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED` was provided; when integrating into an existing app, merge permissions carefully.

---

If you want, I can now:
- Convert this report to PDF and add it to the repo.
- Add screenshots captured from the running app into `docs/images/` and reference them in this document.
- Add a GitHub Actions workflow that builds `build/web` and deploys to GitHub Pages or Netlify.

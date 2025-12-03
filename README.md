# Study Planner (WT Case Study)

A minimal Flutter app to manage study subjects, topics and daily tasks. Demonstrates Provider state management, Hive local storage, and local notifications.

## Files added
- `pubspec.yaml` — dependencies and metadata
- `lib/main.dart` — app entry, Hive and timezone initialization
- `lib/models/task_model.dart` — `Task` model and manual `TypeAdapter`
- `lib/providers/study_provider.dart` — state management + notification scheduling
- `lib/screens/home_screen.dart` — main UI to view/add tasks and progress

## Prerequisites
- Install Flutter SDK: https://flutter.dev
- Android Studio or VS Code with Flutter extension
- An Android emulator or iOS simulator / physical device

## Web / Hosting Prerequisites
- A modern browser (Chrome recommended) for `flutter run -d chrome`.
- Optional: Python 3, Node.js (npx), or Dart SDK to serve static files locally.

## Setup & Run (PowerShell)
1. Open a PowerShell terminal in the project folder (`C:\wtcasestudy`).

Development (hot reload, quick testing in Chrome):
```powershell
cd C:\wtcasestudy
flutter pub get
flutter run -d chrome
```

Build a production web release (outputs `build/web`):
```powershell
cd C:\wtcasestudy
flutter pub get
flutter build web --release
```

Serve the release build locally (pick one):
- Using Python 3 (built-in simple HTTP server):
```powershell
cd C:\wtcasestudy
python -m http.server 8000 --directory build\web
Start-Process "http://localhost:8000"
```
- Using Node.js `serve` (no install required via npx):
```powershell
cd C:\wtcasestudy
npx serve build/web
```
- Using Dart's `dhttpd` (if you have Dart SDK):
```powershell
dart pub global activate dhttpd
dhttpd --path build\web --port 8000
Start-Process "http://localhost:8000"
```

Open the URL printed by the server (or `http://localhost:8000`) in your browser to view the release build.

If you see issues with notifications on Android, ensure you have set the proper Android manifest permissions and that the app icon exists (`@mipmap/ic_launcher`).

### Android notification permissions

The project includes a sample `AndroidManifest.xml` under `android/app/src/main/` with these permissions:

- `POST_NOTIFICATIONS` — required on Android 13+ to show notifications
- `RECEIVE_BOOT_COMPLETED` — optional; useful if you plan to reschedule alarms after reboot

If your Flutter project already had a manifest, merge the `<uses-permission>` lines into your existing AndroidManifest.xml (do not keep duplicate `<manifest>` tags).

You may also need to allow the runtime notification permission on the device/emulator. The app requests permissions at startup (handled in `StudyProvider`).

## Notes
- This project uses a manual Hive `TypeAdapter` (`TaskAdapter`) so you don't need `build_runner` or `hive_generator`. If you prefer using annotations, add `hive_generator` and `build_runner` to `dev_dependencies` and generate adapters.
- For precise scheduled notifications (zonedSchedule) we included the `timezone` package and initialized timezones in `main.dart`.

## Deploying the Web Build
- Firebase Hosting (recommended for simple deployments):
	1. Install Firebase CLI: `npm install -g firebase-tools`.
	2. `firebase login` and then `firebase init` (choose Hosting and specify `build/web` as the public folder).
	3. `firebase deploy` to publish.
- Netlify / Vercel / GitHub Pages: Drag-and-drop the contents of `build/web` to Netlify's deploy page, or connect your repo and set the build command `flutter build web --release` and publish the `build/web` folder.

## Tips
- Use `flutter run -d chrome` for fast iteration (hot reload).
- Use `flutter build web --release` to create production-optimized assets that you can host on any static hosting provider.
- If icons/fonts appear missing on the web, ensure `uses-material-design: true` is present in `pubspec.yaml` and that the `cupertino_icons` dependency is intact.

## Next improvements (suggested)
- Add edit/delete operations for tasks.
- Add subject/topic screens and filtering.
- Add persistence of app settings.
- Improve Android/iOS notification configuration (manifest and plist).

If you want, I can:
- Add Android manifest changes for notification permissions.
- Add sample screenshots and a simple test.
- Convert `Task` to annotated Hive model and include `build_runner` instructions.

## Case Study Report

- **File:** `docs/CaseStudy.md` — a detailed case-study document added to the repository. It follows the template you provided and describes architecture, implementation, build/deploy steps, limitations, and next steps.

# Smart Campus — University Announcements (Member 2)

A standalone Flutter module displaying and managing real-time university announcements using **Firebase Realtime Database**.

## Requirements
- Flutter stable with Dart 3.3 or newer.
- Python 3 for the platform scaffolding script (`setup.py`).
- Chrome (web), Android emulator/device, or iOS simulator/device (macOS).
- Either a Firebase project with Realtime Database enabled (cloud), or the Firebase Realtime Database Emulator for local offline testing.

## Run independently
Open a terminal in `smart_campus_member2`:

```sh
python setup.py
flutter analyze
flutter test
```

### Option A — Connect to your Firebase Console project
1. In [Firebase Console](https://console.firebase.google.com/), create or open your team's project and enable **Build → Realtime Database**.
2. Update `lib/firebase_options.dart` (or run `flutterfire configure` inside `smart_campus_member2`).
3. Run:
```sh
flutter run -d chrome
```

### Option B — Run locally against Firebase Realtime Database Emulator
1. Start the local Firebase RTDB emulator (`127.0.0.1:9000`, Emulator UI at `http://127.0.0.1:4000/database`).
2. Run:
```sh
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATOR=true
```

## Realtime Database Schema
```json
{
  "announcements": {
    "-OKx...": {
      "title": "Midterm Schedule Published",
      "body": "Check the department portal for room assignments.",
      "timestamp": 1733076000000
    }
  }
}
```
Items are queried with `orderByChild('timestamp')` and sorted **newest first** in the app.

## Project structure
```
lib/
  main.dart                             # Standalone demonstration entry point
  firebase_options.dart                 # Firebase project & emulator options
  models/announcement_model.dart        # Typed Announcement model & parser
  services/announcement_service.dart    # Realtime Database stream & CRUD service
  screens/announcements_screen.dart     # Live StreamBuilder UI, states, actions
  widgets/announcement_card.dart        # Accessible announcement card widget
  widgets/announcement_form_dialog.dart # Publish / Edit modal form dialog
test/announcements_test.dart            # Unit and mocked widget tests
setup.py                                # Generates ignored local platform folders
REPORT_SECTION.md                       # Member 2 report contribution
DEMO_CHECKLIST.md                       # Manual demonstration and verification
```

## Integrate into the team project
1. Copy `lib/models/announcement_model.dart`, `lib/services/announcement_service.dart`, `lib/screens/announcements_screen.dart`, and `lib/widgets/` into the equivalent directories in the team Flutter app.
2. Ensure `firebase_core` and `firebase_database` are added to `pubspec.yaml` and `Firebase.initializeApp(...)` runs before `runApp(...)`.
3. Use `const AnnouncementsScreen()` as the Announcements route/tab destination. The screen inherits the host application's Material 3 theme.

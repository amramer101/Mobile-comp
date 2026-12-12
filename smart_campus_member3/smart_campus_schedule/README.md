# Smart Campus - Offline Schedule and Settings

This module covers two requirements of the Smart Campus app:

- **Offline class schedule** stored locally with Hive (add, edit, delete). It works fully in Airplane Mode.
- **App setting** (light/dark theme) stored with SharedPreferences and restored on restart.

## Structure

```
lib/
  main.dart
  features/
    schedule/
      models/class_session.dart
      data/schedule_repository.dart
      screens/schedule_screen.dart
    settings/settings_service.dart
```

## Run

```bash
flutter create .
flutter pub get
flutter run
```

`flutter create .` generates the platform folders (android, ios, web, ...) without touching `lib/` or `pubspec.yaml`.

## Integrating into the main app

In the main `main()`:

```dart
WidgetsFlutterBinding.ensureInitialized();
await ScheduleRepository.init();
await SettingsService.load();
```

Make `MaterialApp` listen to `SettingsService.themeMode`, and add `ScheduleScreen()` to the navigation.

## Why these technologies

- **Hive**: fast, lightweight local NoSQL database that stores whole objects and needs no network. A good fit for a schedule that changes often and must work offline.
- **SharedPreferences**: simple key-value storage, suited to small settings such as the theme mode.

## Testing offline

1. Add a few classes.
2. Turn on Airplane Mode.
3. Restart the app. The classes are still there, and add/edit/delete still work.
4. Switch the theme, restart, and confirm it is restored.

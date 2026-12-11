# Smart Campus

Smart Campus is a Mobile Computing project that brings class schedules, campus announcements, weather information and student profiles into one student application.

## Team and contributions

| Member | Name | Student ID | Main responsibility |
| --- | --- | --- | --- |
| Member 1 | Abdelrahman Mahmoud Mohamed | 23010067 | Account registration, sign-in and student profiles |
| Member 2 | Ahmed Mohammed Yossef | 23010030 | Real-time campus announcements |
| Member 3 | Yossef Hassan Ali | 23010059 | Offline class schedule and saved theme preferences |
| Member 4 | Amr Medhat Fathy Amer | 23010002 | Live weather, external API integration and weather error recovery |
| Member 5 | Sama Ahmed | 23012031 | Home dashboard, shared styling and five-tab navigation |

Abdelrahman Mahmoud Mohamed and Sama Ahmed also share responsibility for the project report, documentation, demonstration planning and submission preparation.

## Project overview

Students often use separate tools to check their timetable, follow announcements, look up the weather and manage their account. Smart Campus brings these tasks together through five main tabs:

| Tab | Purpose |
| --- | --- |
| Home | Open the main features through quick-access tiles |
| Schedule | Add, edit and remove classes stored on the device |
| News | Read and manage campus announcements |
| Campus | View weather conditions and refresh the latest available data |
| Profile | View and update account details, or sign out |

The timetable uses local storage. Account information and announcements use Firebase services. Weather comes from an external REST API. These features have different connection needs: saving classes locally does not make live weather or shared announcements available offline.

### What this repository contains

This repository stores the team contributions as separate modules and ZIP archives. Members 2 and 4 include their own Flutter package files and setup helpers. Members 1 and 3 are supplied as archives. Member 5 supplies the shared interface and navigation source.

There is no root `pubspec.yaml` or complete merged application in the current repository. Run a supported module from its own directory, or follow the integration section to assemble the full application. Some screens inside Member 5's folder are placeholders that must be replaced with the real member implementations.

## Member 1 — Account access and student profiles

**Abdelrahman Mahmoud Mohamed · 23010067**

Source: [member1_auth_smart_campus.zip](member1_auth_smart_campus.zip)

Member 1 provides the account flow using Firebase Authentication and the student profile using Cloud Firestore.

The contribution includes:

- Email and password sign-in.
- Registration with a full name, email, password, password confirmation and optional photo URL.
- Form checks for missing names, email format, password length and matching passwords.
- An authentication-state listener that switches between signed-out and signed-in screens.
- Readable messages for account and connection errors.
- Profile creation under `users/<uid>` with a server-generated creation timestamp.
- Profile updates for the display name and photo URL.
- An initials avatar when a photo is missing or cannot be loaded.
- Sign-out handling.

The archive separates account operations in `auth_service.dart`, profile storage in `profile_service.dart`, and profile data in `user_profile.dart`. It also contains separate login, registration and profile screens.

In the standalone module, a signed-in user opens the profile screen. During integration, this destination should become the main navigation shell, with the real profile screen placed in the Profile tab.

## Member 2 — Real-time campus announcements

**Ahmed Mohammed Yossef · 23010030**

Source: [smart_campus_member2](smart_campus_member2)

Member 2 provides the announcement feed using Firebase Realtime Database.

The contribution includes:

- A live subscription to the `announcements` database node.
- Announcement records containing a title, message body and timestamp.
- Newest-first ordering, with a stable secondary order when timestamps match.
- In-app publishing, editing and deletion.
- A confirmation step before deletion.
- Form limits of 120 characters for the title and 1,000 characters for the body.
- Loading, empty, error and retry states.
- Parsing that can tolerate incomplete entries being edited in Firebase Console.
- Timeout handling for write operations and readable permission or connection errors.
- Realtime Database emulator support for local development.

The service keeps database operations separate from the screen. The announcement model handles record parsing, while shared widgets handle the announcement card and form dialog.

Key files:

- [Announcement model](smart_campus_member2/lib/models/announcement_model.dart)
- [Announcement service](smart_campus_member2/lib/services/announcement_service.dart)
- [Announcements screen](smart_campus_member2/lib/screens/announcements_screen.dart)
- [Announcement tests](smart_campus_member2/test/announcements_test.dart)

## Member 3 — Offline schedule and preferences

**Yossef Hassan Ali · 23010059**

Source: [member3_lib_clean.zip](member3_lib_clean.zip)

Member 3 provides the class timetable using Hive and saves theme preferences using SharedPreferences.

The contribution includes:

- Adding a class with its course name, day, time and room.
- Editing an existing class.
- Deleting a class after confirmation.
- Ordering classes from Saturday through Friday, then by time.
- A day selector and time picker in the class form.
- A message explaining how to begin when the schedule is empty.
- Immediate screen updates when the local Hive box changes.
- A theme toggle in the schedule screen and a saved theme preference.

`ClassSessionAdapter` writes and reads class records in Hive using type ID `1`. `ScheduleRepository` opens the `schedule_box` and handles add, update, delete and list operations. `SettingsService` saves the theme under `theme_mode`.

The archive uses the following paths:

```text
lib/features/schedule/models/class_session.dart
lib/features/schedule/data/schedule_repository.dart
lib/features/schedule/screens/schedule_screen.dart
lib/features/settings/settings_service.dart
```

Classes are stored on the device rather than synchronized between devices. Saved classes should remain available when the schedule module is reopened offline; this behavior should be checked on the final merged application as well.

## Member 4 — Campus weather and external API integration

**Amr Medhat Fathy Amer · 23010002**

Source: [smart_campus_member4](smart_campus_member4)

Member 4 provides the Campus Info weather feature. This contribution covers the full path from an external HTTP request to the values, loading feedback and recovery actions shown to the student.

### Weather information

The screen displays:

| Information | Display |
| --- | --- |
| Temperature | Degrees Celsius, shown to one decimal place |
| Weather condition | A readable description such as Clear sky or Partly cloudy |
| Feels-like temperature | Degrees Celsius, shown to one decimal place |
| Humidity | Percentage |
| Wind speed | Kilometres per hour, shown to one decimal place |
| Observation time | The time returned by the API, labelled as Cairo time |

The weather icon also uses the returned condition code and, for clear weather, the day/night flag.

### API request

`WeatherService` sends an HTTPS `GET` request to:

```text
https://api.open-meteo.com/v1/forecast
```

The request uses latitude `31.2001`, longitude `29.9187` and timezone `Africa/Cairo`. These are representative Alexandria city coordinates, rather than a verified campus building location. The source values can be changed when the team selects a specific location.

The requested current fields are:

```text
temperature_2m
relative_humidity_2m
apparent_temperature
is_day
weather_code
wind_speed_10m
```

The supplied module uses Open-Meteo without an API key and does not require Firebase. Weather attribution is displayed on the screen.

### JSON parsing and validation

`Weather.fromJson()` converts the API response into a typed Dart object before the screen uses it.

The model checks that:

- The response contains a `current` object.
- Required numeric values are numbers and are finite.
- Integer fields do not contain fractional values.
- Humidity is between `0` and `100`.
- The day/night flag is either `0` or `1`.
- The observation timestamp can be parsed.

It also maps weather codes to readable descriptions, including clear sky, cloudy conditions, fog, drizzle, rain, snow, showers and thunderstorms. An unrecognized code receives an `Unknown conditions` description.

### Loading, refresh and recovery

The screen requests weather when it opens. While the request is running, it shows a progress indicator and a loading message. On success, it shows the weather summary and supporting measurements.

Students can request another update using the toolbar refresh action or pull-to-refresh. The toolbar action is disabled while a request is already running.

The service applies a **12-second timeout** and handles non-success HTTP responses, connection failures and invalid response data. When a request fails, the screen shows `Weather unavailable`, explains the problem and provides a **Retry** button. Retry requests the data again after the connection is restored.

Weather is not saved as an offline cache. A failed refresh clears the displayed result and shows the error state, so an old reading is not presented as a successful new response.

### Code structure

| File | Responsibility |
| --- | --- |
| [weather_model.dart](smart_campus_member4/lib/models/weather_model.dart) | Weather fields, JSON validation and condition descriptions |
| [weather_service.dart](smart_campus_member4/lib/services/weather_service.dart) | HTTPS request, timeout, decoding and request errors |
| [campus_info_screen.dart](smart_campus_member4/lib/screens/campus_info_screen.dart) | Loading, weather display, refresh, error and retry interactions |
| [weather_test.dart](smart_campus_member4/test/weather_test.dart) | Model, service and widget tests using controlled responses |
| [setup.py](smart_campus_member4/setup.py) | Generate missing platform folders and add Android internet permission |

The screen accepts a `WeatherService`, and the service accepts an HTTP client. This lets the tests supply controlled responses without depending on a live weather request. The production screen uses the real service by default.

### Tests included

The weather test file covers valid parsing, a missing response structure, request settings, server errors, invalid JSON, connection failures and timeouts. Widget tests cover loading, successful results at enlarged text size, and recovery through Retry.

These tests use mocked HTTP responses. A passing mock test does not establish that the live weather provider is reachable. The live check is to run the module online, refresh it, inspect the observation time, then disconnect and reconnect to demonstrate the error and retry flow.

## Member 5 — Shared interface and navigation

**Sama Ahmed · 23012031**

Source: [smart_campus_member5](smart_campus_member5)

Member 5 provides the shared interface structure that connects the features.

The contribution includes:

- A home dashboard with a welcome banner and current date.
- Quick-access tiles for Schedule, Announcements, Campus Info and Profile.
- Five-tab bottom navigation using `NavigationBar`.
- An `IndexedStack` that keeps the tab widgets in the navigation shell.
- Shared colors, text styles, buttons, cards and navigation styling.
- A home grid that changes from two columns to one on narrow screens or with enlarged text.
- Application text scaling configured between `1.0` and `2.0` under normal settings.
- Button sizes and icon labels that support easier interaction.
- Placeholder screens identifying where each member's feature should be connected.

The current folder is integration source, not a complete standalone Flutter package. Its placeholders and missing imports need to be resolved before the combined application can run. Accessibility behavior should also be checked on the assembled screens; shared styles alone do not establish full accessibility compliance.

## Repository layout

```text
Mobile-comp/
├── member1_auth_smart_campus.zip
├── member3_lib_clean.zip
├── smart_campus_member2/
│   ├── lib/
│   ├── test/announcements_test.dart
│   ├── pubspec.yaml
│   ├── setup.py
│   ├── firebase.json
│   ├── database.rules.json
│   ├── README.md
│   ├── REPORT_SECTION.md
│   └── DEMO_CHECKLIST.md
├── smart_campus_member4/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── models/weather_model.dart
│   │   ├── services/weather_service.dart
│   │   └── screens/campus_info_screen.dart
│   ├── test/weather_test.dart
│   ├── pubspec.yaml
│   ├── setup.py
│   ├── README.md
│   ├── REPORT_SECTION.md
│   └── DEMO_CHECKLIST.md
└── smart_campus_member5/
    └── lib/
        ├── app.dart
        ├── main.dart
        ├── navigation/
        ├── screens/
        ├── theme/
        └── widgets/
```

## Getting started

Use a Flutter installation with Dart that satisfies the selected module's `pubspec.yaml`. Members 2 and 4 declare Dart `>=3.3.0 <4.0.0`; the Member 1 archive declares `^3.11.5`. The merged project must also support the Flutter APIs used by the shared interface.

You will need Git, Flutter and a supported test target such as Chrome or an Android device/emulator. The setup helpers also require Python 3. iOS development needs macOS and the appropriate Apple tools.

Clone the repository:

```sh
git clone https://github.com/amramer101/Mobile-comp.git
cd Mobile-comp
flutter doctor
```

### Run Member 4 independently

From the repository root:

```sh
cd smart_campus_member4
python3 setup.py
flutter run -d chrome
```

On Windows, use `python setup.py` if `python3` is unavailable. For another device, use `flutter devices` and select it with `flutter run -d DEVICE_ID`.

The setup helper creates missing Android, iOS and web platform folders, adds the Android internet permission and runs `flutter pub get`. It preserves the existing module source. Internet access is needed to install dependencies and retrieve live weather.

Run the module's checks from the same directory:

```sh
flutter analyze
flutter test
```

### Run Member 2 independently

From the repository root:

```sh
cd smart_campus_member2
python3 setup.py
```

Enable Realtime Database in the team's Firebase project and configure `lib/firebase_options.dart` for that project and target platform. The module uses custom configuration helpers for its setup and emulator options, so keep those helpers consistent with `main.dart` when updating the Firebase settings.

Then run:

```sh
flutter run -d chrome
```

The module also supports `--dart-define=USE_FIREBASE_EMULATOR=true`. See the [Member 2 README](smart_campus_member2/README.md) for the local emulator workflow. Its included database rules allow public reads and writes for the announcement node; they are development rules and need suitable access control before use with real shared data.

### Use the archived contributions

Extract Members 1 and 3 into separate working directories. Member 1's archive includes a `pubspec.yaml` and source files; Member 3's archive contains its `lib/` contribution. They still need an appropriate Flutter project and platform setup, or integration into the team application.

Member 1's ZIP stores some paths with Windows backslashes. After extraction, confirm that files are inside normal `lib/models`, `lib/screens` and `lib/services` directories rather than filenames containing backslashes.

## Integrating the full application

Use one Flutter host project for the merged app. Keep one application entry point and merge the feature code into it.

1. **Prepare the host and dependencies.** Combine the required packages: `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_database`, `hive`, `hive_flutter`, `shared_preferences` and `http`. Keep compatible versions and the required Flutter test and lint dependencies.
2. **Add the real feature files.** Extract Members 1 and 3, then copy their models, services and screens into the host. Add Members 2 and 4 and Member 5's shared theme, home screen and navigation. Resolve duplicate class and file names deliberately.
3. **Align paths.** Member 3 uses `lib/features/schedule/...` and `lib/features/settings/...`, while Member 5 imports `lib/data/...` and `lib/settings/...`. Choose a layout and update the imports. References to `navigation/app_routes.dart` also need to be supplied or removed when replacing the placeholder screens.
4. **Align the account interface.** Member 1 returns `Stream<AuthUser?>`, while Member 5's authentication gate currently uses `StreamBuilder<User?>`. Update the gate to use the selected account type, and connect the real login and profile constructors to the services they require.
5. **Initialize shared services once.** Initialize Firebase, open the Hive schedule box, register the class adapter and load saved preferences before displaying the combined app. Use the same Firebase project for connected team features.
6. **Replace the placeholders.** Connect the real schedule, announcements, Campus Info and profile screens to `MainShell`. After sign-in, open the shell instead of Member 1's standalone profile destination. Avoid duplicate app bars when nesting screens.
7. **Check the assembled application.** Add Android internet permission to the host, bring over the relevant tests, update their package imports and run analysis, tests and the full device demonstration.

For Member 4, copy the model, service and screen while keeping their relative imports valid. Use `const CampusInfoScreen()` for the Campus tab. Keep the host's entry point instead of replacing it with the weather module's demonstration `main.dart`.

## Testing and demonstration

The repository includes tests for announcements and weather. The announcement tests cover parsing, ordering, input validation, stream updates, enlarged text, retry and in-app publishing, editing and deletion. The weather tests are described in the Member 4 section.

Run tests from the relevant module directory. No root test command is available until a merged Flutter package is created. The presence of a test file is not a recorded passing result; save the actual command results when validating a submission.

For the final demonstration:

- Register or sign in and confirm the correct destination opens.
- Add a class, change its room, restart offline and confirm it remains saved.
- Publish and edit an announcement and observe the connected feed update.
- Open Campus Info online, explain its measurements and refresh the result.
- Disable network access and refresh weather to show the error state.
- Reconnect and use Retry to retrieve weather again.
- Save a profile change and confirm it remains after reopening the profile.
- Check all tabs on a small screen and with enlarged text.

Complete the module checks again after integration, because a working standalone feature does not establish that its final navigation, initialization and dependencies are connected correctly.

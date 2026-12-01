# Real-Time University Announcements — Member 2

## Introduction
The Announcements module provides Smart Campus students and staff with a live university announcements feed backed by **Firebase Realtime Database**. Announcements update instantaneously on screen whenever items are published, edited, or deleted from within the app or directly from the Firebase Console, without requiring manual page refreshes.

## Implementation Details
- **Data Model (`Announcement`)**: Represents each `/announcements/<id>` record with `title`, `body`, and `timestamp` (milliseconds since epoch). Provides strict validation (`fromMap`) alongside resilient snapshot parsing (`tryFromSnapshotEntry`) so partially edited Firebase Console entries do not break the feed.
- **Database Service (`FirebaseAnnouncementService`)**: Implements `AnnouncementServiceBase` using `firebase_database` connected to the project's `europe-west1` Realtime Database instance. Subscribes to `orderByChild('timestamp').onValue` and sorts entries newest first. Supports creating announcements with `ServerValue.timestamp`, updating existing entries, and deleting entries with a 12-second timeout and user-friendly `AnnouncementException` messages.
- **Presentation (`AnnouncementsScreen`, `AnnouncementCard`, `AnnouncementFormDialog`)**: Uses `StreamBuilder<List<Announcement>>` for zero-refresh live updates and handles loading, empty, and error/offline states cleanly with a `Retry` action. Cards and dialogs avoid fixed heights so larger device/system font sizes scale cleanly without `RenderFlex` overflow.

## Technology Justification
Firebase Realtime Database was chosen because it pushes JSON tree changes to connected clients over persistent WebSocket/long-lived listeners, enabling sub-second live updates across devices and direct edits from the Firebase Console without polling. Isolating database access behind `AnnouncementServiceBase` keeps the UI clean, enables dependency-injected testing, and makes integration into the shared team app straightforward (`const AnnouncementsScreen()`).

## Validation Plan
Automated tests (`test/announcements_test.dart`) cover model parsing, newest-first sorting, live stream updates (add, edit, delete without refresh), error recovery via `Retry`, in-app CRUD dialogs, and enlarged text scaling (`TextScaler.linear(2)`). Live manual testing verifies real-time synchronization between the Flutter app in Chrome and the Cloud Firebase Console.

## Screenshots to capture after running
1. Announcements feed showing live items sorted newest first.
2. Loading state (`CircularProgressIndicator`).
3. Empty state (`No announcements yet`) or offline/permission error card with `Retry`.
4. Publishing an announcement from inside the app and seeing it appear in Firebase Console immediately.
5. Editing/deleting an announcement in Firebase Console and seeing the app update automatically without refreshing.

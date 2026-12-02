# Demonstration checklist

- [ ] `flutter analyze` completes without errors or warnings.
- [ ] `flutter test` passes all unit and widget tests.
- [ ] Run the app (`flutter run -d chrome`) and verify existing announcements appear sorted newest first.
- [ ] Publish a new announcement inside the app; confirm it appears immediately at the top of the feed and in Firebase Realtime Database with `title`, `body`, and automatic `timestamp`.
- [ ] Edit an announcement inside the app and verify the update reflects immediately.
- [ ] Edit or delete an announcement directly from the Firebase Console (or Emulator UI) and confirm the Flutter UI updates immediately without refreshing.
- [ ] Test empty state (no announcements under `/announcements`) and error/offline recovery (`Retry` button).
- [ ] Increase browser/device text size and verify cards and dialogs scale cleanly without `RenderFlex` overflow.

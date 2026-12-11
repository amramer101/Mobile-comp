# Member 1 — Firebase Authentication & Firestore Profile

Complete, standalone **Auth & User Profile** module ready to integrate with the rest of the Smart Campus project.

## Included Files
- `lib/main.dart` — Firebase initialization and session gate (`authStateChanges()` switching between `LoginScreen` and authenticated state).
- `lib/firebase_options.dart` — Firebase configuration (`DefaultFirebaseOptions`).
- `lib/models/user_profile.dart` — `UserProfile` model (`uid`, `name`, `email`, `photoUrl`, `createdAt`, `initials`).
- `lib/services/auth_service.dart` — `AuthServiceBase`, `FirebaseAuthService`, `AuthUser`, `AuthException`, and `mapFirebaseAuthError`.
- `lib/services/profile_service.dart` — `ProfileServiceBase`, `FirestoreProfileService`, and `ProfileException` (`users/<uid>` collection).
- `lib/screens/login_screen.dart` — Email/Password Sign In screen.
- `lib/screens/register_screen.dart` — Registration screen (Full Name, Email, Password, Confirm Password, optional Photo URL).
- `lib/screens/profile_screen.dart` — Profile view/edit screen with initials fallback and Sign Out.
- `lib/widgets/auth_error_banner.dart` — Shared error banner widget.
- `pubspec.yaml` — Required dependencies (`firebase_core`, `firebase_auth`, `cloud_firestore`).

## How the Team Integrates This Module
1. Copy the `lib/` files into your project (and merge `firebase_core`, `firebase_auth`, `cloud_firestore` into your `pubspec.yaml` if not already present, then run `flutter pub get`).
2. In `lib/main.dart`, replace the authenticated branch (`return ProfileScreen(...)`) with your main shell widget (`MainShell`), passing `user.uid`, `user.email`, `activeAuth`, and `activeProfile`.
3. Inside your navigation shell's **Profile** tab, render:
   ```dart
   ProfileScreen(
     uid: uid,
     fallbackEmail: userEmail,
     authService: authService,
     profileService: profileService,
   )
   ```

import 'package:firebase_auth/firebase_auth.dart';
import 'profile_service.dart';

/// Lightweight authenticated user identity decoupled from FirebaseAuth internals.
class AuthUser {
  final String uid;
  final String email;

  const AuthUser({
    required this.uid,
    required this.email,
  });

  factory AuthUser.fromFirebaseUser(User user) {
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
    );
  }
}

/// User-facing exception thrown by authentication operations.
class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}

/// Contract for authentication operations, enabling testability without live Firebase.
abstract class AuthServiceBase {
  Stream<AuthUser?> authStateChanges();
  AuthUser? get currentUser;

  Future<AuthUser> signIn({
    required String email,
    required String password,
  });

  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    String photoUrl = '',
  });

  Future<void> signOut();
}

/// Firebase Authentication implementation backed by Email & Password.
class FirebaseAuthService implements AuthServiceBase {
  final FirebaseAuth? _auth;
  final ProfileServiceBase _profileService;

  FirebaseAuthService({
    FirebaseAuth? auth,
    ProfileServiceBase? profileService,
  })  : _auth = auth,
        _profileService = profileService ?? const FirestoreProfileService();

  FirebaseAuth get _firebaseAuth => _auth ?? FirebaseAuth.instance;

  @override
  Stream<AuthUser?> authStateChanges() => _firebaseAuth
      .authStateChanges()
      .map((user) => user == null ? null : AuthUser.fromFirebaseUser(user));

  @override
  AuthUser? get currentUser {
    final user = _firebaseAuth.currentUser;
    return user == null ? null : AuthUser.fromFirebaseUser(user);
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Sign in failed. Please try again.');
      }
      return AuthUser.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthException(mapFirebaseAuthError(e.code));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const AuthException('Unable to sign in. Please try again.');
    }
  }

  @override
  Future<AuthUser> register({
    required String name,
    required String email,
    required String password,
    String photoUrl = '',
  }) async {
    final cleanName = name.trim();
    final cleanEmail = email.trim();
    final cleanPhotoUrl = photoUrl.trim();

    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthException('Registration failed. Please try again.');
      }

      // Keep Firebase Auth displayName synced alongside the Firestore profile.
      await user.updateDisplayName(cleanName);

      await _profileService.createProfile(
        uid: user.uid,
        name: cleanName,
        email: cleanEmail,
        photoUrl: cleanPhotoUrl,
      );

      return AuthUser.fromFirebaseUser(user);
    } on FirebaseAuthException catch (e) {
      throw AuthException(mapFirebaseAuthError(e.code));
    } on ProfileException catch (e) {
      throw AuthException(e.message);
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const AuthException('Unable to create account. Please try again.');
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthException(mapFirebaseAuthError(e.code));
    } catch (_) {
      throw const AuthException('Unable to sign out. Please try again.');
    }
  }

  /// Maps FirebaseAuth error codes to clear, user-friendly messages.
  static String mapFirebaseAuthError(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'user-not-found':
        return 'No account found with this email address.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network and try again.';
      case 'missing-email':
        return 'Please enter your email address.';
      case 'missing-password':
        return 'Please enter your password.';
      case 'channel-error':
        return 'Please fill in all required fields.';
      default:
        return 'Authentication failed ($code). Please try again.';
    }
  }
}

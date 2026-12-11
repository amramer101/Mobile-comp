import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

/// User-facing exception thrown by profile operations.
class ProfileException implements Exception {
  final String message;
  const ProfileException(this.message);

  @override
  String toString() => message;
}

/// Contract for reading, creating, and updating user profiles in Firestore.
abstract class ProfileServiceBase {
  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
    String photoUrl = '',
  });

  Stream<UserProfile?> watchProfile(String uid);

  Future<UserProfile?> getProfile(String uid);

  Future<void> updateProfile({
    required String uid,
    required String name,
    required String photoUrl,
    String? fallbackEmail,
  });
}

/// Cloud Firestore implementation backed by the `users` collection (`users/<uid>`).
class FirestoreProfileService implements ProfileServiceBase {
  final FirebaseFirestore? _firestore;

  const FirestoreProfileService({FirebaseFirestore? firestore})
      : _firestore = firestore;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      (_firestore ?? FirebaseFirestore.instance).collection('users');

  @override
  Future<void> createProfile({
    required String uid,
    required String name,
    required String email,
    String photoUrl = '',
  }) async {
    try {
      await _usersRef.doc(uid).set(<String, dynamic>{
        'name': name.trim(),
        'email': email.trim(),
        'photoUrl': photoUrl.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw ProfileException(
        e.message ?? 'Could not save user profile. Please try again.',
      );
    }
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _usersRef.doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return UserProfile.fromMap(snapshot.id, data);
    });
  }

  @override
  Future<UserProfile?> getProfile(String uid) async {
    try {
      final doc = await _usersRef.doc(uid).get();
      final data = doc.data();
      if (!doc.exists || data == null) return null;
      return UserProfile.fromMap(doc.id, data);
    } on FirebaseException catch (e) {
      throw ProfileException(
        e.message ?? 'Could not load user profile. Please try again.',
      );
    }
  }

  @override
  Future<void> updateProfile({
    required String uid,
    required String name,
    required String photoUrl,
    String? fallbackEmail,
  }) async {
    final cleanName = name.trim();
    if (cleanName.isEmpty) {
      throw const ProfileException('Name cannot be empty.');
    }

    try {
      final docRef = _usersRef.doc(uid);
      final existing = await docRef.get();

      if (!existing.exists) {
        await docRef.set(<String, dynamic>{
          'name': cleanName,
          'email': (fallbackEmail ?? '').trim(),
          'photoUrl': photoUrl.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await docRef.set(
          <String, dynamic>{
            'name': cleanName,
            'photoUrl': photoUrl.trim(),
          },
          SetOptions(merge: true),
        );
      }
    } on FirebaseException catch (e) {
      throw ProfileException(
        e.message ?? 'Could not update profile. Please try again.',
      );
    }
  }
}

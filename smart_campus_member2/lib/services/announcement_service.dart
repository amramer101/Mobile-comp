import 'dart:async';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/announcement_model.dart';

/// User-facing exception thrown for Firebase Realtime Database failures or
/// validation issues.
class AnnouncementException implements Exception {
  final String message;
  const AnnouncementException(this.message);

  @override
  String toString() => message;
}

/// Contract for reading and writing university announcements.
///
/// Using an abstract base makes UI widget tests independent of live Firebase.
abstract class AnnouncementServiceBase {
  Stream<List<Announcement>> watchAnnouncements();

  Future<void> createAnnouncement({
    required String title,
    required String body,
  });

  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String body,
  });

  Future<void> deleteAnnouncement(String id);
}

/// Firebase Realtime Database implementation backed by `/announcements`.
class FirebaseAnnouncementService implements AnnouncementServiceBase {
  final FirebaseDatabase? database;
  final String nodePath;
  final Duration timeout;

  const FirebaseAnnouncementService({
    this.database,
    this.nodePath = 'announcements',
    this.timeout = const Duration(seconds: 12),
  });

  DatabaseReference get _collectionRef =>
      (database ?? FirebaseDatabase.instance).ref(nodePath);

  /// Parses a `/announcements` snapshot value and returns items sorted newest first.
  static List<Announcement> parseSnapshotValue(Object? rawValue) {
    if (rawValue == null) {
      return const <Announcement>[];
    }
    if (rawValue is! Map<Object?, Object?>) {
      return const <Announcement>[];
    }

    final announcements = <Announcement>[];
    for (final entry in rawValue.entries) {
      final key = entry.key;
      if (key is! String) continue;
      final item = Announcement.tryFromSnapshotEntry(key, entry.value);
      if (item != null) {
        announcements.add(item);
      }
    }

    announcements.sort((a, b) {
      final byTime = b.timestamp.compareTo(a.timestamp);
      if (byTime != 0) return byTime;
      return b.id.compareTo(a.id);
    });
    return announcements;
  }

  @override
  Stream<List<Announcement>> watchAnnouncements() {
    return _collectionRef
        .orderByChild('timestamp')
        .onValue
        .map((event) => parseSnapshotValue(event.snapshot.value))
        .handleError((Object error, StackTrace _) {
      throw AnnouncementException(_friendlyError(error));
    });
  }

  @override
  Future<void> createAnnouncement({
    required String title,
    required String body,
  }) async {
    final cleanTitle = title.trim();
    final cleanBody = body.trim();
    _validateFields(cleanTitle, cleanBody);

    try {
      await _collectionRef.push().set(<String, Object?>{
        'title': cleanTitle,
        'body': cleanBody,
        'timestamp': ServerValue.timestamp,
      }).timeout(timeout);
    } on TimeoutException {
      throw const AnnouncementException(
        'Publishing timed out. Check your connection and try again.',
      );
    } catch (error) {
      throw AnnouncementException(_friendlyError(error));
    }
  }

  @override
  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String body,
  }) async {
    final cleanId = id.trim();
    final cleanTitle = title.trim();
    final cleanBody = body.trim();
    if (cleanId.isEmpty) {
      throw const AnnouncementException('Invalid announcement identifier.');
    }
    _validateFields(cleanTitle, cleanBody);

    try {
      await _collectionRef.child(cleanId).update(<String, Object?>{
        'title': cleanTitle,
        'body': cleanBody,
      }).timeout(timeout);
    } on TimeoutException {
      throw const AnnouncementException(
        'Updating timed out. Check your connection and try again.',
      );
    } catch (error) {
      throw AnnouncementException(_friendlyError(error));
    }
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    final cleanId = id.trim();
    if (cleanId.isEmpty) {
      throw const AnnouncementException('Invalid announcement identifier.');
    }

    try {
      await _collectionRef.child(cleanId).remove().timeout(timeout);
    } on TimeoutException {
      throw const AnnouncementException(
        'Deletion timed out. Check your connection and try again.',
      );
    } catch (error) {
      throw AnnouncementException(_friendlyError(error));
    }
  }

  void _validateFields(String title, String body) {
    if (title.isEmpty) {
      throw const AnnouncementException('Please enter an announcement title.');
    }
    if (body.isEmpty) {
      throw const AnnouncementException('Please enter announcement details.');
    }
  }

  static String _friendlyError(Object error) {
    if (error is AnnouncementException) {
      return error.message;
    }
    if (error is FirebaseException) {
      final code = error.code.toLowerCase();
      if (code.contains('permission')) {
        return 'Permission denied by Firebase Realtime Database rules.';
      }
      if (code.contains('network') || code.contains('unavailable')) {
        return 'Could not connect to Firebase. Check your internet connection and try again.';
      }
      return error.message ?? 'Firebase Realtime Database error (${error.code}).';
    }
    final text = error.toString();
    if (text.toLowerCase().contains('permission_denied') ||
        text.toLowerCase().contains('permission denied')) {
      return 'Permission denied by Firebase Realtime Database rules.';
    }
    return 'Unable to sync announcements right now. Please check your connection and try again.';
  }
}

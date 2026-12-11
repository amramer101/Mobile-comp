import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a student profile stored in Cloud Firestore under `users/<uid>`.
class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.photoUrl,
    required this.createdAt,
  });

  /// Returns up to 2 uppercase initials for avatar fallback when the photo is
  /// missing or fails to load.
  String get initials {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      final emailPrefix = email.split('@').first.trim();
      return emailPrefix.isEmpty ? '?' : emailPrefix[0].toUpperCase();
    }
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first[0].toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) {
    final rawCreatedAt = map['createdAt'];
    DateTime createdAt;
    if (rawCreatedAt is Timestamp) {
      createdAt = rawCreatedAt.toDate();
    } else if (rawCreatedAt is DateTime) {
      createdAt = rawCreatedAt;
    } else if (rawCreatedAt is String) {
      createdAt = DateTime.tryParse(rawCreatedAt) ?? DateTime.now();
    } else {
      createdAt = DateTime.now();
    }

    return UserProfile(
      uid: uid,
      name: (map['name'] as String? ?? '').trim(),
      email: (map['email'] as String? ?? '').trim(),
      photoUrl: (map['photoUrl'] as String? ?? '').trim(),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  UserProfile copyWith({
    String? name,
    String? email,
    String? photoUrl,
    DateTime? createdAt,
  }) {
    return UserProfile(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

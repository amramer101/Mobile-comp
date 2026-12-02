/// Represents a single university announcement stored in Firebase Realtime Database.
class Announcement {
  final String id;
  final String title;
  final String body;
  final int timestamp;

  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.timestamp,
  });

  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(timestamp);

  /// Parses an announcement entry stored under `/announcements/<id>`.
  factory Announcement.fromMap(String id, Map<Object?, Object?> map) {
    final cleanId = id.trim();
    if (cleanId.isEmpty) {
      throw const FormatException('Announcement id cannot be empty.');
    }

    final rawTitle = map['title'];
    if (rawTitle is! String || rawTitle.trim().isEmpty) {
      throw const FormatException('Announcement title must be a non-empty string.');
    }

    final rawBody = map['body'];
    if (rawBody is! String || rawBody.trim().isEmpty) {
      throw const FormatException('Announcement body must be a non-empty string.');
    }

    final parsedTimestamp = _parseTimestamp(map['timestamp']);
    if (parsedTimestamp == null) {
      throw const FormatException('Announcement timestamp must be a valid integer.');
    }

    return Announcement(
      id: cleanId,
      title: rawTitle.trim(),
      body: rawBody.trim(),
      timestamp: parsedTimestamp,
    );
  }

  /// Lenient parser used when reading live Realtime Database snapshots so a
  /// partially typed manual entry in Firebase Console does not break the feed.
  static Announcement? tryFromSnapshotEntry(String id, Object? rawValue) {
    if (rawValue is! Map<Object?, Object?>) {
      return null;
    }

    final cleanId = id.trim();
    if (cleanId.isEmpty) {
      return null;
    }

    final rawTitle = rawValue['title'];
    final rawBody = rawValue['body'];
    final title = rawTitle is String ? rawTitle.trim() : '';
    final body = rawBody is String ? rawBody.trim() : '';
    if (title.isEmpty && body.isEmpty) {
      return null;
    }

    final parsedTimestamp = _parseTimestamp(rawValue['timestamp']) ?? 0;
    return Announcement(
      id: cleanId,
      title: title.isEmpty ? 'Untitled announcement' : title,
      body: body,
      timestamp: parsedTimestamp,
    );
  }

  static int? _parseTimestamp(Object? value) {
    if (value is int && value >= 0) {
      return value;
    }
    if (value is num && value.isFinite && value >= 0) {
      return value.toInt();
    }
    if (value is String) {
      final parsed = int.tryParse(value.trim());
      if (parsed != null && parsed >= 0) {
        return parsed;
      }
    }
    return null;
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'title': title,
        'body': body,
        'timestamp': timestamp,
      };

  Announcement copyWith({
    String? id,
    String? title,
    String? body,
    int? timestamp,
  }) =>
      Announcement(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body ?? this.body,
        timestamp: timestamp ?? this.timestamp,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Announcement &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          title == other.title &&
          body == other.body &&
          timestamp == other.timestamp;

  @override
  int get hashCode => Object.hash(id, title, body, timestamp);
}

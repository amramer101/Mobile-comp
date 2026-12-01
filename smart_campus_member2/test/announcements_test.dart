import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smart_campus_member2/models/announcement_model.dart';
import 'package:smart_campus_member2/screens/announcements_screen.dart';
import 'package:smart_campus_member2/services/announcement_service.dart';

class FakeAnnouncementService implements AnnouncementServiceBase {
  StreamController<List<Announcement>> controller =
      StreamController<List<Announcement>>.broadcast();
  final List<Announcement> _items = <Announcement>[];
  Object? nextWriteError;
  int watchCalls = 0;

  @override
  Stream<List<Announcement>> watchAnnouncements() {
    watchCalls++;
    if (controller.isClosed) {
      controller = StreamController<List<Announcement>>.broadcast();
    }
    return controller.stream;
  }

  void emitItems(List<Announcement> items) {
    _items
      ..clear()
      ..addAll(items);
    final sorted = List<Announcement>.from(_items)
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    controller.add(sorted);
  }

  void emitError(Object error) {
    controller.addError(error);
  }

  @override
  Future<void> createAnnouncement({
    required String title,
    required String body,
  }) async {
    if (nextWriteError != null) {
      final err = nextWriteError!;
      nextWriteError = null;
      throw err;
    }
    final created = Announcement(
      id: 'id-${_items.length + 1}',
      title: title.trim(),
      body: body.trim(),
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
    _items.add(created);
    emitItems(List<Announcement>.from(_items));
  }

  @override
  Future<void> updateAnnouncement({
    required String id,
    required String title,
    required String body,
  }) async {
    if (nextWriteError != null) {
      final err = nextWriteError!;
      nextWriteError = null;
      throw err;
    }
    final idx = _items.indexWhere((a) => a.id == id);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(
        title: title.trim(),
        body: body.trim(),
      );
      emitItems(List<Announcement>.from(_items));
    }
  }

  @override
  Future<void> deleteAnnouncement(String id) async {
    if (nextWriteError != null) {
      final err = nextWriteError!;
      nextWriteError = null;
      throw err;
    }
    _items.removeWhere((a) => a.id == id);
    emitItems(List<Announcement>.from(_items));
  }

  Future<void> dispose() => controller.close();
}

void main() {
  group('Announcement model & snapshot parsing', () {
    test('parses valid announcement map', () {
      final item = Announcement.fromMap('abc123', <String, Object?>{
        'title': '  Spring Registration Open ',
        'body': 'Register through the student portal before Friday.',
        'timestamp': 1733076000000,
      });
      expect(item.id, 'abc123');
      expect(item.title, 'Spring Registration Open');
      expect(item.body, 'Register through the student portal before Friday.');
      expect(item.timestamp, 1733076000000);
    });

    test('rejects invalid announcement fields', () {
      expect(
        () => Announcement.fromMap('id1', <String, Object?>{
          'title': '',
          'body': 'Details',
          'timestamp': 1000,
        }),
        throwsFormatException,
      );
      expect(
        () => Announcement.fromMap('id1', <String, Object?>{
          'title': 'Valid',
          'body': 'Details',
          'timestamp': -5,
        }),
        throwsFormatException,
      );
    });

    test('parseSnapshotValue sorts newest first and handles empty/null', () {
      expect(FirebaseAnnouncementService.parseSnapshotValue(null), isEmpty);

      final parsed = FirebaseAnnouncementService.parseSnapshotValue(<String, Object?>{
        'old': <String, Object?>{
          'title': 'Old Notice',
          'body': 'Earlier post',
          'timestamp': 1000,
        },
        'newest': <String, Object?>{
          'title': 'Newest Notice',
          'body': 'Latest post',
          'timestamp': 3000,
        },
        'middle': <String, Object?>{
          'title': 'Middle Notice',
          'body': 'Middle post',
          'timestamp': 2000,
        },
      });

      expect(parsed.map((e) => e.id).toList(), ['newest', 'middle', 'old']);
    });

    test('service validates non-empty fields before touching Firebase', () async {
      const service = FirebaseAnnouncementService();
      await expectLater(
        service.createAnnouncement(title: '   ', body: 'Body'),
        throwsA(isA<AnnouncementException>()),
      );
      await expectLater(
        service.updateAnnouncement(id: 'id1', title: 'Title', body: '  '),
        throwsA(isA<AnnouncementException>()),
      );
    });
  });

  group('AnnouncementsScreen real-time UI', () {
    testWidgets('shows loading, live stream updates, and large text without overflow',
        (tester) async {
      final service = FakeAnnouncementService();
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(2),
            ),
            child: child!,
          ),
          home: AnnouncementsScreen(service: service),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      service.emitItems(const [
        Announcement(
          id: 'a1',
          title: 'Campus Library Hours Extended During Finals Week',
          body: 'The central library will stay open until midnight.',
          timestamp: 1733076000000,
        ),
      ]);
      await tester.pumpAndSettle();
      expect(
        find.text('Campus Library Hours Extended During Finals Week'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      // Simulate a live edit coming from Firebase Console without refreshing.
      service.emitItems(const [
        Announcement(
          id: 'a1',
          title: 'Library Open 24/7 for Finals',
          body: 'Updated directly from Firebase Console.',
          timestamp: 1733076000000,
        ),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Library Open 24/7 for Finals'), findsOneWidget);
      expect(find.text('Updated directly from Firebase Console.'), findsOneWidget);

      // Simulate deletion from Firebase Console -> empty state appears.
      service.emitItems(const []);
      await tester.pumpAndSettle();
      expect(find.text('No announcements yet'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await service.dispose();
    });

    testWidgets('handles stream error and recovers on Retry', (tester) async {
      final service = FakeAnnouncementService();
      await tester.pumpWidget(
        MaterialApp(home: AnnouncementsScreen(service: service)),
      );

      service.emitError(
        const AnnouncementException('Could not connect to Firebase.'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Announcements unavailable'), findsOneWidget);
      expect(find.text('Could not connect to Firebase.'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(service.watchCalls, 2);

      service.emitItems(const [
        Announcement(
          id: 'a2',
          title: 'Reconnected Notice',
          body: 'Live stream resumed.',
          timestamp: 1733080000000,
        ),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Reconnected Notice'), findsOneWidget);

      await service.dispose();
    });

    testWidgets('publishes, edits, and deletes announcements from inside app',
        (tester) async {
      final service = FakeAnnouncementService();
      await tester.pumpWidget(
        MaterialApp(home: AnnouncementsScreen(service: service)),
      );
      service.emitItems(const []);
      await tester.pumpAndSettle();

      // Publish
      await tester.tap(find.text('New Announcement'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Graduation Rehearsal',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Announcement details'),
        'Main auditorium at 10:00 AM.',
      );
      await tester.tap(find.text('Publish'));
      await tester.pumpAndSettle();
      expect(find.text('Graduation Rehearsal'), findsOneWidget);

      // Edit
      await tester.tap(find.byTooltip('Edit announcement'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Graduation Rehearsal Updated',
      );
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();
      expect(find.text('Graduation Rehearsal Updated'), findsOneWidget);

      // Delete
      await tester.tap(find.byTooltip('Delete announcement'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('No announcements yet'), findsOneWidget);

      await service.dispose();
    });
  });
}

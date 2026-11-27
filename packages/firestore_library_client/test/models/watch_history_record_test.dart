import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WatchHistoryRecord', () {
    final now = DateTime(2026, 11, 25, 12);
    final record = WatchHistoryRecord(
      eventId: 'evt-001',
      uid: 'user-001',
      profileId: 'default',
      seriesId: '1396',
      seriesTitle: 'Breaking Bad',
      actionType: 'episode_watched',
      episodeKeys: const ['S1E1'],
      episodesCount: 1,
      timestamp: now,
      posterPath: '/bb.jpg',
    );

    test('supports value equality', () {
      final copy = record.copyWith();
      expect(record, equals(copy));
    });

    test('props contains all fields', () {
      expect(
        record.props,
        equals([
          'evt-001',
          'user-001',
          'default',
          '1396',
          'Breaking Bad',
          '/bb.jpg',
          false,
          'episode_watched',
          ['S1E1'],
          null,
          1,
          now,
        ]),
      );
    });

    test('action returns parsed typed enum', () {
      expect(record.action, equals(WatchHistoryActionType.episodeWatched));
    });

    test('toMap and fromMap serialize and deserialize accurately', () {
      final map = record.toMap();
      expect(map['eventId'], equals('evt-001'));
      expect(map['uid'], equals('user-001'));
      expect(map['profileId'], equals('default'));
      expect(map['seriesId'], equals('1396'));
      expect(map['actionType'], equals('episode_watched'));
      expect(map['episodeKeys'], equals(['S1E1']));
      expect(map['episodesCount'], equals(1));
      expect(map['timestamp'], isA<Timestamp>());

      final restored = WatchHistoryRecord.fromMap(map, eventId: 'evt-001');
      expect(restored.eventId, equals('evt-001'));
      expect(restored.seriesTitle, equals('Breaking Bad'));
      expect(restored.action, equals(WatchHistoryActionType.episodeWatched));
      expect(restored.episodeKeys, equals(['S1E1']));
      expect(restored.episodesCount, equals(1));
    });

    test('WatchHistoryActionType parses fromValue correctly', () {
      expect(
        WatchHistoryActionType.fromValue('episode_watched'),
        equals(WatchHistoryActionType.episodeWatched),
      );
      expect(
        WatchHistoryActionType.fromValue('season_watched'),
        equals(WatchHistoryActionType.seasonWatched),
      );
      expect(
        WatchHistoryActionType.fromValue('bulk_previous_watched'),
        equals(WatchHistoryActionType.bulkPreviousWatched),
      );
      expect(
        WatchHistoryActionType.fromValue('unknown'),
        equals(WatchHistoryActionType.episodeWatched),
      );
    });

    test('copyWith updates specified fields', () {
      final updated = record.copyWith(
        actionType: 'season_watched',
        seasonNumber: '1',
        episodeKeys: ['S1E1', 'S1E2', 'S1E3'],
        episodesCount: 3,
      );

      expect(updated.actionType, equals('season_watched'));
      expect(updated.seasonNumber, equals('1'));
      expect(updated.episodeKeys, equals(['S1E1', 'S1E2', 'S1E3']));
      expect(updated.episodesCount, equals(3));
    });
  });
}

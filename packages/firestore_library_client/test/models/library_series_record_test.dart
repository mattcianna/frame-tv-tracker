import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LibrarySeriesRecord', () {
    final now = DateTime(2026, 11, 25, 12);
    final record = LibrarySeriesRecord(
      seriesId: '1396',
      uid: 'user-001',
      profileId: 'default',
      title: 'Breaking Bad',
      status: 'Watching',
      preferredContentLocale: 'en-US',
      addedAt: now,
      updatedAt: now,
      originalTitle: 'Breaking Bad',
      posterPath: '/breaking_bad.jpg',
      backdropPath: '/breaking_bad_bg.jpg',
      seriesStatus: 'Ended',
      watchedEpisodes: const ['S1E1', 'S1E2'],
      watchedSeasons: const ['1'],
      lastWatchedEpisode: 'S1E2',
      lastWatchedSeasonNumber: 1,
      lastWatchedEpisodeNumber: 2,
      latestKnownEpisodeKey: 'S5E16',
      latestKnownEpisodeName: 'Felina',
      totalAiredEpisodes: 62,
      nextAirDate: '2026-12-01',
      nextAirLabel: 'S5E16',
    );

    test('supports value equality', () {
      final copy = record.copyWith();
      expect(record, equals(copy));
    });

    test('props contains all fields', () {
      expect(
        record.props,
        equals([
          '1396',
          'user-001',
          'default',
          'Breaking Bad',
          'Breaking Bad',
          '/breaking_bad.jpg',
          '/breaking_bad_bg.jpg',
          false,
          null,
          'Ended',
          'Watching',
          'en-US',
          ['S1E1', 'S1E2'],
          ['1'],
          'S1E2',
          1,
          2,
          'S5E16',
          'Felina',
          62,
          '2026-12-01',
          'S5E16',
          now,
          now,
        ]),
      );
    });

    test('watchStatus returns parsed typed enum', () {
      expect(record.watchStatus, equals(WatchStatus.watching));
    });

    test('isSeriesConcluded returns true for Ended and Canceled', () {
      expect(record.copyWith(seriesStatus: 'Ended').isSeriesConcluded, isTrue);
      expect(
        record.copyWith(seriesStatus: 'Canceled').isSeriesConcluded,
        isTrue,
      );
      expect(
        record.copyWith(seriesStatus: 'Returning Series').isSeriesConcluded,
        isFalse,
      );
      expect(
        record.copyWith(seriesStatus: 'Unclear').isSeriesConcluded,
        isFalse,
      );

      final emptyRecord = LibrarySeriesRecord(
        seriesId: '2',
        uid: 'user-001',
        profileId: 'default',
        title: 'Empty',
        status: 'Watching',
        preferredContentLocale: 'en-US',
        addedAt: now,
        updatedAt: now,
      );
      expect(emptyRecord.isSeriesConcluded, isFalse);
    });

    test('isSeriesOngoing returns true for ongoing series statuses', () {
      expect(
        record.copyWith(seriesStatus: 'Returning Series').isSeriesOngoing,
        isTrue,
      );
      expect(
        record.copyWith(seriesStatus: 'In Production').isSeriesOngoing,
        isTrue,
      );
      expect(record.copyWith(seriesStatus: 'Planned').isSeriesOngoing, isTrue);
      expect(record.copyWith(seriesStatus: 'Pilot').isSeriesOngoing, isTrue);
      expect(record.copyWith(seriesStatus: 'Ended').isSeriesOngoing, isFalse);
      expect(
        record.copyWith(seriesStatus: 'Canceled').isSeriesOngoing,
        isFalse,
      );
      expect(record.copyWith(seriesStatus: 'Unclear').isSeriesOngoing, isFalse);

      final emptyRecord = LibrarySeriesRecord(
        seriesId: '2',
        uid: 'user-001',
        profileId: 'default',
        title: 'Empty',
        status: 'Watching',
        preferredContentLocale: 'en-US',
        addedAt: now,
        updatedAt: now,
      );
      expect(emptyRecord.isSeriesOngoing, isFalse);
    });

    test('isSeriesUnclear returns true only for Unclear status', () {
      final unclearRecord = record.copyWith(seriesStatus: 'Unclear');
      expect(unclearRecord.isSeriesUnclear, isTrue);
      expect(unclearRecord.isSeriesConcluded, isFalse);
      expect(unclearRecord.isSeriesOngoing, isFalse);

      expect(record.copyWith(seriesStatus: 'Ended').isSeriesUnclear, isFalse);
      expect(
        record.copyWith(seriesStatus: 'Returning Series').isSeriesUnclear,
        isFalse,
      );

      final emptyRecord = LibrarySeriesRecord(
        seriesId: '2',
        uid: 'user-001',
        profileId: 'default',
        title: 'Empty',
        status: 'Watching',
        preferredContentLocale: 'en-US',
        addedAt: now,
        updatedAt: now,
      );
      expect(emptyRecord.isSeriesUnclear, isFalse);
    });

    test('toMap and fromMap serialize and deserialize accurately', () {
      final map = record.toMap();
      expect(map['seriesId'], equals('1396'));
      expect(map['uid'], equals('user-001'));
      expect(map['profileId'], equals('default'));
      expect(map['title'], equals('Breaking Bad'));
      expect(map['seriesStatus'], equals('Ended'));
      expect(map['status'], equals('Watching'));
      expect(map['watchedEpisodes'], equals(['S1E1', 'S1E2']));
      expect(map['watchedSeasons'], equals(['1']));
      expect(map['totalAiredEpisodes'], equals(62));
      expect(map['nextAirDate'], equals('2026-12-01'));
      expect(map['nextAirLabel'], equals('S5E16'));
      expect(map['addedAt'], isA<Timestamp>());
      expect(map['updatedAt'], isA<Timestamp>());

      final restored = LibrarySeriesRecord.fromMap(
        map,
        seriesId: '1396',
        uid: 'user-001',
        profileId: 'default',
      );
      expect(restored.seriesId, equals('1396'));
      expect(restored.title, equals('Breaking Bad'));
      expect(restored.seriesStatus, equals('Ended'));
      expect(restored.watchStatus, equals(WatchStatus.watching));
      expect(restored.watchedEpisodes, equals(['S1E1', 'S1E2']));
      expect(restored.watchedSeasons, equals(['1']));
      expect(restored.totalAiredEpisodes, equals(62));
      expect(restored.nextAirDate, equals('2026-12-01'));
      expect(restored.nextAirLabel, equals('S5E16'));
    });

    test('copyWith updates specified fields', () {
      final updated = record.copyWith(
        status: 'Completed',
        seriesStatus: 'Returning Series',
        nextAirLabel: 'S6E1',
        lastWatchedEpisode: 'S5E16',
        lastWatchedSeasonNumber: 5,
        lastWatchedEpisodeNumber: 16,
      );

      expect(updated.status, equals('Completed'));
      expect(updated.seriesStatus, equals('Returning Series'));
      expect(updated.nextAirLabel, equals('S6E1'));
      expect(updated.watchStatus, equals(WatchStatus.completed));
      expect(updated.lastWatchedEpisode, equals('S5E16'));
      expect(updated.lastWatchedSeasonNumber, equals(5));
      expect(updated.lastWatchedEpisodeNumber, equals(16));
    });
  });
}

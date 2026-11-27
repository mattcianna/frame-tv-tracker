import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';

void main() {
  group('LibraryEntry', () {
    final now = DateTime.utc(2026, 11, 25, 12);
    final entry = LibraryEntry(
      seriesId: '1396',
      uid: 'uid-1',
      profileId: 'prof-1',
      title: 'Breaking Bad',
      originalTitle: 'Breaking Bad',
      posterPath: '/breaking_bad.jpg',
      backdropPath: '/bb_backdrop.jpg',
      seriesStatus: 'Ended',
      status: WatchStatus.completed,
      preferredContentLocale: 'en-US',
      watchedEpisodes: const {'S1E1', 'S1E2', 'S1E3'},
      watchedSeasons: const ['1'],
      lastWatchedEpisode: 'S1E3',
      lastWatchedSeasonNumber: 1,
      lastWatchedEpisodeNumber: 3,
      latestKnownEpisodeKey: 'S5E16',
      latestKnownEpisodeName: 'Felina',
      totalAiredEpisodes: 62,
      nextAirDate: '2026-12-01',
      nextAirLabel: 'In 5d',
      addedAt: now,
      updatedAt: now,
    );

    test('supports value equality', () {
      final entry2 = LibraryEntry(
        seriesId: '1396',
        uid: 'uid-1',
        profileId: 'prof-1',
        title: 'Breaking Bad',
        originalTitle: 'Breaking Bad',
        posterPath: '/breaking_bad.jpg',
        backdropPath: '/bb_backdrop.jpg',
        seriesStatus: 'Ended',
        status: WatchStatus.completed,
        preferredContentLocale: 'en-US',
        watchedEpisodes: const {'S1E1', 'S1E2', 'S1E3'},
        watchedSeasons: const ['1'],
        lastWatchedEpisode: 'S1E3',
        lastWatchedSeasonNumber: 1,
        lastWatchedEpisodeNumber: 3,
        latestKnownEpisodeKey: 'S5E16',
        latestKnownEpisodeName: 'Felina',
        totalAiredEpisodes: 62,
        nextAirDate: '2026-12-01',
        nextAirLabel: 'In 5d',
        addedAt: now,
        updatedAt: now,
      );
      expect(entry, equals(entry2));
    });

    test('helper methods report watched episodes and seasons', () {
      expect(entry.isEpisodeWatched('S1E1'), isTrue);
      expect(entry.isEpisodeWatched('S2E1'), isFalse);
      expect(entry.isSeasonWatched('1'), isTrue);
      expect(entry.isSeasonWatched('2'), isFalse);
    });

    test('fromRecord and toRecord round-trip', () {
      final record = entry.toRecord();
      expect(record.seriesId, equals('1396'));
      expect(record.seriesStatus, equals('Ended'));
      expect(record.nextAirLabel, equals('In 5d'));
      expect(record.status, equals('Completed'));
      expect(record.watchedEpisodes, containsAll(['S1E1', 'S1E2', 'S1E3']));

      final converted = LibraryEntry.fromRecord(record);
      expect(converted, equals(entry));
    });

    test('copyWith updates properties properly', () {
      final updated = entry.copyWith(
        status: WatchStatus.watching,
        lastWatchedEpisode: 'S2E1',
        seriesStatus: 'Returning Series',
        nextAirLabel: 'Tomorrow',
      );
      expect(updated.status, equals(WatchStatus.watching));
      expect(updated.lastWatchedEpisode, equals('S2E1'));
      expect(updated.seriesStatus, equals('Returning Series'));
      expect(updated.nextAirLabel, equals('Tomorrow'));
      expect(updated.seriesId, equals(entry.seriesId));
    });

    group('isSeriesConcluded, isSeriesUnclear, and isSeriesOngoing', () {
      final unassignedEntry = LibraryEntry(
        seriesId: entry.seriesId,
        uid: entry.uid,
        profileId: entry.profileId,
        title: entry.title,
        status: entry.status,
        preferredContentLocale: entry.preferredContentLocale,
        addedAt: entry.addedAt,
        updatedAt: entry.updatedAt,
      );

      test('reports isSeriesConcluded correctly', () {
        expect(entry.copyWith(seriesStatus: 'Ended').isSeriesConcluded, isTrue);
        expect(
          entry.copyWith(seriesStatus: 'Canceled').isSeriesConcluded,
          isTrue,
        );
        expect(
          entry.copyWith(seriesStatus: 'Returning Series').isSeriesConcluded,
          isFalse,
        );
        expect(
          entry.copyWith(seriesStatus: 'Unclear').isSeriesConcluded,
          isFalse,
        );
        expect(unassignedEntry.isSeriesConcluded, isFalse);
      });

      test('reports isSeriesUnclear correctly', () {
        expect(entry.copyWith(seriesStatus: 'Unclear').isSeriesUnclear, isTrue);
        expect(entry.copyWith(seriesStatus: 'Ended').isSeriesUnclear, isFalse);
        expect(
          entry.copyWith(seriesStatus: 'Returning Series').isSeriesUnclear,
          isFalse,
        );
        expect(unassignedEntry.isSeriesUnclear, isFalse);
      });

      test('reports isSeriesOngoing correctly', () {
        expect(
          entry.copyWith(seriesStatus: 'Returning Series').isSeriesOngoing,
          isTrue,
        );
        expect(
          entry.copyWith(seriesStatus: 'In Production').isSeriesOngoing,
          isTrue,
        );
        expect(entry.copyWith(seriesStatus: 'Planned').isSeriesOngoing, isTrue);
        expect(entry.copyWith(seriesStatus: 'Pilot').isSeriesOngoing, isTrue);
        expect(entry.copyWith(seriesStatus: 'Ended').isSeriesOngoing, isFalse);
        expect(
          entry.copyWith(seriesStatus: 'Canceled').isSeriesOngoing,
          isFalse,
        );
        expect(
          entry.copyWith(seriesStatus: 'Unclear').isSeriesOngoing,
          isFalse,
        );
        expect(unassignedEntry.isSeriesOngoing, isFalse);
      });
    });
  });
}

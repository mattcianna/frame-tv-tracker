import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/library/models/library_helpers.dart';
import 'package:frame/l10n/gen/app_localizations_en.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:library_repository/library_repository.dart';
import 'package:shows_repository/shows_repository.dart';

void main() {
  group('library_helpers', () {
    final baseEntry = LibraryEntry(
      seriesId: '1396',
      uid: 'user-1',
      profileId: 'default',
      title: 'Breaking Bad',
      status: WatchStatus.watching,
      preferredContentLocale: 'en-US',
      addedAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    test('resolvePosterUrl handles null and valid paths', () {
      expect(resolvePosterUrl(null), isNull);
      expect(resolvePosterUrl('   '), isNull);
      expect(
        resolvePosterUrl('/poster.jpg'),
        contains('https://image.tmdb.org/t/p/w342/poster.jpg'),
      );
    });

    group('calculateUnwatchedCount', () {
      test('returns 0 for completed, onHold, and dropped', () {
        expect(
          calculateUnwatchedCount(
            baseEntry.copyWith(status: WatchStatus.completed),
          ),
          0,
        );
        expect(
          calculateUnwatchedCount(
            baseEntry.copyWith(status: WatchStatus.onHold),
          ),
          0,
        );
        expect(
          calculateUnwatchedCount(
            baseEntry.copyWith(status: WatchStatus.dropped),
          ),
          0,
        );
      });

      test('calculates diff from totalAiredEpisodes and watchedEpisodes', () {
        final entry = baseEntry.copyWith(
          totalAiredEpisodes: 62,
          watchedEpisodes: {'S1E1', 'S1E2'},
        );
        expect(calculateUnwatchedCount(entry), 60);
      });

      test('excludes Season 0 Specials when counting unwatched episodes', () {
        final entry = baseEntry.copyWith(
          totalAiredEpisodes: 26,
          watchedEpisodes: {
            for (var i = 1; i <= 89; i++) 'S0E$i',
            for (var i = 1; i <= 10; i++) 'S1E$i',
            for (var i = 1; i <= 8; i++) 'S2E$i',
          },
        );
        expect(calculateUnwatchedCount(entry), 8);
      });

      test('calculates diff from latestKnownEpisodeKey', () {
        final entry = baseEntry.copyWith(
          latestKnownEpisodeKey: 'S1E5',
          lastWatchedEpisodeNumber: 2,
        );
        expect(calculateUnwatchedCount(entry), 3);
      });

      test('returns totalAiredEpisodes or 1 for planToWatch', () {
        expect(
          calculateUnwatchedCount(
            baseEntry.copyWith(status: WatchStatus.planToWatch),
          ),
          1,
        );
        expect(
          calculateUnwatchedCount(
            baseEntry.copyWith(
              status: WatchStatus.planToWatch,
              totalAiredEpisodes: 24,
            ),
          ),
          24,
        );
      });
    });

    group('calculateNextEpisodeKey', () {
      test(
        'increments episode from lastWatchedSeasonNumber & episodeNumber',
        () {
          final entry = baseEntry.copyWith(
            lastWatchedSeasonNumber: 2,
            lastWatchedEpisodeNumber: 4,
          );
          expect(calculateNextEpisodeKey(entry), 'S2E5');
        },
      );

      test('increments episode from lastWatchedEpisode string', () {
        final entry = baseEntry.copyWith(lastWatchedEpisode: 'S3E7');
        expect(calculateNextEpisodeKey(entry), 'S3E8');
      });

      test('defaults to S1E1 when nothing has been watched', () {
        expect(calculateNextEpisodeKey(baseEntry), 'S1E1');
      });
    });

    test('parseEpisodeKey parses S1E5 into (1, 5)', () {
      expect(parseEpisodeKey('S1E5'), (1, 5));
      expect(parseEpisodeKey('S12E24'), (12, 24));
      expect(parseEpisodeKey('invalid'), (1, 1));
    });

    test('calculateProgressFraction calculates progress clamped 0 to 1', () {
      expect(calculateProgressFraction(baseEntry), isNull);
      final entry = baseEntry.copyWith(
        totalAiredEpisodes: 10,
        watchedEpisodes: {'S1E1', 'S1E2', 'S1E3'},
      );
      expect(calculateProgressFraction(entry), closeTo(0.3, 0.001));

      final withSpecials = baseEntry.copyWith(
        totalAiredEpisodes: 26,
        watchedEpisodes: {
          for (var i = 1; i <= 89; i++) 'S0E$i',
          for (var i = 1; i <= 10; i++) 'S1E$i',
          for (var i = 1; i <= 8; i++) 'S2E$i',
        },
      );
      expect(calculateProgressFraction(withSpecials), closeTo(18 / 26, 0.001));
    });

    test('WatchStatusToFrameWatchStatus maps all enum values', () {
      expect(
        WatchStatus.watching.toFrameWatchStatus(),
        FrameWatchStatus.watching,
      );
      expect(
        WatchStatus.planToWatch.toFrameWatchStatus(),
        FrameWatchStatus.planToWatch,
      );
      expect(
        WatchStatus.completed.toFrameWatchStatus(),
        FrameWatchStatus.completed,
      );
      expect(WatchStatus.onHold.toFrameWatchStatus(), FrameWatchStatus.onHold);
      expect(
        WatchStatus.dropped.toFrameWatchStatus(),
        FrameWatchStatus.dropped,
      );
    });

    test(
      'parseProfileAvatarColor parses 6-digit, 8-digit, and fallback hex',
      () {
        expect(parseProfileAvatarColor('#B45309'), const Color(0xFFB45309));
        expect(parseProfileAvatarColor('#FFB45309'), const Color(0xFFB45309));
        expect(parseProfileAvatarColor('invalid'), const Color(0xFFB45309));
      },
    );

    group('resolveNextUpcomingAirInfo', () {
      final fixedClock = DateTime.utc(2026, 11, 26, 10);

      test('Priority 1: resolves anime AniList timestamp in future', () {
        const show = ShowDetail(
          id: 101,
          title: 'Frieren',
          isAnime: true,
          nextAiringEpisode: AnimeNextAiringEpisode(
            episode: 5,
            airingAtEpoch: 1795701600, // future UTC timestamp
          ),
        );

        final result = resolveNextUpcomingAirInfo(
          show,
          clock: DateTime.fromMillisecondsSinceEpoch(
            1795600000 * 1000,
            isUtc: true,
          ),
        );

        expect(result.nextAirDate, isNotNull);
        expect(result.nextAirLabel, 'Ep. 5');
      });

      test('Priority 1: uses episodeKey if nextEpisodeToAir matches', () {
        const show = ShowDetail(
          id: 101,
          title: 'Frieren',
          isAnime: true,
          nextEpisodeToAir: EpisodeItem(
            id: 205,
            seriesId: '101',
            seasonNumber: 2,
            episodeNumber: 5,
            name: 'Episode 5',
          ),
          nextAiringEpisode: AnimeNextAiringEpisode(
            episode: 5,
            airingAtEpoch: 1795701600,
          ),
        );

        final result = resolveNextUpcomingAirInfo(
          show,
          clock: DateTime.fromMillisecondsSinceEpoch(
            1795600000 * 1000,
            isUtc: true,
          ),
        );

        expect(result.nextAirDate, isNotNull);
        expect(result.nextAirLabel, 'S2E5');
      });

      test('Priority 2: resolves TMDB nextEpisodeToAir when >= today', () {
        const show = ShowDetail(
          id: 102,
          title: 'Severance',
          nextEpisodeToAir: EpisodeItem(
            id: 301,
            seriesId: '102',
            seasonNumber: 2,
            episodeNumber: 1,
            name: 'Episode 1',
            airDate: '2026-11-28',
          ),
        );

        final result = resolveNextUpcomingAirInfo(show, clock: fixedClock);

        expect(result.nextAirDate, '2026-11-28');
        expect(result.nextAirLabel, 'S2E1');
      });

      test('Priority 3: resolves earliest future SeasonSummary (not S0)', () {
        const show = ShowDetail(
          id: 103,
          title: 'Stranger Things',
          seasons: [
            SeasonSummary(
              id: 400,
              seasonNumber: 0,
              name: 'Specials',
              airDate: '2026-11-27',
            ),
            SeasonSummary(
              id: 402,
              seasonNumber: 2,
              name: 'Season 2',
              airDate: '2027-01-15',
            ),
            SeasonSummary(
              id: 401,
              seasonNumber: 1,
              name: 'Season 1',
              airDate: '2026-12-25',
            ),
          ],
        );

        final result = resolveNextUpcomingAirInfo(show, clock: fixedClock);

        expect(result.nextAirDate, '2026-12-25');
        expect(result.nextAirLabel, 'S1');
      });

      test('returns null air info when nothing is upcoming', () {
        const show = ShowDetail(
          id: 104,
          title: 'Breaking Bad',
          status: 'Ended',
          seasons: [
            SeasonSummary(
              id: 501,
              seasonNumber: 1,
              name: 'Season 1',
              airDate: '2008-01-20',
            ),
          ],
        );

        final result = resolveNextUpcomingAirInfo(show, clock: fixedClock);

        expect(result.nextAirDate, isNull);
        expect(result.nextAirLabel, isNull);
      });
    });

    group('parseUpcomingAirDate', () {
      final clock = DateTime(2026, 11, 26, 12);

      test('returns null for null, empty or invalid string', () {
        expect(parseUpcomingAirDate(null, clock: clock), isNull);
        expect(parseUpcomingAirDate('', clock: clock), isNull);
        expect(parseUpcomingAirDate('invalid', clock: clock), isNull);
      });

      test('parses date-only string when >= today', () {
        expect(
          parseUpcomingAirDate('2026-11-26', clock: clock),
          DateTime(2026, 11, 26),
        );
        expect(
          parseUpcomingAirDate('2026-11-30', clock: clock),
          DateTime(2026, 11, 30),
        );
      });

      test('returns null for date-only string before today', () {
        expect(parseUpcomingAirDate('2026-11-25', clock: clock), isNull);
      });

      test('parses ISO timestamp when in the future', () {
        final future = DateTime.utc(2026, 11, 26, 15).toIso8601String();
        expect(parseUpcomingAirDate(future, clock: clock), isNotNull);
      });

      test('returns null for past ISO timestamp', () {
        final past = DateTime.utc(2026, 11, 26, 8).toIso8601String();
        expect(parseUpcomingAirDate(past, clock: clock), isNull);
      });
    });

    group('formatCountdownDisplay', () {
      final l10n = AppLocalizationsEn();
      final clock = DateTime.utc(2026, 11, 26, 10);

      test('formats date-only today as Today', () {
        final result = formatCountdownDisplay(l10n, '2026-11-26', clock: clock);
        expect(result.label, l10n.countdownToday);
        expect(result.isToday, isTrue);
      });

      test('formats date-only tomorrow as Tomorrow', () {
        final result = formatCountdownDisplay(l10n, '2026-11-27', clock: clock);
        expect(result.label, l10n.countdownTomorrow);
        expect(result.isToday, isFalse);
      });

      test('formats date-only in 5 days', () {
        final result = formatCountdownDisplay(l10n, '2026-12-01', clock: clock);
        expect(result.label, l10n.countdownInDays(5));
        expect(result.isToday, isFalse);
      });

      test('formats ISO timestamp in days and hours', () {
        final target = DateTime.utc(2026, 11, 28, 14).toIso8601String();
        final result = formatCountdownDisplay(l10n, target, clock: clock);
        expect(result.label, l10n.countdownInDaysHours(2, 4));
        expect(result.isToday, isFalse);
      });

      test('formats ISO timestamp in hours and minutes for today', () {
        final target = DateTime.utc(2026, 11, 26, 13, 45).toIso8601String();
        final result = formatCountdownDisplay(l10n, target, clock: clock);
        expect(result.label, l10n.countdownInHoursMinutes(3, 45));
        expect(result.isToday, isTrue);
      });
    });

    group('formatAirTargetLabel', () {
      final l10n = AppLocalizationsEn();

      test('maps S1 and S2 to localized season label', () {
        expect(
          formatAirTargetLabel(l10n, 'S1'),
          l10n.countdownSeasonLabel('1'),
        );
        expect(
          formatAirTargetLabel(l10n, 'S3'),
          l10n.countdownSeasonLabel('3'),
        );
      });

      test('preserves episode keys and other labels', () {
        expect(formatAirTargetLabel(l10n, 'S1E5'), 'S1E5');
        expect(formatAirTargetLabel(l10n, 'Ep. 12'), 'Ep. 12');
        expect(formatAirTargetLabel(l10n, null), isNull);
      });
    });

    group('aired progress & zero-aired entries', () {
      test(
        'calculateUnwatchedCount returns 0 when totalAiredEpisodes is 0',
        () {
          final unaired = baseEntry.copyWith(totalAiredEpisodes: 0);
          expect(calculateUnwatchedCount(unaired), 0);
          expect(
            calculateUnwatchedCount(baseEntry.copyWith(totalAiredEpisodes: -1)),
            0,
          );
        },
      );

      test('resolveAiredRegularProgress returns 0 for unaired show even when '
          'TMDB numberOfEpisodes is 1', () {
        const harryPotter = ShowDetail(
          id: 224377,
          title: 'Harry Potter',
          status: 'In Production',
          inProduction: true,
          numberOfEpisodes: 1,
          nextEpisodeToAir: EpisodeItem(
            id: 901,
            seriesId: '224377',
            episodeNumber: 1,
            seasonNumber: 1,
            name: 'Pilot',
            airDate: '2026-12-25',
          ),
        );

        final progressNoSeasons = resolveAiredRegularProgress(
          show: harryPotter,
          clock: DateTime.utc(2026, 11, 27, 21),
        );
        expect(progressNoSeasons.totalAired, 0);
        expect(progressNoSeasons.latestAiredEpisode, isNull);

        const season1 = SeasonDetail(
          id: 1,
          seriesId: '224377',
          seasonNumber: 1,
          name: 'Season 1',
          episodes: [
            EpisodeItem(
              id: 901,
              seriesId: '224377',
              episodeNumber: 1,
              seasonNumber: 1,
              name: 'Pilot',
              airDate: '2026-12-25',
            ),
          ],
        );
        final progressWithSeason = resolveAiredRegularProgress(
          show: harryPotter,
          seasons: const [season1],
          clock: DateTime.utc(2026, 11, 27, 21),
        );
        expect(progressWithSeason.totalAired, 0);
        expect(progressWithSeason.latestAiredEpisode, isNull);
      });

      test('isRegularEpisodeAired uses AniList nextAiringEpisode timestamp '
          'to gate today episodes before vs after air hour', () {
        final ep5Timestamp =
            DateTime.utc(2026, 11, 27, 12).millisecondsSinceEpoch ~/ 1000;
        final ep6Timestamp =
            DateTime.utc(2026, 12, 4, 12).millisecondsSinceEpoch ~/ 1000;

        final beforeAir = ShowDetail(
          id: 328010,
          title: "Devils' Crest",
          isAnime: true,
          status: 'Returning Series',
          nextAiringEpisode: AnimeNextAiringEpisode(
            episode: 5,
            airingAtEpoch: ep5Timestamp,
          ),
        );
        const ep5 = EpisodeItem(
          id: 5,
          seriesId: '328010',
          episodeNumber: 5,
          seasonNumber: 1,
          name: 'Devil',
          airDate: '2026-11-27',
        );

        expect(
          isRegularEpisodeAired(
            episode: ep5,
            show: beforeAir,
            clock: DateTime.utc(2026, 11, 27, 10),
          ),
          isFalse,
        );

        final afterRollover = beforeAir.copyWith(
          nextAiringEpisode: AnimeNextAiringEpisode(
            episode: 6,
            airingAtEpoch: ep6Timestamp,
          ),
        );
        expect(
          isRegularEpisodeAired(
            episode: ep5,
            show: afterRollover,
            clock: DateTime.utc(2026, 11, 27, 13),
          ),
          isTrue,
        );
      });
    });
  });
}

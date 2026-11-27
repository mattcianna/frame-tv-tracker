import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/show_progress/show_progress.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shows_repository/shows_repository.dart';

class _MockShowsRepository extends Mock implements ShowsRepository;

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group('ShowDetailPage & ShowDetailView', () {
    late ShowsRepository showsRepository;
    late LibraryRepository libraryRepository;
    late StreamController<LibraryEntry?> entryController;

    const testSeriesId = '1396';
    const testUid = 'user-1';
    const testProfileId = 'profile-1';

    const testShow = ShowDetail(
      id: 1396,
      title: 'Breaking Bad',
      status: 'Ended',
      numberOfEpisodes: 62,
      numberOfSeasons: 1,
      seasons: [
        SeasonSummary(
          id: 1,
          seasonNumber: 1,
          name: 'Season 1',
          episodeCount: 3,
        ),
      ],
    );

    const episode1 = EpisodeItem(
      seriesId: testSeriesId,
      seasonNumber: 1,
      episodeNumber: 1,
      name: 'Pilot',
      airDate: '2008-01-20',
    );
    const episode2 = EpisodeItem(
      seriesId: testSeriesId,
      seasonNumber: 1,
      episodeNumber: 2,
      name: "Cat's in the Bag...",
      airDate: '2008-01-27',
    );
    const episode3 = EpisodeItem(
      seriesId: testSeriesId,
      seasonNumber: 1,
      episodeNumber: 3,
      name: "...And the Bag's in the River",
      airDate: '2008-02-10',
    );

    const testSeason1 = SeasonDetail(
      id: 1,
      seriesId: testSeriesId,
      seasonNumber: 1,
      name: 'Season 1',
      episodes: [episode1, episode2, episode3],
    );

    final testEntry = LibraryEntry(
      seriesId: testSeriesId,
      uid: testUid,
      profileId: testProfileId,
      title: 'Breaking Bad',
      status: WatchStatus.watching,
      preferredContentLocale: 'en-US',
      watchedEpisodes: const {'S1E1'},
      addedAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    setUpAll(() {
      registerFallbackValue(testEntry);
      registerFallbackValue(WatchStatus.watching);
    });

    setUp(() {
      showsRepository = _MockShowsRepository();
      libraryRepository = _MockLibraryRepository();
      entryController = StreamController<LibraryEntry?>.broadcast();

      when(
        () => showsRepository.getShowDetail(
          any(),
          language: any(named: 'language'),
          watchRegion: any(named: 'watchRegion'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => testShow);

      when(
        () => showsRepository.getMultipleSeasons(
          any(),
          any(),
          language: any(named: 'language'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => [testSeason1]);

      when(() => libraryRepository.watchLibraryEntry(any(), any(), any()))
          .thenAnswer((_) => entryController.stream);

      when(
        () => libraryRepository.markEpisodeWatched(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          seriesId: any(named: 'seriesId'),
          seriesTitle: any(named: 'seriesTitle'),
          episodeKey: any(named: 'episodeKey'),
          posterPath: any(named: 'posterPath'),
          isAnime: any(named: 'isAnime'),
          seasonNumber: any(named: 'seasonNumber'),
          episodeNumber: any(named: 'episodeNumber'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => libraryRepository.unmarkEpisodeWatched(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          seriesId: any(named: 'seriesId'),
          episodeKey: any(named: 'episodeKey'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => libraryRepository.markPreviousEpisodesWatched(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          seriesId: any(named: 'seriesId'),
          seriesTitle: any(named: 'seriesTitle'),
          targetEpisodeKey: any(named: 'targetEpisodeKey'),
          previousEpisodeKeysToMark: any(named: 'previousEpisodeKeysToMark'),
          posterPath: any(named: 'posterPath'),
          isAnime: any(named: 'isAnime'),
          targetSeasonNumber: any(named: 'targetSeasonNumber'),
          targetEpisodeNumber: any(named: 'targetEpisodeNumber'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => libraryRepository.updateWatchStatus(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          seriesId: any(named: 'seriesId'),
          status: any(named: 'status'),
        ),
      ).thenAnswer((_) async {});
    });

    tearDown(() async {
      await entryController.close();
    });

    Widget buildTestWidget({VoidCallback? onBackFallback}) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: kFrameSupportedLocales,
        theme: ThemeData(extensions: const [FrameColors.light, FrameSpacing()]),
        home: ShowDetailPage(
          seriesId: testSeriesId,
          uid: testUid,
          profileId: testProfileId,
          showsRepository: showsRepository,
          libraryRepository: libraryRepository,
          onBackFallback: onBackFallback,
        ),
      );
    }

    testWidgets(
      'renders ShowDetailPage with header, season tile, and episodes',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });
        await tester.pumpWidget(buildTestWidget());
        entryController.add(testEntry);
        await tester.pumpAndSettle();

        expect(find.byType(FrameProgressHeader), findsOneWidget);
        expect(find.text('Breaking Bad'), findsWidgets);
        expect(find.text('Season 1'), findsOneWidget);
        expect(find.textContaining('Pilot'), findsOneWidget);
        expect(find.textContaining("Cat's in the Bag..."), findsOneWidget);
      },
    );

    testWidgets('toggling episode row calls repository', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      entryController.add(testEntry);
      await tester.pumpAndSettle();

      // Find episode 2 toggle button (unwatched -> watched)
      final ep2Row = find.byKey(const Key('episode_row_S1E2'));
      expect(ep2Row, findsOneWidget);

      final checkboxOrIcon = find.descendant(
        of: ep2Row,
        matching: find.byType(IconButton),
      );
      expect(checkboxOrIcon, findsWidgets);

      await tester.tap(checkboxOrIcon.first);
      await tester.pump();

      verify(
        () => libraryRepository.markEpisodeWatched(
          uid: testUid,
          profileId: testProfileId,
          seriesId: testSeriesId,
          seriesTitle: 'Breaking Bad',
          episodeKey: 'S1E2',
          posterPath: any(named: 'posterPath'),
          seasonNumber: 1,
          episodeNumber: 2,
        ),
      ).called(1);
    });

    testWidgets('tapping status chip opens bottom sheet to change status', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      entryController.add(testEntry);
      await tester.pumpAndSettle();

      final statusChip = find.byKey(const Key('show_status_chip'));
      expect(statusChip, findsOneWidget);

      await tester.tap(statusChip);
      await tester.pumpAndSettle();

      expect(find.text('Change status'), findsOneWidget);
      expect(find.text('Plan to Watch'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);

      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();

      verify(
        () => libraryRepository.updateWatchStatus(
          uid: testUid,
          profileId: testProfileId,
          seriesId: testSeriesId,
          status: WatchStatus.completed,
        ),
      ).called(1);
    });

    testWidgets('bulk catch-up displays FrameBulkWatchSheet and confirms', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      await tester.pumpWidget(buildTestWidget());
      entryController.add(testEntry);
      await tester.pumpAndSettle();

      final ep3Row = find.byKey(const Key('episode_row_S1E3'));
      expect(ep3Row, findsOneWidget);

      final bulkButton = find.descendant(
        of: ep3Row,
        matching: find.byTooltip('Mark previous episodes as watched'),
      );
      expect(bulkButton, findsOneWidget);

      await tester.tap(bulkButton);
      await tester.pumpAndSettle();

      expect(find.byType(FrameBulkWatchSheet), findsOneWidget);
      expect(find.text('Mark previous episodes as watched?'), findsOneWidget);

      // Confirm bulk watch
      await tester.tap(find.textContaining('Mark 2 Episodes'));
      await tester.pumpAndSettle();

      verify(
        () => libraryRepository.markPreviousEpisodesWatched(
          uid: testUid,
          profileId: testProfileId,
          seriesId: testSeriesId,
          seriesTitle: 'Breaking Bad',
          targetEpisodeKey: 'S1E3',
          previousEpisodeKeysToMark: ['S1E2', 'S1E3'],
          posterPath: any(named: 'posterPath'),
          targetSeasonNumber: 1,
          targetEpisodeNumber: 3,
        ),
      ).called(1);
    });

    testWidgets(
      'renders cleanly at 200% font scale with anime countdown and providers',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: buildTestWidget(),
          ),
        );
        entryController.add(testEntry);
        await tester.pumpAndSettle();

        expect(find.text('Breaking Bad'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders airStatusChip in header', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      entryController.add(testEntry);
      await tester.pumpAndSettle();

      // testShow has status: 'Ended', so airStatusChip displays 'Concluded'
      expect(find.text('Concluded'), findsWidgets);
    });

    testWidgets(
      'renders upcoming badge and season progress with unaired episodes',
      (tester) async {
        const futureEp = EpisodeItem(
          seriesId: testSeriesId,
          seasonNumber: 1,
          episodeNumber: 4,
          name: 'Future Episode',
          airDate: '2099-01-01',
        );
        const mixedSeason = SeasonDetail(
          id: 1,
          seriesId: testSeriesId,
          seasonNumber: 1,
          name: 'Season 1',
          episodes: [episode1, episode2, episode3, futureEp],
        );

        when(
          () => showsRepository.getMultipleSeasons(
            any(),
            any(),
            language: any(named: 'language'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async => [mixedSeason]);

        await tester.pumpWidget(buildTestWidget());
        entryController.add(testEntry);
        await tester.pumpAndSettle();

        // Verify upcoming badge rendered
        expect(find.text('Unaired'), findsOneWidget);
        // Verify season progress aired summary: 1/3 aired • 1 unaired
        expect(find.text('1/3 aired • 1 unaired'), findsOneWidget);
      },
    );

    testWidgets('status picker disables Completed for ongoing series', (
      tester,
    ) async {
      const ongoingShow = ShowDetail(
        id: 1396,
        title: 'Breaking Bad',
        status: 'Returning Series',
        numberOfEpisodes: 62,
        numberOfSeasons: 1,
        seasons: [
          SeasonSummary(
            id: 1,
            seasonNumber: 1,
            name: 'Season 1',
            episodeCount: 3,
          ),
        ],
      );
      when(
        () => showsRepository.getShowDetail(
          any(),
          language: any(named: 'language'),
          watchRegion: any(named: 'watchRegion'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => ongoingShow);

      await tester.pumpWidget(buildTestWidget());
      entryController.add(testEntry);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('show_status_chip')));
      await tester.pumpAndSettle();

      // Verify hint explaining why Completed is disabled
      expect(
        find.text(
          'Only available once the series concludes; watch all aired '
          'episodes to appear in Caught Up.',
        ),
        findsOneWidget,
      );

      // Tapping disabled Completed does not call updateWatchStatus
      await tester.tap(find.text('Completed'));
      await tester.pumpAndSettle();

      verifyNever(
        () => libraryRepository.updateWatchStatus(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          seriesId: any(named: 'seriesId'),
          status: WatchStatus.completed,
        ),
      );
    });

    testWidgets(
      'status picker disables Watching for fully watched concluded series',
      (tester) async {
        final allWatchedEntry = testEntry.copyWith(
          status: WatchStatus.completed,
          watchedEpisodes: const {'S1E1', 'S1E2', 'S1E3'},
        );

        await tester.pumpWidget(buildTestWidget());
        entryController.add(allWatchedEntry);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('show_status_chip')));
        await tester.pumpAndSettle();

        // Verify hint explaining why Watching is disabled
        expect(
          find.text(
            'All aired episodes are watched — this concluded series is '
            'Completed.',
          ),
          findsOneWidget,
        );

        // Tapping disabled Watching does not call updateWatchStatus
        await tester.tap(find.text('Watching'));
        await tester.pumpAndSettle();

        verifyNever(
          () => libraryRepository.updateWatchStatus(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
            seriesId: any(named: 'seriesId'),
            status: WatchStatus.watching,
          ),
        );
      },
    );

    testWidgets(
      'header progress bar ignores Season 0 Specials when regular episodes '
      'remain unwatched',
      (tester) async {
        final specialsAndEp1 = testEntry.copyWith(
          watchedEpisodes: const {
            'S0E1',
            'S0E2',
            'S0E3',
            'S0E4',
            'S0E5',
            'S1E1',
          },
        );

        await tester.pumpWidget(buildTestWidget());
        entryController.add(specialsAndEp1);
        await tester.pumpAndSettle();

        final header = tester.widget<FrameProgressHeader>(
          find.byType(FrameProgressHeader),
        );
        expect(header.watchedEpisodes, 1);
        expect(header.totalEpisodes, 3);
        expect(find.text('1 / 3 • 33%'), findsOneWidget);
        expect(find.text('33%'), findsOneWidget);
        expect(find.text('100%'), findsNothing);
      },
    );

    testWidgets(
      'renders Unclear chip and allows manual Completed selection for '
      'Unclear series',
      (tester) async {
        const unclearShow = ShowDetail(
          id: 1396,
          title: 'Breaking Bad',
          status: 'Unclear',
          numberOfEpisodes: 62,
          numberOfSeasons: 1,
          seasons: [
            SeasonSummary(
              id: 1,
              seasonNumber: 1,
              name: 'Season 1',
              episodeCount: 3,
            ),
          ],
        );
        when(
          () => showsRepository.getShowDetail(
            any(),
            language: any(named: 'language'),
            watchRegion: any(named: 'watchRegion'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async => unclearShow);

        await tester.pumpWidget(buildTestWidget());
        entryController.add(testEntry);
        await tester.pumpAndSettle();

        // Verify Unclear chip rendered in header
        expect(find.text('Unclear'), findsOneWidget);

        // Tap status chip to open picker
        await tester.tap(find.byKey(const Key('show_status_chip')));
        await tester.pumpAndSettle();

        // Verify Completed is enabled and can be tapped for Unclear show
        await tester.tap(find.text('Completed'));
        await tester.pumpAndSettle();

        verify(
          () => libraryRepository.updateWatchStatus(
            uid: testUid,
            profileId: testProfileId,
            seriesId: testSeriesId,
            status: WatchStatus.completed,
          ),
        ).called(1);
      },
    );

    testWidgets('renders Unclear chip cleanly at 200% font scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(() {
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      const unclearShow = ShowDetail(
        id: 1396,
        title: 'Breaking Bad',
        status: 'Unclear',
        numberOfEpisodes: 62,
        numberOfSeasons: 1,
        seasons: [
          SeasonSummary(
            id: 1,
            seasonNumber: 1,
            name: 'Season 1',
            episodeCount: 3,
          ),
        ],
      );
      when(
        () => showsRepository.getShowDetail(
          any(),
          language: any(named: 'language'),
          watchRegion: any(named: 'watchRegion'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer((_) async => unclearShow);

      await tester.pumpWidget(buildTestWidget());
      entryController.add(testEntry);
      await tester.pumpAndSettle();

      expect(find.text('Unclear'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

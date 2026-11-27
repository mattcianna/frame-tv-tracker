import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/show_progress/show_progress.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shows_repository/shows_repository.dart';

class _MockShowsRepository extends Mock implements ShowsRepository;

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group('ShowDetailBloc', () {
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
      numberOfSeasons: 5,
      seasons: [
        SeasonSummary(
          id: 1,
          seasonNumber: 1,
          name: 'Season 1',
          episodeCount: 7,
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
        () => libraryRepository.markSeasonWatched(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          seriesId: any(named: 'seriesId'),
          seriesTitle: any(named: 'seriesTitle'),
          seasonNumber: any(named: 'seasonNumber'),
          episodeKeys: any(named: 'episodeKeys'),
          posterPath: any(named: 'posterPath'),
          isAnime: any(named: 'isAnime'),
          lastEpisodeKey: any(named: 'lastEpisodeKey'),
          lastSeasonNumber: any(named: 'lastSeasonNumber'),
          lastEpisodeNumber: any(named: 'lastEpisodeNumber'),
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

      when(
        () => libraryRepository.upsertLibraryEntry(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          entry: any(named: 'entry'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => libraryRepository.removeLibraryEntry(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          seriesId: any(named: 'seriesId'),
        ),
      ).thenAnswer((_) async {});
    });

    tearDown(() async {
      await entryController.close();
    });

    test('initial state has ShowDetailStatus.initial', () {
      final bloc = ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      );
      expect(bloc.state.status, ShowDetailStatus.initial);
      expect(bloc.state.show, isNull);
    });

    blocTest<ShowDetailBloc, ShowDetailState>(
      'loads show and seasons successfully on ShowDetailStarted',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      act: (bloc) async {
        bloc.add(
          const ShowDetailStarted(
            seriesId: testSeriesId,
            uid: testUid,
            profileId: testProfileId,
          ),
        );
        await Future<void>.delayed(Duration.zero);
        entryController.add(testEntry);
      },
      expect: () => [
        isA<ShowDetailState>()
            .having((s) => s.status, 'status', ShowDetailStatus.loading)
            .having((s) => s.seriesId, 'seriesId', testSeriesId),
        isA<ShowDetailState>()
            .having((s) => s.status, 'status', ShowDetailStatus.success)
            .having((s) => s.show?.title, 'title', 'Breaking Bad')
            .having((s) => s.seasons.length, 'seasons.length', 1),
        isA<ShowDetailState>()
            .having((s) => s.libraryEntry, 'entry', testEntry)
            .having((s) => s.isInLibrary, 'isInLibrary', isTrue),
      ],
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'toggles single episode watched and unmarks when false',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () => ShowDetailState(
        status: ShowDetailStatus.success,
        seriesId: testSeriesId,
        uid: testUid,
        profileId: testProfileId,
        show: testShow,
        seasons: const [testSeason1],
        libraryEntry: testEntry,
      ),
      act: (bloc) async {
        bloc
          ..add(
            const ShowDetailEpisodeToggled(episode: episode2, isWatched: true),
          )
          ..add(
            const ShowDetailEpisodeToggled(episode: episode1, isWatched: false),
          );
      },
      verify: (_) {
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

        verify(
          () => libraryRepository.unmarkEpisodeWatched(
            uid: testUid,
            profileId: testProfileId,
            seriesId: testSeriesId,
            episodeKey: 'S1E1',
          ),
        ).called(1);
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'marks entire season watched on ShowDetailSeasonMarkedWatched',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () => ShowDetailState(
        status: ShowDetailStatus.success,
        seriesId: testSeriesId,
        uid: testUid,
        profileId: testProfileId,
        show: testShow,
        seasons: const [testSeason1],
        libraryEntry: testEntry,
      ),
      act: (bloc) => bloc.add(
        const ShowDetailSeasonMarkedWatched(
          season: testSeason1,
          isWatched: true,
        ),
      ),
      verify: (_) {
        verify(
          () => libraryRepository.markSeasonWatched(
            uid: testUid,
            profileId: testProfileId,
            seriesId: testSeriesId,
            seriesTitle: 'Breaking Bad',
            seasonNumber: '1',
            episodeKeys: ['S1E1', 'S1E2', 'S1E3'],
            posterPath: any(named: 'posterPath'),
            lastEpisodeKey: 'S1E3',
            lastSeasonNumber: 1,
            lastEpisodeNumber: 3,
          ),
        ).called(1);
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'bulk catch-up sets pending episode and confirms atomically',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () => ShowDetailState(
        status: ShowDetailStatus.success,
        seriesId: testSeriesId,
        uid: testUid,
        profileId: testProfileId,
        show: testShow,
        seasons: const [testSeason1],
        libraryEntry: testEntry,
      ),
      act: (bloc) {
        bloc
          ..add(const ShowDetailBulkPreviousRequested(episode3))
          ..add(const ShowDetailBulkPreviousConfirmed());
      },
      expect: () => [
        isA<ShowDetailState>()
            .having((s) => s.pendingBulkEpisode?.episodeKey, 'pending', 'S1E3')
            .having((s) => s.pendingBulkEpisodeKeys, 'keys', ['S1E2', 'S1E3']),
        isA<ShowDetailState>().having(
          (s) => s.isBulkActionLoading,
          'loading',
          isTrue,
        ),
        isA<ShowDetailState>()
            .having((s) => s.isBulkActionLoading, 'loading', isFalse)
            .having((s) => s.pendingBulkEpisode, 'pending', isNull)
            .having((s) => s.pendingBulkEpisodeKeys, 'keys', isEmpty),
      ],
      verify: (_) {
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
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'changes status and removes from library',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () => ShowDetailState(
        status: ShowDetailStatus.success,
        seriesId: testSeriesId,
        uid: testUid,
        profileId: testProfileId,
        show: testShow,
        seasons: const [testSeason1],
        libraryEntry: testEntry,
      ),
      act: (bloc) {
        bloc
          ..add(const ShowDetailStatusChanged(WatchStatus.onHold))
          ..add(const ShowDetailRemovedFromLibrary());
      },
      verify: (_) {
        verify(
          () => libraryRepository.updateWatchStatus(
            uid: testUid,
            profileId: testProfileId,
            seriesId: testSeriesId,
            status: WatchStatus.onHold,
          ),
        ).called(1);

        verify(
          () => libraryRepository.removeLibraryEntry(
            uid: testUid,
            profileId: testProfileId,
            seriesId: testSeriesId,
          ),
        ).called(1);
      },
    );

    test(
      'ShowDetailState ignores unaired episodes in counts and next episode',
      () {
        const airedEp1 = EpisodeItem(
          seriesId: testSeriesId,
          seasonNumber: 1,
          episodeNumber: 1,
          name: 'Ep 1',
          airDate: '2020-01-01',
        );
        const futureEp2 = EpisodeItem(
          seriesId: testSeriesId,
          seasonNumber: 1,
          episodeNumber: 2,
          name: 'Ep 2',
          airDate: '2099-01-01',
        );

        const mixedSeason = SeasonDetail(
          id: 1,
          seriesId: testSeriesId,
          seasonNumber: 1,
          name: 'Season 1',
          episodes: [airedEp1, futureEp2],
        );

        const ongoingShow = ShowDetail(
          id: 1396,
          title: 'Ongoing Show',
          status: 'Returning Series',
          numberOfEpisodes: 2,
        );

        final state = ShowDetailState(
          show: ongoingShow,
          seasons: const [mixedSeason],
          libraryEntry: LibraryEntry(
            seriesId: testSeriesId,
            uid: testUid,
            profileId: testProfileId,
            title: 'Ongoing Show',
            status: WatchStatus.watching,
            preferredContentLocale: 'en-US',
            watchedEpisodes: const {'S1E1'},
            addedAt: DateTime(2026),
            updatedAt: DateTime(2026),
          ),
        );

        // Only Ep 1 has aired
        expect(state.airedRegularEpisodes.length, 1);
        expect(state.totalAiredEpisodesCount, 1);
        expect(state.watchedRegularEpisodesCount, 1);
        expect(state.progressFraction, 1.0);
        // Next unwatched episode skips futureEp2 because it has not aired!
        expect(state.nextUnwatchedEpisode, isNull);
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'auto-completes concluded series when last aired episode is watched',
      setUp: () {
        when(
          () => libraryRepository.updateWatchStatus(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
            seriesId: any(named: 'seriesId'),
            status: any(named: 'status'),
          ),
        ).thenAnswer((_) async {});
      },
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () => ShowDetailState(
        status: ShowDetailStatus.success,
        seriesId: testSeriesId,
        uid: testUid,
        profileId: testProfileId,
        show: testShow,
        seasons: const [testSeason1],
        libraryEntry: testEntry.copyWith(
          watchedEpisodes: const {'S1E1', 'S1E2'},
        ),
      ),
      act: (bloc) => bloc.add(
        const ShowDetailEpisodeToggled(episode: episode3, isWatched: true),
      ),
      verify: (_) {
        verify(
          () => libraryRepository.markEpisodeWatched(
            uid: testUid,
            profileId: testProfileId,
            seriesId: testSeriesId,
            seriesTitle: 'Breaking Bad',
            episodeKey: 'S1E3',
            posterPath: any(named: 'posterPath'),
            seasonNumber: 1,
            episodeNumber: 3,
          ),
        ).called(1);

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

    blocTest<ShowDetailBloc, ShowDetailState>(
      'auto-reopens to watching when an episode of completed series is '
      'unmarked',
      setUp: () {
        when(
          () => libraryRepository.updateWatchStatus(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
            seriesId: any(named: 'seriesId'),
            status: any(named: 'status'),
          ),
        ).thenAnswer((_) async {});
      },
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () => ShowDetailState(
        status: ShowDetailStatus.success,
        seriesId: testSeriesId,
        uid: testUid,
        profileId: testProfileId,
        show: testShow,
        seasons: const [testSeason1],
        libraryEntry: testEntry.copyWith(
          status: WatchStatus.completed,
          watchedEpisodes: const {'S1E1', 'S1E2', 'S1E3'},
        ),
      ),
      act: (bloc) => bloc.add(
        const ShowDetailEpisodeToggled(episode: episode1, isWatched: false),
      ),
      verify: (_) {
        verify(
          () => libraryRepository.unmarkEpisodeWatched(
            uid: testUid,
            profileId: testProfileId,
            seriesId: testSeriesId,
            episodeKey: 'S1E1',
          ),
        ).called(1);

        verify(
          () => libraryRepository.updateWatchStatus(
            uid: testUid,
            profileId: testProfileId,
            seriesId: testSeriesId,
            status: WatchStatus.watching,
          ),
        ).called(1);
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'ShowDetailSeasonMarkedWatched emits NO_AIRED_EPISODES when season has '
      'no aired episodes',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () => const ShowDetailState(
        status: ShowDetailStatus.success,
        seriesId: testSeriesId,
        uid: testUid,
        profileId: testProfileId,
        show: ShowDetail(
          id: 1396,
          title: 'Upcoming Show',
          status: 'Returning Series',
        ),
      ),
      act: (bloc) {
        const unairedSeason = SeasonDetail(
          id: 2,
          seriesId: testSeriesId,
          seasonNumber: 2,
          name: 'Season 2',
          episodes: [
            EpisodeItem(
              seriesId: testSeriesId,
              seasonNumber: 2,
              episodeNumber: 1,
              name: 'Future 1',
              airDate: '2099-01-01',
            ),
          ],
        );
        bloc.add(
          const ShowDetailSeasonMarkedWatched(
            season: unairedSeason,
            isWatched: true,
          ),
        );
      },
      expect: () => [
        isA<ShowDetailState>().having(
          (s) => s.errorMessage,
          'errorMessage',
          'NO_AIRED_EPISODES',
        ),
      ],
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'creates initial library entry with upcoming air info on status change',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () {
        return ShowDetailState(
          status: ShowDetailStatus.success,
          seriesId: testSeriesId,
          uid: testUid,
          profileId: testProfileId,
          show: testShow.copyWith(
            nextEpisodeToAir: const EpisodeItem(
              seriesId: testSeriesId,
              seasonNumber: 2,
              episodeNumber: 1,
              name: 'Future 1',
              airDate: '2099-11-30',
            ),
          ),
          seasons: const [testSeason1],
        );
      },
      act: (bloc) =>
          bloc.add(const ShowDetailStatusChanged(WatchStatus.watching)),
      verify: (_) {
        verify(
          () => libraryRepository.upsertLibraryEntry(
            uid: testUid,
            profileId: testProfileId,
            entry: any(
              named: 'entry',
              that: isA<LibraryEntry>()
                  .having((e) => e.nextAirDate, 'nextAirDate', '2099-11-30')
                  .having((e) => e.nextAirLabel, 'nextAirLabel', 'S2E1'),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'bulk catch-up on regular episode excludes Season 0 Specials',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () {
        const specialsSeason = SeasonDetail(
          id: 0,
          seriesId: testSeriesId,
          seasonNumber: 0,
          name: 'Specials',
          episodes: [
            EpisodeItem(
              seriesId: testSeriesId,
              seasonNumber: 0,
              episodeNumber: 1,
              name: 'Special 1',
              airDate: '2008-01-01',
            ),
            EpisodeItem(
              seriesId: testSeriesId,
              seasonNumber: 0,
              episodeNumber: 2,
              name: 'Special 2',
              airDate: '2008-01-02',
            ),
          ],
        );

        return ShowDetailState(
          status: ShowDetailStatus.success,
          seriesId: testSeriesId,
          uid: testUid,
          profileId: testProfileId,
          show: testShow,
          seasons: const [specialsSeason, testSeason1],
          libraryEntry: testEntry.copyWith(watchedEpisodes: const {}),
        );
      },
      act: (bloc) {
        bloc
          ..add(const ShowDetailBulkPreviousRequested(episode2))
          ..add(const ShowDetailBulkPreviousConfirmed());
      },
      expect: () => [
        isA<ShowDetailState>().having((s) => s.pendingBulkEpisodeKeys, 'keys', [
          'S1E1',
          'S1E2',
        ]),
        isA<ShowDetailState>().having(
          (s) => s.isBulkActionLoading,
          'loading',
          isTrue,
        ),
        isA<ShowDetailState>()
            .having((s) => s.isBulkActionLoading, 'loading', isFalse)
            .having((s) => s.pendingBulkEpisode, 'pending', isNull)
            .having((s) => s.pendingBulkEpisodeKeys, 'keys', isEmpty),
      ],
    );

    test(
      'ShowDetailState excludes Season 0 Specials in fallback regular count',
      () {
        final state = ShowDetailState(
          show: testShow.copyWith(numberOfEpisodes: 26),
          libraryEntry: testEntry.copyWith(
            watchedEpisodes: {'S0E1', 'S0E2', 'S1E1', 'S1E2'},
          ),
        );
        expect(state.totalWatchedEpisodesCount, 4);
        expect(state.watchedRegularEpisodesCount, 2);
      },
    );

    test(
      'firstUnwatchedSeasonNumber prefers regular seasons over Season 0',
      () {
        const specialsSeason = SeasonDetail(
          id: 0,
          seriesId: testSeriesId,
          seasonNumber: 0,
          name: 'Specials',
          episodes: [
            EpisodeItem(
              seriesId: testSeriesId,
              seasonNumber: 0,
              episodeNumber: 1,
              name: 'Special 1',
              airDate: '2008-01-01',
            ),
          ],
        );

        final state = ShowDetailState(
          show: testShow,
          seasons: const [specialsSeason, testSeason1],
          libraryEntry: testEntry.copyWith(watchedEpisodes: const {}),
        );

        expect(state.firstUnwatchedSeasonNumber, 1);
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'reopens Completed to Watching when show is Unclear and entry was '
      'stale Ended',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () {
        when(
          () => showsRepository.getShowDetail(
            testSeriesId,
            language: any(named: 'language'),
            watchRegion: any(named: 'watchRegion'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async => testShow.copyWith(status: 'Unclear'));
        when(
          () => showsRepository.getMultipleSeasons(
            testSeriesId,
            any(),
            language: any(named: 'language'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async => const [testSeason1]);
        when(
          () => libraryRepository.upsertLibraryEntry(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
            entry: any(named: 'entry'),
          ),
        ).thenAnswer((_) async {});

        return ShowDetailState(
          status: ShowDetailStatus.success,
          seriesId: testSeriesId,
          uid: testUid,
          profileId: testProfileId,
          libraryEntry: testEntry.copyWith(
            status: WatchStatus.completed,
            seriesStatus: 'Ended',
            watchedEpisodes: const {'S1E1', 'S1E2', 'S1E3'},
          ),
        );
      },
      act: (bloc) => bloc.add(
        const ShowDetailStarted(
          seriesId: testSeriesId,
          uid: testUid,
          profileId: testProfileId,
        ),
      ),
      verify: (_) {
        verify(
          () => libraryRepository.upsertLibraryEntry(
            uid: testUid,
            profileId: testProfileId,
            entry: any(
              named: 'entry',
              that: isA<LibraryEntry>()
                  .having((e) => e.status, 'status', WatchStatus.watching)
                  .having((e) => e.seriesStatus, 'seriesStatus', 'Unclear'),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'preserves manual Completed choice when entry seriesStatus is already '
      'Unclear',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      seed: () {
        when(
          () => showsRepository.getShowDetail(
            testSeriesId,
            language: any(named: 'language'),
            watchRegion: any(named: 'watchRegion'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async => testShow.copyWith(status: 'Unclear'));
        when(
          () => showsRepository.getMultipleSeasons(
            testSeriesId,
            any(),
            language: any(named: 'language'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async => const [testSeason1]);
        when(
          () => libraryRepository.upsertLibraryEntry(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
            entry: any(named: 'entry'),
          ),
        ).thenAnswer((_) async {});

        return ShowDetailState(
          status: ShowDetailStatus.success,
          seriesId: testSeriesId,
          uid: testUid,
          profileId: testProfileId,
          libraryEntry: testEntry.copyWith(
            status: WatchStatus.completed,
            seriesStatus: 'Unclear',
            watchedEpisodes: const {'S1E1', 'S1E2', 'S1E3'},
          ),
        );
      },
      act: (bloc) => bloc.add(
        const ShowDetailStarted(
          seriesId: testSeriesId,
          uid: testUid,
          profileId: testProfileId,
        ),
      ),
      verify: (_) {
        verify(
          () => libraryRepository.upsertLibraryEntry(
            uid: testUid,
            profileId: testProfileId,
            entry: any(
              named: 'entry',
              that: isA<LibraryEntry>()
                  .having((e) => e.status, 'status', WatchStatus.completed)
                  .having((e) => e.seriesStatus, 'seriesStatus', 'Unclear'),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<ShowDetailBloc, ShowDetailState>(
      'records totalAiredEpisodes = 0 when seasons only contain unaired '
      'episodes even if TMDB reports numberOfEpisodes = 1',
      build: () => ShowDetailBloc(
        showsRepository: showsRepository,
        libraryRepository: libraryRepository,
      ),
      setUp: () {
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
            airDate: '2099-12-25',
          ),
          seasons: [
            SeasonSummary(
              id: 1,
              seasonNumber: 1,
              name: 'Season 1',
              episodeCount: 1,
            ),
          ],
        );
        const unairedSeason = SeasonDetail(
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
              airDate: '2099-12-25',
            ),
          ],
        );

        when(
          () => showsRepository.getShowDetail(
            '224377',
            language: any(named: 'language'),
            watchRegion: any(named: 'watchRegion'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async => harryPotter);
        when(
          () => showsRepository.getMultipleSeasons(
            '224377',
            any(),
            language: any(named: 'language'),
            forceRefresh: any(named: 'forceRefresh'),
          ),
        ).thenAnswer((_) async => const [unairedSeason]);
        when(
          () => libraryRepository.upsertLibraryEntry(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
            entry: any(named: 'entry'),
          ),
        ).thenAnswer((_) async {});
      },
      act: (bloc) async {
        bloc.add(
          const ShowDetailStarted(
            seriesId: '224377',
            uid: testUid,
            profileId: testProfileId,
          ),
        );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc.add(const ShowDetailAddedToLibrary(WatchStatus.planToWatch));
      },
      wait: const Duration(milliseconds: 50),
      verify: (_) {
        verify(
          () => libraryRepository.upsertLibraryEntry(
            uid: testUid,
            profileId: testProfileId,
            entry: any(
              named: 'entry',
              that: isA<LibraryEntry>()
                  .having((e) => e.seriesId, 'seriesId', '224377')
                  .having((e) => e.totalAiredEpisodes, 'totalAiredEpisodes', 0)
                  .having((e) => e.latestKnownEpisodeKey, 'latestKey', isNull),
            ),
          ),
        ).called(1);
      },
    );
  });
}

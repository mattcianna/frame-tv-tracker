import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/library/library.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shows_repository/shows_repository.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

class _MockShowsRepository extends Mock implements ShowsRepository;

void main() {
  group('LibraryBloc', () {
    late LibraryRepository libraryRepository;
    late ShowsRepository showsRepository;
    late StreamController<List<LibraryEntry>> libraryController;
    late StreamController<List<HouseholdProfile>> profilesController;

    const testUid = 'user-1';
    const testProfileId = 'profile-1';

    final entry1 = LibraryEntry(
      seriesId: '1396',
      uid: testUid,
      profileId: testProfileId,
      title: 'Breaking Bad',
      status: WatchStatus.watching,
      preferredContentLocale: 'en-US',
      watchedEpisodes: const {'S1E1'},
      lastWatchedEpisode: 'S1E1',
      lastWatchedSeasonNumber: 1,
      lastWatchedEpisodeNumber: 1,
      totalAiredEpisodes: 62,
      addedAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    final entry2 = LibraryEntry(
      seriesId: '85937',
      uid: testUid,
      profileId: testProfileId,
      title: 'Demon Slayer',
      isAnime: true,
      status: WatchStatus.completed,
      preferredContentLocale: 'en-US',
      watchedEpisodes: const {'S1E1', 'S1E2'},
      totalAiredEpisodes: 2,
      addedAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    final profile = HouseholdProfile(
      profileId: testProfileId,
      uid: testUid,
      name: 'Matteo',
      avatarColor: '#B45309',
      avatarIcon: 'movie',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    setUpAll(() {
      registerFallbackValue(entry1);
      registerFallbackValue(WatchStatus.watching);
    });

    setUp(() {
      libraryRepository = _MockLibraryRepository();
      showsRepository = _MockShowsRepository();
      libraryController = StreamController<List<LibraryEntry>>.broadcast();
      profilesController = StreamController<List<HouseholdProfile>>.broadcast();

      when(() => libraryRepository.watchLibrary(any(), any()))
          .thenAnswer((_) => libraryController.stream);

      when(() => libraryRepository.watchHouseholdProfiles(any()))
          .thenAnswer((_) => profilesController.stream);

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
        () => libraryRepository.setActiveProfile(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
        ),
      ).thenAnswer((_) async {});
    });

    tearDown(() async {
      await libraryController.close();
      await profilesController.close();
    });

    test('initial state has LibraryStatus.initial', () {
      final bloc = LibraryBloc(libraryRepository: libraryRepository);
      expect(bloc.state.status, LibraryStatus.initial);
      expect(bloc.state.allEntries, isEmpty);
      expect(bloc.state.isHomeSectionsView, isTrue);
    });

    blocTest<LibraryBloc, LibraryState>(
      'emits [loading, success] when started and stream emits entries',
      build: () => LibraryBloc(
        libraryRepository: libraryRepository,
        showsRepository: showsRepository,
      ),
      act: (bloc) async {
        bloc.add(const LibraryStarted(uid: testUid, profileId: testProfileId));
        await Future<void>.delayed(Duration.zero);
        libraryController.add([entry1, entry2]);
        profilesController.add([profile]);
      },
      expect: () => [
        isA<LibraryState>()
            .having((s) => s.status, 'status', LibraryStatus.loading)
            .having((s) => s.uid, 'uid', testUid)
            .having((s) => s.profileId, 'profileId', testProfileId),
        isA<LibraryState>()
            .having((s) => s.status, 'status', LibraryStatus.success)
            .having((s) => s.allEntries.length, 'allEntries.length', 2),
        isA<LibraryState>()
            .having((s) => s.status, 'status', LibraryStatus.success)
            .having((s) => s.householdProfiles.length, 'profiles', 1),
      ],
    );

    blocTest<LibraryBloc, LibraryState>(
      'updates selectedStatus when LibraryStatusFilterChanged is added',
      build: () => LibraryBloc(libraryRepository: libraryRepository),
      act: (bloc) =>
          bloc.add(const LibraryStatusFilterChanged(WatchStatus.watching)),
      expect: () => [
        isA<LibraryState>().having(
          (s) => s.selectedStatus,
          'selectedStatus',
          WatchStatus.watching,
        ),
      ],
    );

    blocTest<LibraryBloc, LibraryState>(
      'updates mediaTypeFilter when LibraryMediaTypeFilterChanged is added',
      build: () => LibraryBloc(libraryRepository: libraryRepository),
      act: (bloc) => bloc.add(
        const LibraryMediaTypeFilterChanged(LibraryMediaTypeFilter.anime),
      ),
      expect: () => [
        isA<LibraryState>().having(
          (s) => s.mediaTypeFilter,
          'mediaTypeFilter',
          LibraryMediaTypeFilter.anime,
        ),
      ],
    );

    blocTest<LibraryBloc, LibraryState>(
      'updates searchQuery when LibrarySearchQueryChanged is added',
      build: () => LibraryBloc(libraryRepository: libraryRepository),
      act: (bloc) => bloc.add(const LibrarySearchQueryChanged('break')),
      expect: () => [
        isA<LibraryState>().having(
          (s) => s.searchQuery,
          'searchQuery',
          'break',
        ),
      ],
    );

    blocTest<LibraryBloc, LibraryState>(
      'marks next episode watched and emits quickMarkFeedback',
      build: () => LibraryBloc(libraryRepository: libraryRepository),
      seed: () => const LibraryState(
        status: LibraryStatus.success,
        uid: testUid,
        profileId: testProfileId,
      ),
      act: (bloc) => bloc.add(LibraryQuickMarkNextWatchedRequested(entry1)),
      expect: () => [
        isA<LibraryState>().having(
          (s) => s.markingWatchedSeriesIds,
          'marking',
          contains('1396'),
        ),
        isA<LibraryState>()
            .having((s) => s.markingWatchedSeriesIds, 'marking', isEmpty)
            .having(
              (s) => s.quickMarkFeedback?.episodeKey,
              'episodeKey',
              'S1E2',
            )
            .having((s) => s.quickMarkFeedback?.isError, 'isError', isFalse),
      ],
      verify: (_) {
        verify(
          () => libraryRepository.markEpisodeWatched(
            uid: testUid,
            profileId: testProfileId,
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            episodeKey: 'S1E2',
            posterPath: any(named: 'posterPath'),
            seasonNumber: 1,
            episodeNumber: 2,
          ),
        ).called(1);
      },
    );

    blocTest<LibraryBloc, LibraryState>(
      'switches profile and updates state on LibraryProfileSelected',
      build: () => LibraryBloc(libraryRepository: libraryRepository),
      seed: () => const LibraryState(
        status: LibraryStatus.success,
        uid: testUid,
        profileId: testProfileId,
      ),
      act: (bloc) => bloc.add(const LibraryProfileSelected('profile-2')),
      expect: () => [
        isA<LibraryState>()
            .having((s) => s.profileId, 'profileId', 'profile-2')
            .having((s) => s.status, 'status', LibraryStatus.loading),
      ],
      verify: (_) {
        verify(
          () => libraryRepository.setActiveProfile(
            uid: testUid,
            profileId: 'profile-2',
          ),
        ).called(1);
      },
    );

    test(
      'LibraryState correctly routes concluded vs ongoing shows to sections',
      () {
        final ongoingWatched = LibraryEntry(
          seriesId: '1',
          uid: testUid,
          profileId: testProfileId,
          title: 'Ongoing Show',
          status: WatchStatus.watching,
          preferredContentLocale: 'en-US',
          seriesStatus: 'Returning Series',
          totalAiredEpisodes: 2,
          watchedEpisodes: const {'S1E1', 'S1E2'},
          addedAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );

        final concludedWatched = LibraryEntry(
          seriesId: '2',
          uid: testUid,
          profileId: testProfileId,
          title: 'Concluded Show',
          status: WatchStatus.watching,
          preferredContentLocale: 'en-US',
          seriesStatus: 'Ended',
          totalAiredEpisodes: 2,
          watchedEpisodes: const {'S1E1', 'S1E2'},
          addedAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );

        final toWatch = LibraryEntry(
          seriesId: '3',
          uid: testUid,
          profileId: testProfileId,
          title: 'To Watch Show',
          status: WatchStatus.watching,
          preferredContentLocale: 'en-US',
          totalAiredEpisodes: 2,
          watchedEpisodes: const {'S1E1'},
          addedAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );

        final onHold = LibraryEntry(
          seriesId: '4',
          uid: testUid,
          profileId: testProfileId,
          title: 'On Hold Show',
          status: WatchStatus.onHold,
          preferredContentLocale: 'en-US',
          addedAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );

        final state = LibraryState(
          allEntries: [ongoingWatched, concludedWatched, toWatch, onHold],
        );

        expect(state.toWatchEntries.map((e) => e.seriesId), ['3']);
        // Caught Up NEVER shows concluded series!
        expect(state.caughtUpEntries.map((e) => e.seriesId), ['1']);
        // Completed dedicated section includes concluded with 0 unwatched!
        expect(state.completedEntries.map((e) => e.seriesId), ['2']);
        expect(state.onHoldDroppedEntries.map((e) => e.seriesId), ['4']);
      },
    );

    blocTest<LibraryBloc, LibraryState>(
      'auto-completes concluded series when quick mark marks last aired '
      'episode',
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
      build: () => LibraryBloc(libraryRepository: libraryRepository),
      seed: () => const LibraryState(
        status: LibraryStatus.success,
        uid: testUid,
        profileId: testProfileId,
      ),
      act: (bloc) {
        final concludedEntry = LibraryEntry(
          seriesId: '1396',
          uid: testUid,
          profileId: testProfileId,
          title: 'Breaking Bad',
          status: WatchStatus.watching,
          preferredContentLocale: 'en-US',
          seriesStatus: 'Ended',
          totalAiredEpisodes: 2,
          watchedEpisodes: const {'S1E1'},
          lastWatchedEpisode: 'S1E1',
          lastWatchedSeasonNumber: 1,
          lastWatchedEpisodeNumber: 1,
          addedAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );
        bloc.add(LibraryQuickMarkNextWatchedRequested(concludedEntry));
      },
      verify: (_) {
        verify(
          () => libraryRepository.markEpisodeWatched(
            uid: testUid,
            profileId: testProfileId,
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            episodeKey: 'S1E2',
            posterPath: any(named: 'posterPath'),
            seasonNumber: 1,
            episodeNumber: 2,
          ),
        ).called(1);

        verify(
          () => libraryRepository.updateWatchStatus(
            uid: testUid,
            profileId: testProfileId,
            seriesId: '1396',
            status: WatchStatus.completed,
          ),
        ).called(1);
      },
    );

    blocTest<LibraryBloc, LibraryState>(
      'manual refresh reopens Completed entry to Watching when show is Unclear',
      build: () {
        when(
          () => showsRepository.getShowDetail(
            '85937',
            language: any(named: 'language'),
            watchRegion: any(named: 'watchRegion'),
            forceRefresh: true,
          ),
        ).thenAnswer(
          (_) async => const ShowDetail(
            id: 85937,
            title: 'Demon Slayer',
            status: 'Unclear',
            numberOfEpisodes: 2,
          ),
        );
        when(
          () => libraryRepository.upsertLibraryEntry(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
            entry: any(named: 'entry'),
          ),
        ).thenAnswer((_) async {});

        return LibraryBloc(
          libraryRepository: libraryRepository,
          showsRepository: showsRepository,
        );
      },
      seed: () => LibraryState(
        status: LibraryStatus.success,
        uid: testUid,
        profileId: testProfileId,
        allEntries: [entry2],
      ),
      act: (bloc) => bloc.add(const LibraryRefreshRequested()),
      verify: (_) {
        verify(
          () => libraryRepository.upsertLibraryEntry(
            uid: testUid,
            profileId: testProfileId,
            entry: any(
              named: 'entry',
              that: isA<LibraryEntry>()
                  .having((e) => e.seriesId, 'seriesId', '85937')
                  .having((e) => e.status, 'status', WatchStatus.watching)
                  .having((e) => e.seriesStatus, 'seriesStatus', 'Unclear'),
            ),
          ),
        ).called(1);
      },
    );

    blocTest<LibraryBloc, LibraryState>(
      'manual refresh preserves Completed choice when seriesStatus is '
      'already Unclear',
      build: () {
        when(
          () => showsRepository.getShowDetail(
            '85937',
            language: any(named: 'language'),
            watchRegion: any(named: 'watchRegion'),
            forceRefresh: true,
          ),
        ).thenAnswer(
          (_) async => const ShowDetail(
            id: 85937,
            title: 'Demon Slayer',
            status: 'Unclear',
            numberOfEpisodes: 2,
          ),
        );
        when(
          () => libraryRepository.upsertLibraryEntry(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
            entry: any(named: 'entry'),
          ),
        ).thenAnswer((_) async {});

        return LibraryBloc(
          libraryRepository: libraryRepository,
          showsRepository: showsRepository,
        );
      },
      seed: () => LibraryState(
        status: LibraryStatus.success,
        uid: testUid,
        profileId: testProfileId,
        allEntries: [
          entry2.copyWith(
            status: WatchStatus.completed,
            seriesStatus: 'Unclear',
          ),
        ],
      ),
      act: (bloc) => bloc.add(const LibraryRefreshRequested()),
      verify: (_) {
        verifyNever(
          () => libraryRepository.upsertLibraryEntry(
            uid: testUid,
            profileId: testProfileId,
            entry: any(
              named: 'entry',
              that: isA<LibraryEntry>().having(
                (e) => e.status,
                'status',
                WatchStatus.watching,
              ),
            ),
          ),
        );
      },
    );

    group('countdownEntries in LibraryState', () {
      test(
        'filters watching non-concluded upcoming entries and sorts soonest',
        () {
          final futureSoon = DateTime.now()
              .add(const Duration(days: 1))
              .toIso8601String();
          final futureLater = DateTime.now()
              .add(const Duration(days: 5))
              .toIso8601String();
          final pastDate = DateTime.now()
              .subtract(const Duration(days: 2))
              .toIso8601String();

          final upcoming1 = entry1.copyWith(
            seriesId: '1',
            title: 'Z-Show',
            nextAirDate: futureLater,
          );
          final upcoming2 = entry1.copyWith(
            seriesId: '2',
            title: 'A-Show',
            nextAirDate: futureSoon,
          );
          final concludedUpcoming = entry1.copyWith(
            seriesId: '3',
            title: 'Concluded Show',
            seriesStatus: 'Ended',
            nextAirDate: futureSoon,
          );
          final completedUpcoming = entry1.copyWith(
            seriesId: '4',
            title: 'Completed Show',
            status: WatchStatus.completed,
            nextAirDate: futureSoon,
          );
          final pastEntry = entry1.copyWith(
            seriesId: '5',
            title: 'Past Show',
            nextAirDate: pastDate,
          );

          final state = LibraryState(
            allEntries: [
              upcoming1,
              upcoming2,
              concludedUpcoming,
              completedUpcoming,
              pastEntry,
            ],
          );

          final countdown = state.countdownEntries;

          expect(countdown.length, 2);
          // Soonest first: upcoming2 (tomorrow) before upcoming1 (in 5 days)
          expect(countdown[0].seriesId, '2');
          expect(countdown[1].seriesId, '1');

          // Entries also remain in toWatchEntries
          expect(
            state.toWatchEntries.map((e) => e.seriesId),
            containsAll(['1', '2']),
          );
        },
      );

      test(
        'toWatchEntries excludes planToWatch and watching shows with 0 aired '
        'episodes while keeping them in countdownEntries',
        () {
          final tomorrow = DateTime.now()
              .toUtc()
              .add(const Duration(days: 1))
              .toIso8601String()
              .split('T')
              .first;
          final unairedPlan = entry1.copyWith(
            seriesId: '224377',
            title: 'Harry Potter',
            status: WatchStatus.planToWatch,
            seriesStatus: 'In Production',
            watchedEpisodes: const {},
            totalAiredEpisodes: 0,
            nextAirDate: tomorrow,
            nextAirLabel: 'S1E1',
          );
          final unairedWatching = unairedPlan.copyWith(
            seriesId: '224378',
            status: WatchStatus.watching,
          );
          final airingWatching = entry1.copyWith(
            seriesId: '1396',
            totalAiredEpisodes: 62,
          );

          final state = LibraryState(
            allEntries: [unairedPlan, unairedWatching, airingWatching],
          );

          expect(state.toWatchEntries.map((e) => e.seriesId), ['1396']);
          expect(state.countdownEntries.map((e) => e.seriesId), ['224378']);
        },
      );

      blocTest<LibraryBloc, LibraryState>(
        'forces metadata and season sync when nextAirDate has elapsed',
        build: () {
          const updatedShow = ShowDetail(
            id: 328010,
            title: "Devils' Crest",
            isAnime: true,
            status: 'Returning Series',
            inProduction: true,
            numberOfEpisodes: 4,
            seasons: [
              SeasonSummary(
                id: 1,
                seasonNumber: 1,
                name: 'Season 1',
                episodeCount: 12,
              ),
            ],
            lastEpisodeToAir: EpisodeItem(
              id: 4,
              seriesId: '328010',
              episodeNumber: 4,
              seasonNumber: 1,
              name: 'Ep 4',
              airDate: '2026-11-20',
            ),
            nextAiringEpisode: AnimeNextAiringEpisode(
              episode: 6,
              airingAtEpoch: 4102444800,
            ),
          );
          final updatedSeason1 = SeasonDetail(
            id: 1,
            seriesId: '328010',
            seasonNumber: 1,
            name: 'Season 1',
            episodes: [
              for (var i = 1; i <= 5; i++)
                EpisodeItem(
                  id: i,
                  seriesId: '328010',
                  episodeNumber: i,
                  seasonNumber: 1,
                  name: 'Ep $i',
                  airDate: '2020-01-0$i',
                ),
            ],
          );

          when(
            () => showsRepository.getShowDetail(
              '328010',
              language: any(named: 'language'),
              watchRegion: any(named: 'watchRegion'),
              forceRefresh: true,
            ),
          ).thenAnswer((_) async => updatedShow);
          when(
            () => showsRepository.getMultipleSeasons(
              '328010',
              const [1],
              language: any(named: 'language'),
              forceRefresh: true,
            ),
          ).thenAnswer((_) async => [updatedSeason1]);
          when(
            () => libraryRepository.upsertLibraryEntry(
              uid: any(named: 'uid'),
              profileId: any(named: 'profileId'),
              entry: any(named: 'entry'),
            ),
          ).thenAnswer((_) async {});

          return LibraryBloc(
            libraryRepository: libraryRepository,
            showsRepository: showsRepository,
          );
        },
        act: (bloc) async {
          bloc.add(
            const LibraryStarted(uid: testUid, profileId: testProfileId),
          );
          await Future<void>.delayed(const Duration(milliseconds: 10));
          profilesController.add([profile]);
          libraryController.add([
            LibraryEntry(
              seriesId: '328010',
              uid: testUid,
              profileId: testProfileId,
              title: "Devils' Crest",
              isAnime: true,
              seriesStatus: 'Returning Series',
              status: WatchStatus.watching,
              preferredContentLocale: 'en-US',
              watchedEpisodes: const {'S1E1', 'S1E2', 'S1E3', 'S1E4'},
              totalAiredEpisodes: 4,
              latestKnownEpisodeKey: 'S1E4',
              nextAirDate: '2020-01-01T00:00:00Z',
              nextAirLabel: 'Ep. 5',
              addedAt: DateTime(2026),
              updatedAt: DateTime(2026),
            ),
          ]);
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
                    .having((e) => e.totalAiredEpisodes, 'totalAired', 5)
                    .having((e) => e.latestKnownEpisodeKey, 'latest', 'S1E5'),
              ),
            ),
          ).called(1);
        },
      );
    });
  });
}

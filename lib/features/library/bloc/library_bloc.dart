import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:frame/features/library/models/library_helpers.dart';
import 'package:library_repository/library_repository.dart';
import 'package:shows_repository/shows_repository.dart';

part 'library_event.dart';
part 'library_state.dart';

/// Business logic component managing the user's TV & Anime personal library,
/// profile switching, status filtering, and TMDB episode synchronization.
class LibraryBloc extends Bloc<LibraryEvent, LibraryState> {
  /// Creates an instance of [LibraryBloc].
  new({required this.libraryRepository, this.showsRepository})
    : super(const LibraryState()) {
    on<LibraryStarted>(_onStarted);
    on<_LibraryEntriesUpdated>(_onEntriesUpdated);
    on<_HouseholdProfilesUpdated>(_onProfilesUpdated);
    on<LibraryStatusFilterChanged>(_onStatusFilterChanged);
    on<LibraryMediaTypeFilterChanged>(_onMediaTypeFilterChanged);
    on<LibrarySearchQueryChanged>(_onSearchQueryChanged);
    on<LibraryRefreshRequested>(_onRefreshRequested);
    on<LibraryQuickMarkNextWatchedRequested>(_onQuickMarkNextWatchedRequested);
    on<LibraryProfileSelected>(_onProfileSelected);
    on<LibraryStopped>(_onStopped);
  }

  /// Underlying Firestore-backed library repository.
  final LibraryRepository libraryRepository;

  /// Optional shows repository for live TMDB episode release checks.
  final ShowsRepository? showsRepository;

  StreamSubscription<List<LibraryEntry>>? _librarySub;
  StreamSubscription<List<HouseholdProfile>>? _profilesSub;
  var _hasTriggeredInitialSync = false;

  Future<void> _onStarted(
    LibraryStarted event,
    Emitter<LibraryState> emit,
  ) async {
    _hasTriggeredInitialSync = false;
    emit(
      state.copyWith(
        status: LibraryStatus.loading,
        uid: event.uid,
        profileId: event.profileId,
        preferredContentLocale: event.preferredContentLocale,
        watchRegion: event.watchRegion,
      ),
    );

    await _librarySub?.cancel();
    await _profilesSub?.cancel();

    _librarySub = libraryRepository
        .watchLibrary(event.uid, event.profileId)
        .listen(
          (entries) => add(_LibraryEntriesUpdated(entries)),
          onError: (Object error) {
            if (!isClosed) {
              emit(
                state.copyWith(
                  status: LibraryStatus.failure,
                  errorMessage: () => error.toString(),
                ),
              );
            }
          },
        );

    _profilesSub = libraryRepository
        .watchHouseholdProfiles(event.uid)
        .listen(
          (profiles) => add(_HouseholdProfilesUpdated(profiles)),
          onError: (Object error) {
            // Profile stream error does not break library display.
          },
        );
  }

  void _onEntriesUpdated(
    _LibraryEntriesUpdated event,
    Emitter<LibraryState> emit,
  ) {
    emit(
      state.copyWith(status: LibraryStatus.success, allEntries: event.entries),
    );

    if (!_hasTriggeredInitialSync &&
        event.entries.isNotEmpty &&
        showsRepository != null &&
        state.uid.isNotEmpty &&
        state.profileId.isNotEmpty) {
      _hasTriggeredInitialSync = true;
      unawaited(
        _syncLatestAiredEpisodes(
          uid: state.uid,
          profileId: state.profileId,
          entries: event.entries,
          forceRefresh: false,
        ),
      );
    }
  }

  void _onProfilesUpdated(
    _HouseholdProfilesUpdated event,
    Emitter<LibraryState> emit,
  ) {
    emit(state.copyWith(householdProfiles: event.profiles));
  }

  void _onStatusFilterChanged(
    LibraryStatusFilterChanged event,
    Emitter<LibraryState> emit,
  ) {
    emit(state.copyWith(selectedStatus: () => event.status));
  }

  void _onMediaTypeFilterChanged(
    LibraryMediaTypeFilterChanged event,
    Emitter<LibraryState> emit,
  ) {
    emit(state.copyWith(mediaTypeFilter: event.filter));
  }

  void _onSearchQueryChanged(
    LibrarySearchQueryChanged event,
    Emitter<LibraryState> emit,
  ) {
    emit(state.copyWith(searchQuery: event.query));
  }

  Future<void> _onRefreshRequested(
    LibraryRefreshRequested event,
    Emitter<LibraryState> emit,
  ) async {
    final uid = state.uid;
    final profileId = state.profileId;
    if (uid.isEmpty || profileId.isEmpty || showsRepository == null) {
      return;
    }

    emit(state.copyWith(isRefreshing: true));
    try {
      await _syncLatestAiredEpisodes(
        uid: uid,
        profileId: profileId,
        entries: state.allEntries,
        forceRefresh: true,
      );
    } finally {
      if (!isClosed) {
        emit(state.copyWith(isRefreshing: false));
      }
    }
  }

  Future<void> _syncLatestAiredEpisodes({
    required String uid,
    required String profileId,
    required List<LibraryEntry> entries,
    required bool forceRefresh,
  }) async {
    final repo = showsRepository;
    if (repo == null) return;

    for (final entry in entries) {
      if (isClosed) return;
      final shouldCheck =
          entry.status == WatchStatus.watching ||
          entry.status == WatchStatus.planToWatch ||
          (forceRefresh && entry.status == WatchStatus.completed) ||
          entry.totalAiredEpisodes == null;
      if (!shouldCheck) continue;

      try {
        final hasEntryAirElapsed =
            entry.nextAirDate != null &&
            entry.nextAirDate!.isNotEmpty &&
            parseUpcomingAirDate(entry.nextAirDate) == null;
        final effectiveForceRefresh = forceRefresh || hasEntryAirElapsed;

        final show = await repo.getShowDetail(
          entry.seriesId,
          language: state.preferredContentLocale,
          watchRegion: state.watchRegion,
          forceRefresh: effectiveForceRefresh,
        );

        if (isClosed) return;

        var fetchedSeasons = const <SeasonDetail>[];
        final regularSeasonNumbers = show.seasons
            .where((s) => s.seasonNumber > 0)
            .map((s) => s.seasonNumber)
            .toList();
        final shouldFetchSeasons =
            regularSeasonNumbers.isNotEmpty &&
            (effectiveForceRefresh ||
                show.isOngoing ||
                show.nextEpisodeToAir != null ||
                show.nextAiringEpisode != null ||
                show.lastEpisodeToAir == null);
        if (shouldFetchSeasons) {
          try {
            fetchedSeasons = await repo.getMultipleSeasons(
              entry.seriesId,
              regularSeasonNumbers,
              language: state.preferredContentLocale,
              forceRefresh: effectiveForceRefresh,
            );
          } on Object {
            // Fall back to summary counts if season detail fetch fails.
          }
          if (isClosed) return;
        }

        final airedProgress = resolveAiredRegularProgress(
          show: show,
          seasons: fetchedSeasons,
        );
        final resolvedTotalAired = airedProgress.totalAired;
        final resolvedLastEp =
            airedProgress.latestAiredEpisode ?? show.lastEpisodeToAir;
        final hasKnownAiredCount =
            fetchedSeasons.isNotEmpty ||
            (show.lastEpisodeToAir == null && show.nextEpisodeToAir != null) ||
            resolvedTotalAired > 0;

        final airInfo = resolveNextUpcomingAirInfo(show);
        final hasEpisodeCountChanged =
            hasKnownAiredCount &&
            resolvedTotalAired != entry.totalAiredEpisodes;
        final hasLastEpisodeChanged =
            (resolvedLastEp != null &&
                resolvedLastEp.episodeKey != entry.latestKnownEpisodeKey) ||
            (resolvedTotalAired == 0 && entry.latestKnownEpisodeKey != null);
        final hasAirInfoChanged =
            airInfo.nextAirDate != entry.nextAirDate ||
            airInfo.nextAirLabel != entry.nextAirLabel;

        final hasStatusChanged = show.status != entry.seriesStatus;
        final shouldReopen =
            entry.status == WatchStatus.completed &&
            (show.isOngoing || (show.isUnclear && !entry.isSeriesUnclear));

        if (hasEpisodeCountChanged ||
            hasLastEpisodeChanged ||
            hasAirInfoChanged ||
            hasStatusChanged ||
            shouldReopen) {
          final updatedEntry = LibraryEntry(
            seriesId: entry.seriesId,
            uid: entry.uid,
            profileId: entry.profileId,
            title: entry.title,
            originalTitle: entry.originalTitle,
            posterPath: entry.posterPath,
            backdropPath: entry.backdropPath,
            isAnime: entry.isAnime,
            anilistId: entry.anilistId,
            seriesStatus: show.status,
            status: entry.status,
            preferredContentLocale: entry.preferredContentLocale,
            watchedEpisodes: entry.watchedEpisodes,
            watchedSeasons: entry.watchedSeasons,
            lastWatchedEpisode: entry.lastWatchedEpisode,
            lastWatchedSeasonNumber: entry.lastWatchedSeasonNumber,
            lastWatchedEpisodeNumber: entry.lastWatchedEpisodeNumber,
            latestKnownEpisodeKey:
                resolvedLastEp?.episodeKey ??
                (resolvedTotalAired == 0 ? null : entry.latestKnownEpisodeKey),
            latestKnownEpisodeName:
                resolvedLastEp?.name ??
                (resolvedTotalAired == 0 ? null : entry.latestKnownEpisodeName),
            totalAiredEpisodes: hasKnownAiredCount
                ? resolvedTotalAired
                : entry.totalAiredEpisodes,
            nextAirDate: airInfo.nextAirDate,
            nextAirLabel: airInfo.nextAirLabel,
            addedAt: entry.addedAt,
            updatedAt: DateTime.now(),
          );

          var finalEntry = updatedEntry;
          if (show.isConcluded &&
              entry.status == WatchStatus.watching &&
              calculateUnwatchedCount(updatedEntry) == 0) {
            finalEntry = updatedEntry.copyWith(status: WatchStatus.completed);
          } else if (shouldReopen) {
            finalEntry = updatedEntry.copyWith(status: WatchStatus.watching);
          }

          await libraryRepository.upsertLibraryEntry(
            uid: uid,
            profileId: profileId,
            entry: finalEntry,
          );
        }
      } on Object {
        // Individual show refresh error should not halt remainder.
      }
    }
  }

  Future<void> _onQuickMarkNextWatchedRequested(
    LibraryQuickMarkNextWatchedRequested event,
    Emitter<LibraryState> emit,
  ) async {
    final uid = state.uid;
    final profileId = state.profileId;
    if (uid.isEmpty || profileId.isEmpty) return;

    final entry = event.entry;
    if (state.markingWatchedSeriesIds.contains(entry.seriesId)) return;

    final nextEpisodeKey = calculateNextEpisodeKey(entry);
    final (seasonNumber, episodeNumber) = parseEpisodeKey(nextEpisodeKey);

    emit(
      state.copyWith(
        markingWatchedSeriesIds: {
          ...state.markingWatchedSeriesIds,
          entry.seriesId,
        },
        quickMarkFeedback: () => null,
      ),
    );

    try {
      await libraryRepository.markEpisodeWatched(
        uid: uid,
        profileId: profileId,
        seriesId: entry.seriesId,
        seriesTitle: entry.title,
        episodeKey: nextEpisodeKey,
        posterPath: entry.posterPath,
        isAnime: entry.isAnime,
        seasonNumber: seasonNumber,
        episodeNumber: episodeNumber,
      );

      final watchedRegularCount = countWatchedRegularEpisodes(
        entry.watchedEpisodes,
      );
      final increment =
          isRegularEpisodeKey(nextEpisodeKey) &&
              !entry.watchedEpisodes.contains(nextEpisodeKey)
          ? 1
          : 0;
      if (entry.isSeriesConcluded &&
          entry.totalAiredEpisodes != null &&
          entry.totalAiredEpisodes! > 0 &&
          watchedRegularCount + increment >= entry.totalAiredEpisodes!) {
        try {
          await libraryRepository.updateWatchStatus(
            uid: uid,
            profileId: profileId,
            seriesId: entry.seriesId,
            status: WatchStatus.completed,
          );
        } on Object {
          // Best effort update
        }
      }

      if (isClosed) return;
      final remaining = {...state.markingWatchedSeriesIds}
        ..remove(entry.seriesId);
      emit(
        state.copyWith(
          markingWatchedSeriesIds: remaining,
          quickMarkFeedback: () => LibraryQuickMarkFeedback(
            seriesId: entry.seriesId,
            seriesTitle: entry.title,
            episodeKey: nextEpisodeKey,
          ),
        ),
      );
    } on Object {
      if (isClosed) return;
      final remaining = {...state.markingWatchedSeriesIds}
        ..remove(entry.seriesId);
      emit(
        state.copyWith(
          markingWatchedSeriesIds: remaining,
          quickMarkFeedback: () => LibraryQuickMarkFeedback(
            seriesId: entry.seriesId,
            seriesTitle: entry.title,
            episodeKey: nextEpisodeKey,
            isError: true,
          ),
        ),
      );
    }
  }

  Future<void> _onProfileSelected(
    LibraryProfileSelected event,
    Emitter<LibraryState> emit,
  ) async {
    if (event.profileId == state.profileId) return;

    final uid = state.uid;
    emit(
      state.copyWith(profileId: event.profileId, status: LibraryStatus.loading),
    );

    try {
      await libraryRepository.setActiveProfile(
        uid: uid,
        profileId: event.profileId,
      );
    } on Object {
      // Best effort profile persistence.
    }

    await _librarySub?.cancel();
    _librarySub = libraryRepository
        .watchLibrary(uid, event.profileId)
        .listen(
          (entries) => add(_LibraryEntriesUpdated(entries)),
          onError: (Object error) {
            if (!isClosed) {
              emit(
                state.copyWith(
                  status: LibraryStatus.failure,
                  errorMessage: () => error.toString(),
                ),
              );
            }
          },
        );
  }

  void _onStopped(LibraryStopped event, Emitter<LibraryState> emit) {
    unawaited(_librarySub?.cancel());
    unawaited(_profilesSub?.cancel());
    emit(const LibraryState());
  }

  @override
  Future<void> close() {
    unawaited(_librarySub?.cancel());
    unawaited(_profilesSub?.cancel());
    return super.close();
  }
}

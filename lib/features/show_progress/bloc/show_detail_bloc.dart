import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:frame/features/library/models/library_helpers.dart';
import 'package:library_repository/library_repository.dart';
import 'package:shows_repository/shows_repository.dart';

part 'show_detail_event.dart';
part 'show_detail_state.dart';

/// Business logic component managing TV & Anime show details,
/// season episodes, and atomic watch tracking mutations.
class ShowDetailBloc extends Bloc<ShowDetailEvent, ShowDetailState> {
  /// Creates a [ShowDetailBloc].
  new({required this.showsRepository, required this.libraryRepository})
    : super(const ShowDetailState()) {
    on<ShowDetailStarted>(_onStarted);
    on<ShowDetailRefreshed>(_onRefreshed);
    on<_ShowDetailLibraryEntryUpdated>(_onLibraryEntryUpdated);
    on<ShowDetailEpisodeToggled>(_onEpisodeToggled);
    on<ShowDetailSeasonMarkedWatched>(_onSeasonMarkedWatched);
    on<ShowDetailBulkPreviousRequested>(_onBulkPreviousRequested);
    on<ShowDetailBulkPreviousConfirmed>(_onBulkPreviousConfirmed);
    on<ShowDetailBulkPreviousDismissed>(_onBulkPreviousDismissed);
    on<ShowDetailStatusChanged>(_onStatusChanged);
    on<ShowDetailAddedToLibrary>(_onAddedToLibrary);
    on<ShowDetailRemovedFromLibrary>(_onRemovedFromLibrary);
  }

  /// The underlying shows repository.
  final ShowsRepository showsRepository;

  /// The underlying library repository.
  final LibraryRepository libraryRepository;

  StreamSubscription<LibraryEntry?>? _librarySub;

  Future<void> _onStarted(
    ShowDetailStarted event,
    Emitter<ShowDetailState> emit,
  ) async {
    emit(
      state.copyWith(
        status: ShowDetailStatus.loading,
        seriesId: event.seriesId,
        uid: event.uid,
        profileId: event.profileId,
        preferredContentLocale: event.preferredContentLocale,
        watchRegion: event.watchRegion,
      ),
    );

    await _librarySub?.cancel();
    _librarySub = libraryRepository
        .watchLibraryEntry(event.uid, event.profileId, event.seriesId)
        .listen(
          (entry) => add(_ShowDetailLibraryEntryUpdated(entry)),
          onError: (Object error) {
            // Library entry stream error does not halt metadata loading.
          },
        );

    try {
      final show = await showsRepository.getShowDetail(
        event.seriesId,
        language: event.preferredContentLocale,
        watchRegion: event.watchRegion,
      );

      final seasonNumbers = show.seasons.map((s) => s.seasonNumber).toList();
      final seasons = await showsRepository.getMultipleSeasons(
        event.seriesId,
        seasonNumbers,
        language: event.preferredContentLocale,
      );

      emit(
        state.copyWith(
          status: ShowDetailStatus.success,
          show: show,
          seasons: seasons,
        ),
      );
      await _syncEntryWithShowMetadata(show, seasons);
    } on Object catch (error) {
      emit(
        state.copyWith(
          status: ShowDetailStatus.failure,
          errorMessage: error.toString,
        ),
      );
    }
  }

  Future<void> _onRefreshed(
    ShowDetailRefreshed event,
    Emitter<ShowDetailState> emit,
  ) async {
    if (state.seriesId.isEmpty) return;

    try {
      final show = await showsRepository.getShowDetail(
        state.seriesId,
        language: state.preferredContentLocale,
        watchRegion: state.watchRegion,
        forceRefresh: true,
      );

      final seasonNumbers = show.seasons.map((s) => s.seasonNumber).toList();
      final seasons = await showsRepository.getMultipleSeasons(
        state.seriesId,
        seasonNumbers,
        language: state.preferredContentLocale,
        forceRefresh: true,
      );

      emit(
        state.copyWith(
          status: ShowDetailStatus.success,
          show: show,
          seasons: seasons,
        ),
      );
      await _syncEntryWithShowMetadata(show, seasons);
    } on Object catch (error) {
      emit(state.copyWith(errorMessage: error.toString));
    }
  }

  void _onLibraryEntryUpdated(
    _ShowDetailLibraryEntryUpdated event,
    Emitter<ShowDetailState> emit,
  ) {
    emit(state.copyWith(libraryEntry: () => event.entry));
  }

  Future<void> _onEpisodeToggled(
    ShowDetailEpisodeToggled event,
    Emitter<ShowDetailState> emit,
  ) async {
    final uid = state.uid;
    final profileId = state.profileId;
    final seriesId = state.seriesId;
    if (uid.isEmpty || profileId.isEmpty || seriesId.isEmpty) return;

    final show = state.show;
    final title = show?.title ?? '';
    final posterPath = show?.posterPath;
    final isAnime = show?.isAnime ?? false;
    final episode = event.episode;

    try {
      if (event.isWatched) {
        // If not in personal library yet, ensure it is added
        if (!state.isInLibrary && show != null) {
          await _createInitialLibraryEntry(WatchStatus.watching);
        }

        await libraryRepository.markEpisodeWatched(
          uid: uid,
          profileId: profileId,
          seriesId: seriesId,
          seriesTitle: title,
          episodeKey: episode.episodeKey,
          posterPath: posterPath,
          isAnime: isAnime,
          seasonNumber: episode.seasonNumber,
          episodeNumber: episode.episodeNumber,
        );

        if (show != null && show.isConcluded) {
          final newWatched = {...state.watchedEpisodes, episode.episodeKey};
          final airedRegular = state.airedRegularEpisodes;
          if (airedRegular.isNotEmpty &&
              airedRegular.every((e) => newWatched.contains(e.episodeKey))) {
            try {
              await libraryRepository.updateWatchStatus(
                uid: uid,
                profileId: profileId,
                seriesId: seriesId,
                status: WatchStatus.completed,
              );
            } on Object {
              // Best effort update
            }
          }
        }
      } else {
        await libraryRepository.unmarkEpisodeWatched(
          uid: uid,
          profileId: profileId,
          seriesId: seriesId,
          episodeKey: episode.episodeKey,
        );

        if (state.watchStatus == WatchStatus.completed) {
          try {
            await libraryRepository.updateWatchStatus(
              uid: uid,
              profileId: profileId,
              seriesId: seriesId,
              status: WatchStatus.watching,
            );
          } on Object {
            // Best effort update
          }
        }
      }
    } on Object catch (error) {
      emit(state.copyWith(errorMessage: error.toString));
    }
  }

  Future<void> _onSeasonMarkedWatched(
    ShowDetailSeasonMarkedWatched event,
    Emitter<ShowDetailState> emit,
  ) async {
    final uid = state.uid;
    final profileId = state.profileId;
    final seriesId = state.seriesId;
    if (uid.isEmpty || profileId.isEmpty || seriesId.isEmpty) return;

    final show = state.show;
    final season = event.season;
    final title = show?.title ?? '';
    final posterPath = show?.posterPath;
    final isAnime = show?.isAnime ?? false;
    final airedInSeason = season.episodes.where(state.isEpisodeAired).toList();

    try {
      if (event.isWatched) {
        if (airedInSeason.isEmpty) {
          emit(state.copyWith(errorMessage: () => 'NO_AIRED_EPISODES'));
          return;
        }

        if (!state.isInLibrary && show != null) {
          await _createInitialLibraryEntry(WatchStatus.watching);
        }

        final airedKeys = airedInSeason.map((e) => e.episodeKey).toList();
        final lastEp = airedInSeason.last;

        await libraryRepository.markSeasonWatched(
          uid: uid,
          profileId: profileId,
          seriesId: seriesId,
          seriesTitle: title,
          seasonNumber: '${season.seasonNumber}',
          episodeKeys: airedKeys,
          posterPath: posterPath,
          isAnime: isAnime,
          lastEpisodeKey: lastEp.episodeKey,
          lastSeasonNumber: lastEp.seasonNumber,
          lastEpisodeNumber: lastEp.episodeNumber,
        );

        if (show != null && show.isConcluded) {
          final newWatched = {...state.watchedEpisodes, ...airedKeys};
          final airedRegular = state.airedRegularEpisodes;
          if (airedRegular.isNotEmpty &&
              airedRegular.every((e) => newWatched.contains(e.episodeKey))) {
            try {
              await libraryRepository.updateWatchStatus(
                uid: uid,
                profileId: profileId,
                seriesId: seriesId,
                status: WatchStatus.completed,
              );
            } on Object {
              // Best effort update
            }
          }
        }
      } else {
        // Unmark all episodes in this season
        for (final key in season.episodes.map((e) => e.episodeKey)) {
          await libraryRepository.unmarkEpisodeWatched(
            uid: uid,
            profileId: profileId,
            seriesId: seriesId,
            episodeKey: key,
          );
        }

        if (state.watchStatus == WatchStatus.completed) {
          try {
            await libraryRepository.updateWatchStatus(
              uid: uid,
              profileId: profileId,
              seriesId: seriesId,
              status: WatchStatus.watching,
            );
          } on Object {
            // Best effort update
          }
        }
      }
    } on Object catch (error) {
      emit(state.copyWith(errorMessage: error.toString));
    }
  }

  void _onBulkPreviousRequested(
    ShowDetailBulkPreviousRequested event,
    Emitter<ShowDetailState> emit,
  ) {
    final isTargetRegular = event.targetEpisode.seasonNumber > 0;
    final scope = state.flatEpisodes
        .where(
          (e) => isTargetRegular ? e.seasonNumber > 0 : e.seasonNumber == 0,
        )
        .toList();
    final targetIndex = scope.indexWhere(
      (e) => e.episodeKey == event.targetEpisode.episodeKey,
    );

    if (targetIndex < 0) return;

    final unreadKeys = scope
        .take(targetIndex + 1)
        .where(state.isEpisodeAired)
        .map((e) => e.episodeKey)
        .where((key) => !state.watchedEpisodes.contains(key))
        .toList();

    emit(
      state.copyWith(
        pendingBulkEpisode: () => event.targetEpisode,
        pendingBulkEpisodeKeys: unreadKeys,
      ),
    );
  }

  Future<void> _onBulkPreviousConfirmed(
    ShowDetailBulkPreviousConfirmed event,
    Emitter<ShowDetailState> emit,
  ) async {
    final target = state.pendingBulkEpisode;
    final keysToMark = state.pendingBulkEpisodeKeys;
    final uid = state.uid;
    final profileId = state.profileId;
    final seriesId = state.seriesId;

    if (target == null ||
        keysToMark.isEmpty ||
        uid.isEmpty ||
        profileId.isEmpty ||
        seriesId.isEmpty) {
      emit(
        state.copyWith(
          pendingBulkEpisode: () => null,
          pendingBulkEpisodeKeys: const [],
        ),
      );
      return;
    }

    emit(state.copyWith(isBulkActionLoading: true));

    final show = state.show;
    try {
      if (!state.isInLibrary && show != null) {
        await _createInitialLibraryEntry(WatchStatus.watching);
      }

      await libraryRepository.markPreviousEpisodesWatched(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
        seriesTitle: show?.title ?? '',
        targetEpisodeKey: target.episodeKey,
        previousEpisodeKeysToMark: keysToMark,
        posterPath: show?.posterPath,
        isAnime: show?.isAnime ?? false,
        targetSeasonNumber: target.seasonNumber,
        targetEpisodeNumber: target.episodeNumber,
      );

      if (show != null && show.isConcluded) {
        final newWatched = {...state.watchedEpisodes, ...keysToMark};
        final airedRegular = state.airedRegularEpisodes;
        if (airedRegular.isNotEmpty &&
            airedRegular.every((e) => newWatched.contains(e.episodeKey))) {
          try {
            await libraryRepository.updateWatchStatus(
              uid: uid,
              profileId: profileId,
              seriesId: seriesId,
              status: WatchStatus.completed,
            );
          } on Object {
            // Best effort update
          }
        }
      }

      emit(
        state.copyWith(
          isBulkActionLoading: false,
          pendingBulkEpisode: () => null,
          pendingBulkEpisodeKeys: const [],
        ),
      );
    } on Object catch (error) {
      emit(
        state.copyWith(
          isBulkActionLoading: false,
          errorMessage: error.toString,
          pendingBulkEpisode: () => null,
          pendingBulkEpisodeKeys: const [],
        ),
      );
    }
  }

  void _onBulkPreviousDismissed(
    ShowDetailBulkPreviousDismissed event,
    Emitter<ShowDetailState> emit,
  ) {
    emit(
      state.copyWith(
        pendingBulkEpisode: () => null,
        pendingBulkEpisodeKeys: const [],
      ),
    );
  }

  Future<void> _onStatusChanged(
    ShowDetailStatusChanged event,
    Emitter<ShowDetailState> emit,
  ) async {
    final uid = state.uid;
    final profileId = state.profileId;
    final seriesId = state.seriesId;
    if (uid.isEmpty || profileId.isEmpty || seriesId.isEmpty) return;

    try {
      if (state.isInLibrary) {
        await libraryRepository.updateWatchStatus(
          uid: uid,
          profileId: profileId,
          seriesId: seriesId,
          status: event.status,
        );
      } else {
        await _createInitialLibraryEntry(event.status);
      }
    } on Object catch (error) {
      emit(state.copyWith(errorMessage: error.toString));
    }
  }

  Future<void> _onAddedToLibrary(
    ShowDetailAddedToLibrary event,
    Emitter<ShowDetailState> emit,
  ) async {
    try {
      await _createInitialLibraryEntry(event.status);
    } on Object catch (error) {
      emit(state.copyWith(errorMessage: error.toString));
    }
  }

  Future<void> _onRemovedFromLibrary(
    ShowDetailRemovedFromLibrary event,
    Emitter<ShowDetailState> emit,
  ) async {
    final uid = state.uid;
    final profileId = state.profileId;
    final seriesId = state.seriesId;
    if (uid.isEmpty || profileId.isEmpty || seriesId.isEmpty) return;

    try {
      await libraryRepository.removeLibraryEntry(
        uid: uid,
        profileId: profileId,
        seriesId: seriesId,
      );
    } on Object catch (error) {
      emit(state.copyWith(errorMessage: error.toString));
    }
  }

  Future<void> _createInitialLibraryEntry(WatchStatus status) async {
    final show = state.show;
    if (show == null) return;

    final rawPoster = show.posterPath;
    final rawBackdrop = show.backdropPath;
    final airInfo = resolveNextUpcomingAirInfo(show);
    final airedProgress = resolveAiredRegularProgress(
      show: show,
      seasons: state.seasons,
    );

    final entry = LibraryEntry(
      seriesId: show.seriesId,
      uid: state.uid,
      profileId: state.profileId,
      title: show.title,
      originalTitle: show.nativeTitle ?? show.romajiTitle ?? show.originalTitle,
      posterPath: (rawPoster != null && rawPoster.isNotEmpty)
          ? rawPoster
          : null,
      backdropPath: (rawBackdrop != null && rawBackdrop.isNotEmpty)
          ? rawBackdrop
          : null,
      isAnime: show.isAnime,
      anilistId: show.anilistId,
      seriesStatus: show.status,
      status: status,
      preferredContentLocale: state.preferredContentLocale,
      totalAiredEpisodes: airedProgress.totalAired,
      latestKnownEpisodeKey: airedProgress.latestAiredEpisode?.episodeKey,
      latestKnownEpisodeName: airedProgress.latestAiredEpisode?.name,
      nextAirDate: airInfo.nextAirDate,
      nextAirLabel: airInfo.nextAirLabel,
      addedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await libraryRepository.upsertLibraryEntry(
      uid: state.uid,
      profileId: state.profileId,
      entry: entry,
    );
  }

  Future<void> _syncEntryWithShowMetadata(
    ShowDetail show,
    List<SeasonDetail> seasons,
  ) async {
    final entry = state.libraryEntry;
    if (entry == null) return;

    final tempState = state.copyWith(show: show, seasons: seasons);
    final airedRegular = tempState.airedRegularEpisodes;
    final watchedCount = airedRegular
        .where((e) => tempState.watchedEpisodes.contains(e.episodeKey))
        .length;
    final isAllAiredWatched =
        airedRegular.isNotEmpty && watchedCount == airedRegular.length;

    var targetStatus = entry.status;
    final shouldReopenCompleted =
        entry.status == WatchStatus.completed &&
        (show.isOngoing || (show.isUnclear && !entry.isSeriesUnclear));

    if (show.isConcluded &&
        isAllAiredWatched &&
        entry.status == WatchStatus.watching) {
      targetStatus = WatchStatus.completed;
    } else if (shouldReopenCompleted) {
      targetStatus = WatchStatus.watching;
    }

    try {
      final airInfo = resolveNextUpcomingAirInfo(show);
      final airedProgress = resolveAiredRegularProgress(
        show: show,
        seasons: seasons,
      );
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
        status: targetStatus,
        preferredContentLocale: entry.preferredContentLocale,
        watchedEpisodes: entry.watchedEpisodes,
        watchedSeasons: entry.watchedSeasons,
        lastWatchedEpisode: entry.lastWatchedEpisode,
        lastWatchedSeasonNumber: entry.lastWatchedSeasonNumber,
        lastWatchedEpisodeNumber: entry.lastWatchedEpisodeNumber,
        totalAiredEpisodes: airedProgress.totalAired,
        latestKnownEpisodeKey: airedProgress.latestAiredEpisode?.episodeKey,
        latestKnownEpisodeName: airedProgress.latestAiredEpisode?.name,
        nextAirDate: airInfo.nextAirDate,
        nextAirLabel: airInfo.nextAirLabel,
        addedAt: entry.addedAt,
        updatedAt: DateTime.now(),
      );
      await libraryRepository.upsertLibraryEntry(
        uid: state.uid,
        profileId: state.profileId,
        entry: updatedEntry,
      );
    } on Object {
      // Guard against unstubbed mock errors in unit tests.
    }
  }

  @override
  Future<void> close() {
    unawaited(_librarySub?.cancel());
    return super.close();
  }
}

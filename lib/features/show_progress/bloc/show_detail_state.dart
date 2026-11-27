part of 'show_detail_bloc.dart';

/// Loading status for the show detail view.
enum ShowDetailStatus {
  /// Initial idle state.
  initial,

  /// Loading show metadata and season episodes.
  loading,

  /// Successfully loaded details and seasons.
  success,

  /// Encountered error loading show or seasons.
  failure,
}

/// State representation for the Show Detail & Episode Progress feature.
final class ShowDetailState extends Equatable {
  /// Creates a [ShowDetailState].
  const new({
    this.status = ShowDetailStatus.initial,
    this.seriesId = '',
    this.uid = '',
    this.profileId = '',
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
    this.show,
    this.seasons = const [],
    this.libraryEntry,
    this.errorMessage,
    this.pendingBulkEpisode,
    this.pendingBulkEpisodeKeys = const [],
    this.isBulkActionLoading = false,
  });

  /// Current loading status.
  final ShowDetailStatus status;

  /// Target TMDB series ID.
  final String seriesId;

  /// User Auth UID.
  final String uid;

  /// Active household profile ID.
  final String profileId;

  /// Preferred content locale code.
  final String preferredContentLocale;

  /// Target watch region for watch provider badges.
  final String watchRegion;

  /// Fetched domain [ShowDetail] metadata.
  final ShowDetail? show;

  /// Full list of loaded [SeasonDetail] objects.
  final List<SeasonDetail> seasons;

  /// Personal [LibraryEntry] for this profile, if tracked.
  final LibraryEntry? libraryEntry;

  /// Optional error message on failure.
  final String? errorMessage;

  /// Pending target episode awaiting confirmation in bulk catch-up sheet.
  final EpisodeItem? pendingBulkEpisode;

  /// List of episode keys that will be marked watched on bulk confirm.
  final List<String> pendingBulkEpisodeKeys;

  /// Whether a bulk mutation is currently executing.
  final bool isBulkActionLoading;

  /// Whether this show is saved in the user's personal library.
  bool get isInLibrary => libraryEntry != null;

  /// Current [WatchStatus] if saved in personal library.
  WatchStatus? get watchStatus => libraryEntry?.status;

  /// Set of watched episode keys (e.g. `{'S1E1', 'S1E2'}`).
  Set<String> get watchedEpisodes =>
      libraryEntry?.watchedEpisodes ?? const <String>{};

  /// Whether an episode has aired based on broadcast date, AniList next-airing
  /// schedule (for single-season anime), or concluded series fallback.
  bool isEpisodeAired(EpisodeItem episode) {
    if (episode.seasonNumber == 0) {
      return episode.isAired(
        treatAsAiredIfMissingDate: show?.isConcluded ?? false,
      );
    }
    final regularSeasonsCount = seasons.where((s) => s.seasonNumber > 0).length;
    return isRegularEpisodeAired(
      episode: episode,
      show: show,
      regularSeasonsCount: regularSeasonsCount == 0 ? 1 : regularSeasonsCount,
    );
  }

  /// All regular season episodes (seasonNumber > 0) that have already aired.
  List<EpisodeItem> get airedRegularEpisodes => seasons
      .where((s) => s.seasonNumber > 0)
      .expand((s) => s.episodes)
      .where(isEpisodeAired)
      .toList();

  /// Total count of watched episodes overall.
  int get totalWatchedEpisodesCount => watchedEpisodes.length;

  /// Total count of known aired regular episodes.
  int get totalAiredEpisodesCount {
    if (seasons.isNotEmpty) {
      return airedRegularEpisodes.length;
    }
    final currentShow = show;
    if (currentShow != null &&
        currentShow.lastEpisodeToAir == null &&
        currentShow.nextEpisodeToAir != null) {
      return 0;
    }
    return currentShow?.numberOfEpisodes ?? 0;
  }

  /// Total count of watched aired regular episodes.
  int get watchedRegularEpisodesCount {
    if (seasons.isNotEmpty) {
      return airedRegularEpisodes
          .where((e) => watchedEpisodes.contains(e.episodeKey))
          .length;
    }
    return countWatchedRegularEpisodes(watchedEpisodes);
  }

  /// Progress fraction from 0.0 to 1.0 based on aired regular episodes.
  double get progressFraction {
    if (totalAiredEpisodesCount > 0) {
      return (watchedRegularEpisodesCount / totalAiredEpisodesCount).clamp(
        0.0,
        1.0,
      );
    }
    return 0;
  }

  /// Integer progress percentage (0 to 100).
  int get progressPercentage => (progressFraction * 100).round();

  /// Flat list of all episodes across all seasons in canonical order.
  List<EpisodeItem> get flatEpisodes {
    final sortedSeasons = [...seasons]
      ..sort((a, b) => a.seasonNumber.compareTo(b.seasonNumber));
    return sortedSeasons.expand((s) => s.episodes).toList();
  }

  /// The first season number containing unwatched episodes.
  ///
  /// Prefers regular seasons (`seasonNumber > 0`) first so shows with unwatched
  /// Specials (`seasonNumber == 0`) expand the active regular season first.
  int get firstUnwatchedSeasonNumber {
    final sortedSeasons = [...seasons]
      ..sort((a, b) => a.seasonNumber.compareTo(b.seasonNumber));

    final regularSeasons = sortedSeasons.where((s) => s.seasonNumber > 0);
    for (final season in regularSeasons) {
      if (season.episodes.any(
        (e) => isEpisodeAired(e) && !watchedEpisodes.contains(e.episodeKey),
      )) {
        return season.seasonNumber;
      }
    }

    for (final season in sortedSeasons) {
      if (season.episodes.any(
        (e) => isEpisodeAired(e) && !watchedEpisodes.contains(e.episodeKey),
      )) {
        return season.seasonNumber;
      }
    }

    if (regularSeasons.isNotEmpty) return regularSeasons.first.seasonNumber;
    return sortedSeasons.isNotEmpty ? sortedSeasons.first.seasonNumber : 1;
  }

  /// Next unwatched episode in canonical viewing order (considering only
  /// aired episodes).
  EpisodeItem? get nextUnwatchedEpisode {
    final sortedSeasons = [...seasons]
      ..sort((a, b) => a.seasonNumber.compareTo(b.seasonNumber));

    // Prefer regular seasons (1..) first, fallback to Specials (0)
    final regularSeasons = sortedSeasons
        .where((s) => s.seasonNumber > 0)
        .toList();
    for (final season in regularSeasons) {
      for (final episode in season.episodes) {
        if (isEpisodeAired(episode) &&
            !watchedEpisodes.contains(episode.episodeKey)) {
          return episode;
        }
      }
    }

    final specials = sortedSeasons.where((s) => s.seasonNumber == 0).toList();
    for (final season in specials) {
      for (final episode in season.episodes) {
        if (isEpisodeAired(episode) &&
            !watchedEpisodes.contains(episode.episodeKey)) {
          return episode;
        }
      }
    }

    return null;
  }

  /// Copies this [ShowDetailState] with updated fields.
  ShowDetailState copyWith({
    ShowDetailStatus? status,
    String? seriesId,
    String? uid,
    String? profileId,
    String? preferredContentLocale,
    String? watchRegion,
    ShowDetail? show,
    List<SeasonDetail>? seasons,
    LibraryEntry? Function()? libraryEntry,
    String? Function()? errorMessage,
    EpisodeItem? Function()? pendingBulkEpisode,
    List<String>? pendingBulkEpisodeKeys,
    bool? isBulkActionLoading,
  }) {
    return ShowDetailState(
      status: status ?? this.status,
      seriesId: seriesId ?? this.seriesId,
      uid: uid ?? this.uid,
      profileId: profileId ?? this.profileId,
      preferredContentLocale:
          preferredContentLocale ?? this.preferredContentLocale,
      watchRegion: watchRegion ?? this.watchRegion,
      show: show ?? this.show,
      seasons: seasons ?? this.seasons,
      libraryEntry: libraryEntry != null ? libraryEntry() : this.libraryEntry,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      pendingBulkEpisode: pendingBulkEpisode != null
          ? pendingBulkEpisode()
          : this.pendingBulkEpisode,
      pendingBulkEpisodeKeys:
          pendingBulkEpisodeKeys ?? this.pendingBulkEpisodeKeys,
      isBulkActionLoading: isBulkActionLoading ?? this.isBulkActionLoading,
    );
  }

  @override
  List<Object?> get props => [
    status,
    seriesId,
    uid,
    profileId,
    preferredContentLocale,
    watchRegion,
    show,
    seasons,
    libraryEntry,
    errorMessage,
    pendingBulkEpisode,
    pendingBulkEpisodeKeys,
    isBulkActionLoading,
  ];
}

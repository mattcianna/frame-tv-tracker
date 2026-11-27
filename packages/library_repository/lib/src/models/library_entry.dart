import 'package:equatable/equatable.dart';
import 'package:firestore_library_client/firestore_library_client.dart';

/// {@template library_entry}
/// Domain representation of a TV series or anime tracked in a user profile's
/// personal library.
/// {@endtemplate}
class LibraryEntry extends Equatable {
  /// {@macro library_entry}
  const new({
    required this.seriesId,
    required this.uid,
    required this.profileId,
    required this.title,
    required this.status,
    required this.preferredContentLocale,
    required this.addedAt,
    required this.updatedAt,
    this.originalTitle,
    this.posterPath,
    this.backdropPath,
    this.isAnime = false,
    this.anilistId,
    this.seriesStatus,
    this.watchedEpisodes = const <String>{},
    this.watchedSeasons = const [],
    this.lastWatchedEpisode,
    this.lastWatchedSeasonNumber,
    this.lastWatchedEpisodeNumber,
    this.latestKnownEpisodeKey,
    this.latestKnownEpisodeName,
    this.totalAiredEpisodes,
    this.nextAirDate,
    this.nextAirLabel,
  });

  /// Factory constructor to map from a data layer [LibrarySeriesRecord].
  factory fromRecord(LibrarySeriesRecord record) {
    return LibraryEntry(
      seriesId: record.seriesId,
      uid: record.uid,
      profileId: record.profileId,
      title: record.title,
      originalTitle: record.originalTitle,
      posterPath: record.posterPath,
      backdropPath: record.backdropPath,
      isAnime: record.isAnime,
      anilistId: record.anilistId,
      seriesStatus: record.seriesStatus,
      status: WatchStatus.fromFirestore(record.status),
      preferredContentLocale: record.preferredContentLocale,
      watchedEpisodes: record.watchedEpisodes.toSet(),
      watchedSeasons: record.watchedSeasons,
      lastWatchedEpisode: record.lastWatchedEpisode,
      lastWatchedSeasonNumber: record.lastWatchedSeasonNumber,
      lastWatchedEpisodeNumber: record.lastWatchedEpisodeNumber,
      latestKnownEpisodeKey: record.latestKnownEpisodeKey,
      latestKnownEpisodeName: record.latestKnownEpisodeName,
      totalAiredEpisodes: record.totalAiredEpisodes,
      nextAirDate: record.nextAirDate,
      nextAirLabel: record.nextAirLabel,
      addedAt: record.addedAt,
      updatedAt: record.updatedAt,
    );
  }

  /// Immutable TMDB TV show identifier.
  final String seriesId;

  /// User Auth UID who owns this entry.
  final String uid;

  /// Household profile ID where this entry is tracked.
  final String profileId;

  /// Series primary localized title.
  final String title;

  /// Series original title in source language.
  final String? originalTitle;

  /// Relative TMDB poster image path.
  final String? posterPath;

  /// Relative TMDB backdrop image path.
  final String? backdropPath;

  /// Whether this entry is identified as anime.
  final bool isAnime;

  /// AniList media ID if enriched.
  final int? anilistId;

  /// Production / broadcast status string from TMDB (e.g. `'Ended'`,
  /// `'Returning Series'`).
  final String? seriesStatus;

  /// Current watch status.
  final WatchStatus status;

  /// Denormalized content locale code (e.g. `'en-US'`).
  final String preferredContentLocale;

  /// Set of watched episode keys (e.g. `{'S1E1', 'S1E2'}`).
  final Set<String> watchedEpisodes;

  /// List of completed season numbers as strings (e.g. `['1', '2']`).
  final List<String> watchedSeasons;

  /// Last watched episode key (e.g. `'S1E2'`).
  final String? lastWatchedEpisode;

  /// Season number of last watched episode.
  final int? lastWatchedSeasonNumber;

  /// Episode number of last watched episode.
  final int? lastWatchedEpisodeNumber;

  /// Latest known aired episode key (e.g. `'S2E4'`).
  final String? latestKnownEpisodeKey;

  /// Latest known aired episode title.
  final String? latestKnownEpisodeName;

  /// Total count of aired episodes for progress tracking.
  final int? totalAiredEpisodes;

  /// Next episode air date (ISO date string or human readable).
  final String? nextAirDate;

  /// Optional formatted countdown label or episode descriptor for next airing
  /// (e.g. `'S2E1'`, `'Tomorrow'`).
  final String? nextAirLabel;

  /// Timestamp when this series was added to the library (immutable).
  final DateTime addedAt;

  /// Last modification timestamp.
  final DateTime updatedAt;

  /// Whether a given [episodeKey] (e.g. `'S1E1'`) is marked watched.
  bool isEpisodeWatched(String episodeKey) =>
      watchedEpisodes.contains(episodeKey);

  /// Whether an entire season by [seasonNumber] (e.g. `'1'`) is marked watched.
  bool isSeasonWatched(String seasonNumber) =>
      watchedSeasons.contains(seasonNumber);

  /// Whether the series has officially concluded (e.g. `'Ended'` or
  /// `'Canceled'`).
  bool get isSeriesConcluded =>
      seriesStatus == 'Ended' || seriesStatus == 'Canceled';

  /// Whether the future of the series is unannounced or uncertain (e.g.
  /// `'Unclear'`).
  bool get isSeriesUnclear => seriesStatus == 'Unclear';

  /// Whether the series is ongoing and actively producing or returning
  /// (e.g. `'Returning Series'`, `'In Production'`, `'Planned'`, or `'Pilot'`).
  bool get isSeriesOngoing =>
      seriesStatus == 'Returning Series' ||
      seriesStatus == 'In Production' ||
      seriesStatus == 'Planned' ||
      seriesStatus == 'Pilot';

  /// Converts this domain entry into a data layer [LibrarySeriesRecord].
  LibrarySeriesRecord toRecord() {
    return LibrarySeriesRecord(
      seriesId: seriesId,
      uid: uid,
      profileId: profileId,
      title: title,
      originalTitle: originalTitle,
      posterPath: posterPath,
      backdropPath: backdropPath,
      isAnime: isAnime,
      anilistId: anilistId,
      seriesStatus: seriesStatus,
      status: status.firestoreValue,
      preferredContentLocale: preferredContentLocale,
      watchedEpisodes: watchedEpisodes.toList(),
      watchedSeasons: watchedSeasons,
      lastWatchedEpisode: lastWatchedEpisode,
      lastWatchedSeasonNumber: lastWatchedSeasonNumber,
      lastWatchedEpisodeNumber: lastWatchedEpisodeNumber,
      latestKnownEpisodeKey: latestKnownEpisodeKey,
      latestKnownEpisodeName: latestKnownEpisodeName,
      totalAiredEpisodes: totalAiredEpisodes,
      nextAirDate: nextAirDate,
      nextAirLabel: nextAirLabel,
      addedAt: addedAt,
      updatedAt: updatedAt,
    );
  }

  /// Copies this [LibraryEntry] with optional updated fields.
  LibraryEntry copyWith({
    String? seriesId,
    String? uid,
    String? profileId,
    String? title,
    String? originalTitle,
    String? posterPath,
    String? backdropPath,
    bool? isAnime,
    int? anilistId,
    String? seriesStatus,
    WatchStatus? status,
    String? preferredContentLocale,
    Set<String>? watchedEpisodes,
    List<String>? watchedSeasons,
    String? lastWatchedEpisode,
    int? lastWatchedSeasonNumber,
    int? lastWatchedEpisodeNumber,
    String? latestKnownEpisodeKey,
    String? latestKnownEpisodeName,
    int? totalAiredEpisodes,
    String? nextAirDate,
    String? nextAirLabel,
    DateTime? addedAt,
    DateTime? updatedAt,
  }) {
    return LibraryEntry(
      seriesId: seriesId ?? this.seriesId,
      uid: uid ?? this.uid,
      profileId: profileId ?? this.profileId,
      title: title ?? this.title,
      originalTitle: originalTitle ?? this.originalTitle,
      posterPath: posterPath ?? this.posterPath,
      backdropPath: backdropPath ?? this.backdropPath,
      isAnime: isAnime ?? this.isAnime,
      anilistId: anilistId ?? this.anilistId,
      seriesStatus: seriesStatus ?? this.seriesStatus,
      status: status ?? this.status,
      preferredContentLocale:
          preferredContentLocale ?? this.preferredContentLocale,
      watchedEpisodes: watchedEpisodes ?? this.watchedEpisodes,
      watchedSeasons: watchedSeasons ?? this.watchedSeasons,
      lastWatchedEpisode: lastWatchedEpisode ?? this.lastWatchedEpisode,
      lastWatchedSeasonNumber:
          lastWatchedSeasonNumber ?? this.lastWatchedSeasonNumber,
      lastWatchedEpisodeNumber:
          lastWatchedEpisodeNumber ?? this.lastWatchedEpisodeNumber,
      latestKnownEpisodeKey:
          latestKnownEpisodeKey ?? this.latestKnownEpisodeKey,
      latestKnownEpisodeName:
          latestKnownEpisodeName ?? this.latestKnownEpisodeName,
      totalAiredEpisodes: totalAiredEpisodes ?? this.totalAiredEpisodes,
      nextAirDate: nextAirDate ?? this.nextAirDate,
      nextAirLabel: nextAirLabel ?? this.nextAirLabel,
      addedAt: addedAt ?? this.addedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    seriesId,
    uid,
    profileId,
    title,
    originalTitle,
    posterPath,
    backdropPath,
    isAnime,
    anilistId,
    seriesStatus,
    status,
    preferredContentLocale,
    watchedEpisodes,
    watchedSeasons,
    lastWatchedEpisode,
    lastWatchedSeasonNumber,
    lastWatchedEpisodeNumber,
    latestKnownEpisodeKey,
    latestKnownEpisodeName,
    totalAiredEpisodes,
    nextAirDate,
    nextAirLabel,
    addedAt,
    updatedAt,
  ];
}

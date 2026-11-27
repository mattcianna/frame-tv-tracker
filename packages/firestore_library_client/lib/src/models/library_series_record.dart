import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';
import 'package:firestore_library_client/src/models/watch_status.dart';

/// {@template library_series_record}
/// Personal library entry record representing
/// `users/{uid}/profiles/{profileId}/library/{seriesId}`.
/// {@endtemplate}
class LibrarySeriesRecord extends Equatable {
  /// {@macro library_series_record}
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
    this.watchedEpisodes = const [],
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

  /// Creates a [LibrarySeriesRecord] from a Firestore [DocumentSnapshot].
  factory fromDocument(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return LibrarySeriesRecord.fromMap(data, seriesId: snapshot.id);
  }

  /// Deserializes a [LibrarySeriesRecord] from a raw map.
  factory fromMap(
    Map<String, dynamic> map, {
    String? seriesId,
    String? uid,
    String? profileId,
  }) {
    DateTime parseDateTime(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    List<String> parseStringList(dynamic value) {
      if (value is List) {
        return value.map((e) => e.toString()).toList();
      }
      return const [];
    }

    return LibrarySeriesRecord(
      seriesId: (map['seriesId'] as String?) ?? seriesId ?? '',
      uid: (map['uid'] as String?) ?? uid ?? '',
      profileId: (map['profileId'] as String?) ?? profileId ?? '',
      title: (map['title'] as String?) ?? '',
      originalTitle: map['originalTitle'] as String?,
      posterPath: map['posterPath'] as String?,
      backdropPath: map['backdropPath'] as String?,
      isAnime: (map['isAnime'] as bool?) ?? false,
      anilistId: (map['anilistId'] as num?)?.toInt(),
      seriesStatus: map['seriesStatus'] as String?,
      status:
          (map['status'] as String?) ?? WatchStatus.planToWatch.firestoreValue,
      preferredContentLocale:
          (map['preferredContentLocale'] as String?) ?? 'en-US',
      watchedEpisodes: parseStringList(map['watchedEpisodes']),
      watchedSeasons: parseStringList(map['watchedSeasons']),
      lastWatchedEpisode: map['lastWatchedEpisode'] as String?,
      lastWatchedSeasonNumber: (map['lastWatchedSeasonNumber'] as num?)
          ?.toInt(),
      lastWatchedEpisodeNumber: (map['lastWatchedEpisodeNumber'] as num?)
          ?.toInt(),
      latestKnownEpisodeKey: map['latestKnownEpisodeKey'] as String?,
      latestKnownEpisodeName: map['latestKnownEpisodeName'] as String?,
      totalAiredEpisodes: (map['totalAiredEpisodes'] as num?)?.toInt(),
      nextAirDate: map['nextAirDate'] as String?,
      nextAirLabel: map['nextAirLabel'] as String?,
      addedAt: parseDateTime(map['addedAt']),
      updatedAt: parseDateTime(map['updatedAt']),
    );
  }

  /// Immutable TMDB TV show identifier matching the document ID.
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

  /// Whether this entry is identified as Anime.
  final bool isAnime;

  /// AniList media ID if enriched.
  final int? anilistId;

  /// Production air status of the series
  /// (e.g. `'Returning Series'`, `'Ended'`).
  final String? seriesStatus;

  /// Watch status string (`'Watching'`, `'Plan to Watch'`, etc.).
  final String status;

  /// Denormalized content locale code (e.g. `'en-US'`).
  final String preferredContentLocale;

  /// List of watched episode keys (e.g. `['S1E1', 'S1E2']`).
  final List<String> watchedEpisodes;

  /// List of completed season numbers as strings (e.g. `['1', '2']`).
  final List<String> watchedSeasons;

  /// Last watched episode key (e.g. `'S1E2'`).
  final String? lastWatchedEpisode;

  /// Season number of last watched episode.
  final int? lastWatchedSeasonNumber;

  /// Episode number of last watched episode.
  final int? lastWatchedEpisodeNumber;

  /// Latest known released episode key (e.g. `'S2E4'`).
  final String? latestKnownEpisodeKey;

  /// Latest known released episode name.
  final String? latestKnownEpisodeName;

  /// Total count of aired episodes.
  final int? totalAiredEpisodes;

  /// Air date string of next upcoming episode (e.g. `'2026-12-01'`).
  final String? nextAirDate;

  /// Short episode or season label for next upcoming air (e.g. `'S2E5'`).
  final String? nextAirLabel;

  /// Timestamp when series was added to library (immutable).
  final DateTime addedAt;

  /// Last modification timestamp.
  final DateTime updatedAt;

  /// Typed [WatchStatus] enum parsed from [status].
  WatchStatus get watchStatus => WatchStatus.fromFirestore(status);

  /// Whether the series has finished airing or was canceled.
  bool get isSeriesConcluded =>
      seriesStatus == 'Ended' || seriesStatus == 'Canceled';

  /// Whether the series air status is unclear or undetermined.
  bool get isSeriesUnclear => seriesStatus == 'Unclear';

  /// Whether the series is ongoing, returning, or planned.
  bool get isSeriesOngoing =>
      seriesStatus == 'Returning Series' ||
      seriesStatus == 'In Production' ||
      seriesStatus == 'Planned' ||
      seriesStatus == 'Pilot';

  /// Serializes this record into a Firestore document map.
  Map<String, dynamic> toMap() {
    return {
      'seriesId': seriesId,
      'uid': uid,
      'profileId': profileId,
      'title': title,
      'originalTitle': originalTitle,
      'posterPath': posterPath,
      'backdropPath': backdropPath,
      'isAnime': isAnime,
      'anilistId': anilistId,
      'seriesStatus': seriesStatus,
      'status': status,
      'preferredContentLocale': preferredContentLocale,
      'watchedEpisodes': watchedEpisodes,
      'watchedSeasons': watchedSeasons,
      'lastWatchedEpisode': lastWatchedEpisode,
      'lastWatchedSeasonNumber': lastWatchedSeasonNumber,
      'lastWatchedEpisodeNumber': lastWatchedEpisodeNumber,
      'latestKnownEpisodeKey': latestKnownEpisodeKey,
      'latestKnownEpisodeName': latestKnownEpisodeName,
      'totalAiredEpisodes': totalAiredEpisodes,
      'nextAirDate': nextAirDate,
      'nextAirLabel': nextAirLabel,
      'addedAt': Timestamp.fromDate(addedAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Copies this record with modified fields.
  LibrarySeriesRecord copyWith({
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
    String? status,
    String? preferredContentLocale,
    List<String>? watchedEpisodes,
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
    return LibrarySeriesRecord(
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

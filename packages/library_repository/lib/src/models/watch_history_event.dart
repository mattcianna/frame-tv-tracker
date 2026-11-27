import 'package:equatable/equatable.dart';
import 'package:firestore_library_client/firestore_library_client.dart';

/// {@template watch_history_event}
/// Domain representation of an immutable watch history audit event.
/// {@endtemplate}
class WatchHistoryEvent extends Equatable {
  /// {@macro watch_history_event}
  const new({
    required this.eventId,
    required this.uid,
    required this.profileId,
    required this.seriesId,
    required this.seriesTitle,
    required this.actionType,
    required this.episodeKeys,
    required this.episodesCount,
    required this.timestamp,
    this.posterPath,
    this.isAnime = false,
    this.seasonNumber,
  });

  /// Factory constructor to map from a data layer [WatchHistoryRecord].
  factory fromRecord(WatchHistoryRecord record) {
    return WatchHistoryEvent(
      eventId: record.eventId,
      uid: record.uid,
      profileId: record.profileId,
      seriesId: record.seriesId,
      seriesTitle: record.seriesTitle,
      posterPath: record.posterPath,
      isAnime: record.isAnime,
      actionType: record.action,
      episodeKeys: record.episodeKeys,
      seasonNumber: record.seasonNumber,
      episodesCount: record.episodesCount,
      timestamp: record.timestamp,
    );
  }

  /// Unique event ID matching the Firestore document ID.
  final String eventId;

  /// User Auth UID who triggered the action.
  final String uid;

  /// Household profile ID where this event occurred.
  final String profileId;

  /// TMDB TV show identifier.
  final String seriesId;

  /// Title of the series at the time of the event.
  final String seriesTitle;

  /// Relative TMDB poster image path.
  final String? posterPath;

  /// Whether this entry is identified as anime.
  final bool isAnime;

  /// Typed progress action type.
  final WatchHistoryActionType actionType;

  /// List of episode keys marked in this event.
  final List<String> episodeKeys;

  /// Season number if [actionType] is [WatchHistoryActionType.seasonWatched].
  final String? seasonNumber;

  /// Total count of episode keys marked in this event.
  final int episodesCount;

  /// Timestamp when event occurred (immutable).
  final DateTime timestamp;

  /// Converts this domain event into a data layer [WatchHistoryRecord].
  WatchHistoryRecord toRecord() {
    return WatchHistoryRecord(
      eventId: eventId,
      uid: uid,
      profileId: profileId,
      seriesId: seriesId,
      seriesTitle: seriesTitle,
      posterPath: posterPath,
      isAnime: isAnime,
      actionType: actionType.value,
      episodeKeys: episodeKeys,
      seasonNumber: seasonNumber,
      episodesCount: episodesCount,
      timestamp: timestamp,
    );
  }

  /// Copies this [WatchHistoryEvent] with optional updated fields.
  WatchHistoryEvent copyWith({
    String? eventId,
    String? uid,
    String? profileId,
    String? seriesId,
    String? seriesTitle,
    String? posterPath,
    bool? isAnime,
    WatchHistoryActionType? actionType,
    List<String>? episodeKeys,
    String? seasonNumber,
    int? episodesCount,
    DateTime? timestamp,
  }) {
    return WatchHistoryEvent(
      eventId: eventId ?? this.eventId,
      uid: uid ?? this.uid,
      profileId: profileId ?? this.profileId,
      seriesId: seriesId ?? this.seriesId,
      seriesTitle: seriesTitle ?? this.seriesTitle,
      posterPath: posterPath ?? this.posterPath,
      isAnime: isAnime ?? this.isAnime,
      actionType: actionType ?? this.actionType,
      episodeKeys: episodeKeys ?? this.episodeKeys,
      seasonNumber: seasonNumber ?? this.seasonNumber,
      episodesCount: episodesCount ?? this.episodesCount,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  @override
  List<Object?> get props => [
    eventId,
    uid,
    profileId,
    seriesId,
    seriesTitle,
    posterPath,
    isAnime,
    actionType,
    episodeKeys,
    seasonNumber,
    episodesCount,
    timestamp,
  ];
}

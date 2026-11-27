import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// {@template watch_history_action_type}
/// Discriminator for watch history event types.
/// {@endtemplate}
enum WatchHistoryActionType {
  /// Individual episode watched.
  episodeWatched('episode_watched'),

  /// Entire season marked as watched.
  seasonWatched('season_watched'),

  /// Bulk previous episodes up to a target marked as watched.
  bulkPreviousWatched('bulk_previous_watched');

  /// {@macro watch_history_action_type}
  new(this.value);

  /// String value saved to Cloud Firestore.
  final String value;

  /// Parses a [WatchHistoryActionType] from string.
  static WatchHistoryActionType fromValue(String? val) {
    return WatchHistoryActionType.values.firstWhere(
      (e) => e.value == val,
      orElse: () => WatchHistoryActionType.episodeWatched,
    );
  }
}

/// {@template watch_history_record}
/// Append-only immutable watch history event representing
/// `users/{uid}/profiles/{profileId}/watch_history/{eventId}`.
/// {@endtemplate}
class WatchHistoryRecord extends Equatable {
  /// {@macro watch_history_record}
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

  /// Creates a [WatchHistoryRecord] from a Firestore [DocumentSnapshot].
  factory fromDocument(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return WatchHistoryRecord.fromMap(data, eventId: snapshot.id);
  }

  /// Deserializes a [WatchHistoryRecord] from a raw map.
  factory fromMap(
    Map<String, dynamic> map, {
    String? eventId,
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

    final episodes = parseStringList(map['episodeKeys']);
    final count = (map['episodesCount'] as num?)?.toInt() ?? episodes.length;

    return WatchHistoryRecord(
      eventId: (map['eventId'] as String?) ?? eventId ?? '',
      uid: (map['uid'] as String?) ?? uid ?? '',
      profileId: (map['profileId'] as String?) ?? profileId ?? '',
      seriesId: (map['seriesId'] as String?) ?? '',
      seriesTitle: (map['seriesTitle'] as String?) ?? '',
      posterPath: map['posterPath'] as String?,
      isAnime: (map['isAnime'] as bool?) ?? false,
      actionType:
          (map['actionType'] as String?) ??
          WatchHistoryActionType.episodeWatched.value,
      episodeKeys: episodes,
      seasonNumber: map['seasonNumber'] as String?,
      episodesCount: count,
      timestamp: parseDateTime(map['timestamp']),
    );
  }

  /// Unique event ID matching the document ID.
  final String eventId;

  /// User Auth UID who triggered the action.
  final String uid;

  /// Household profile ID where the action was recorded.
  final String profileId;

  /// TMDB TV ID of the series.
  final String seriesId;

  /// Snapshot of series title at the time of the event.
  final String seriesTitle;

  /// Snapshot of series poster path.
  final String? posterPath;

  /// Whether the series was identified as anime.
  final bool isAnime;

  /// Action discriminator (`'episode_watched'`, etc.).
  final String actionType;

  /// List of episode keys marked in this event (e.g. `['S1E1']`).
  final List<String> episodeKeys;

  /// Season number if [actionType] is `'season_watched'`.
  final String? seasonNumber;

  /// Total count of episode keys marked in this event.
  final int episodesCount;

  /// Timestamp when event occurred (immutable).
  final DateTime timestamp;

  /// Typed [WatchHistoryActionType] enum parsed from [actionType].
  WatchHistoryActionType get action =>
      WatchHistoryActionType.fromValue(actionType);

  /// Serializes this record into a Firestore document map.
  Map<String, dynamic> toMap() {
    return {
      'eventId': eventId,
      'uid': uid,
      'profileId': profileId,
      'seriesId': seriesId,
      'seriesTitle': seriesTitle,
      'posterPath': posterPath,
      'isAnime': isAnime,
      'actionType': actionType,
      'episodeKeys': episodeKeys,
      'seasonNumber': seasonNumber,
      'episodesCount': episodesCount,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// Copies this record with modified fields.
  WatchHistoryRecord copyWith({
    String? eventId,
    String? uid,
    String? profileId,
    String? seriesId,
    String? seriesTitle,
    String? posterPath,
    bool? isAnime,
    String? actionType,
    List<String>? episodeKeys,
    String? seasonNumber,
    int? episodesCount,
    DateTime? timestamp,
  }) {
    return WatchHistoryRecord(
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

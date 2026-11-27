import 'package:equatable/equatable.dart';
import 'package:tmdb_api_client/src/models/tmdb_episode.dart';

/// Summary of an alternative TMDB episode ordering group for a TV series.
///
/// TMDB Type 6 (`"TV"` / `"Seasons"`) is commonly used to split anime that are
/// collapsed into a single TMDB Season 1 back into their broadcast seasons.
class TmdbEpisodeGroupSummary extends Equatable {
  /// Creates a [TmdbEpisodeGroupSummary].
  const new({
    required this.id,
    required this.name,
    required this.type,
    this.groupCount = 0,
    this.episodeCount = 0,
  });

  /// Deserializes a [TmdbEpisodeGroupSummary] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbEpisodeGroupSummary(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: (json['type'] as num?)?.toInt() ?? 0,
      groupCount: (json['group_count'] as num?)?.toInt() ?? 0,
      episodeCount: (json['episode_count'] as num?)?.toInt() ?? 0,
    );
  }

  /// TMDB Type identifier for TV season episode groups.
  static const int tvType = 6;

  /// TMDB episode group identifier.
  final String id;

  /// Group display title (e.g. "Seasons").
  final String name;

  /// TMDB group type (6 = TV / Seasons).
  final int type;

  /// Total number of sub-groups (seasons) contained.
  final int groupCount;

  /// Total number of episodes referenced across all groups.
  final int episodeCount;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'group_count': groupCount,
    'episode_count': episodeCount,
  };

  @override
  List<Object?> get props => [id, name, type, groupCount, episodeCount];
}

/// A single sub-group (season) inside a [TmdbEpisodeGroupDetail].
class TmdbEpisodeGroupSeason extends Equatable {
  /// Creates a [TmdbEpisodeGroupSeason].
  const new({
    required this.id,
    required this.name,
    required this.order,
    this.locked = false,
    this.episodes = const [],
  });

  /// Deserializes a [TmdbEpisodeGroupSeason] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawEpisodes = json['episodes'];
    final episodes = rawEpisodes is List
        ? rawEpisodes
              .whereType<Map<String, dynamic>>()
              .map(TmdbEpisode.fromJson)
              .toList()
        : <TmdbEpisode>[];

    return TmdbEpisodeGroupSeason(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
      locked: json['locked'] as bool? ?? false,
      episodes: episodes,
    );
  }

  /// TMDB season group identifier.
  final String id;

  /// Season group name (e.g. "Season 2").
  final String name;

  /// Ordinal position (0 for Specials, 1, 2, ... for regular seasons).
  final int order;

  /// Whether TMDB moderators have locked this group.
  final bool locked;

  /// Episodes assigned to this season group, carrying canonical TMDB
  /// coordinates.
  final List<TmdbEpisode> episodes;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'order': order,
    'locked': locked,
    'episodes': episodes.map((e) => e.toJson()).toList(),
  };

  @override
  List<Object?> get props => [id, name, order, locked, episodes];
}

/// Complete episode group structure returned by `/tv/episode_group/{id}`.
class TmdbEpisodeGroupDetail extends Equatable {
  /// Creates a [TmdbEpisodeGroupDetail].
  const new({
    required this.id,
    required this.name,
    required this.type,
    this.groupCount = 0,
    this.episodeCount = 0,
    this.groups = const [],
  });

  /// Deserializes a [TmdbEpisodeGroupDetail] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawGroups = json['groups'];
    final groups = rawGroups is List
        ? rawGroups
              .whereType<Map<String, dynamic>>()
              .map(TmdbEpisodeGroupSeason.fromJson)
              .toList()
        : <TmdbEpisodeGroupSeason>[];

    return TmdbEpisodeGroupDetail(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      type: (json['type'] as num?)?.toInt() ?? 0,
      groupCount: (json['group_count'] as num?)?.toInt() ?? 0,
      episodeCount: (json['episode_count'] as num?)?.toInt() ?? 0,
      groups: groups,
    );
  }

  /// TMDB episode group identifier.
  final String id;

  /// Episode group name (e.g. "Seasons").
  final String name;

  /// TMDB group type (6 = TV / Seasons).
  final int type;

  /// Total group count.
  final int groupCount;

  /// Total episode count across groups.
  final int episodeCount;

  /// Sub-groups (seasons) belonging to this episode group.
  final List<TmdbEpisodeGroupSeason> groups;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'group_count': groupCount,
    'episode_count': episodeCount,
    'groups': groups.map((g) => g.toJson()).toList(),
  };

  @override
  List<Object?> get props => [id, name, type, groupCount, episodeCount, groups];
}

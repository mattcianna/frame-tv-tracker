import 'package:anime_api_client/src/models/anime_next_airing_episode.dart';
import 'package:anime_api_client/src/models/anime_sequel.dart';
import 'package:equatable/equatable.dart';

/// Enriched anime metadata retrieved from AniList GraphQL or Jikan v4.
class AnimeMetadata extends Equatable {
  /// Creates an [AnimeMetadata].
  const new({
    this.anilistId,
    this.malId,
    this.romajiTitle,
    this.nativeTitle,
    this.englishTitle,
    this.format,
    this.status,
    this.episodes,
    this.meanScore,
    this.studios = const [],
    this.nextAiringEpisode,
    this.sequels = const [],
    this.hasActiveOrUpcomingTvSequel = false,
    this.hasOngoingSourceMaterial = false,
  });

  /// Deserializes an [AnimeMetadata] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawStudios = json['studios'];
    final studios = rawStudios is List
        ? rawStudios.whereType<String>().toList()
        : <String>[];

    final rawNext = json['next_airing_episode'] ?? json['nextAiringEpisode'];
    final nextAiringEpisode = rawNext is Map<String, dynamic>
        ? AnimeNextAiringEpisode.fromJson(rawNext)
        : null;

    final rawSequels = json['sequels'];
    final sequels = rawSequels is List
        ? rawSequels
              .whereType<Map<String, dynamic>>()
              .map(AnimeSequel.fromJson)
              .toList()
        : <AnimeSequel>[];

    final rawAnilistId = json['anilist_id'] ?? json['anilistId'];
    final rawMalId = json['mal_id'] ?? json['malId'];
    final rawRomaji = json['romaji_title'] ?? json['romajiTitle'];
    final rawNative = json['native_title'] ?? json['nativeTitle'];
    final rawEnglish = json['english_title'] ?? json['englishTitle'];
    final rawMeanScore = json['mean_score'] ?? json['meanScore'];

    final rawHasTvSequel =
        json['has_active_or_upcoming_tv_sequel'] ??
        json['hasActiveOrUpcomingTvSequel'];
    final hasActiveOrUpcomingTvSequel = rawHasTvSequel == true;

    final rawHasSource =
        json['has_ongoing_source_material'] ?? json['hasOngoingSourceMaterial'];
    final hasOngoingSourceMaterial = rawHasSource == true;

    return AnimeMetadata(
      anilistId: (rawAnilistId as num?)?.toInt(),
      malId: (rawMalId as num?)?.toInt(),
      romajiTitle: rawRomaji as String?,
      nativeTitle: rawNative as String?,
      englishTitle: rawEnglish as String?,
      format: json['format'] as String?,
      status: json['status'] as String?,
      episodes: (json['episodes'] as num?)?.toInt(),
      meanScore: (rawMeanScore as num?)?.toInt(),
      studios: studios,
      nextAiringEpisode: nextAiringEpisode,
      sequels: sequels,
      hasActiveOrUpcomingTvSequel: hasActiveOrUpcomingTvSequel,
      hasOngoingSourceMaterial: hasOngoingSourceMaterial,
    );
  }

  /// AniList media ID.
  final int? anilistId;

  /// MyAnimeList anime ID.
  final int? malId;

  /// Romaji romanized title.
  final String? romajiTitle;

  /// Native Japanese title (kanji/kana).
  final String? nativeTitle;

  /// English localized title.
  final String? englishTitle;

  /// Format (e.g. "TV", "MOVIE", "OVA", "ONA", "SPECIAL").
  final String? format;

  /// Airing status (e.g. "FINISHED", "RELEASING", "NOT_YET_RELEASED").
  final String? status;

  /// Total episode count.
  final int? episodes;

  /// Community mean score (0 to 100).
  final int? meanScore;

  /// Producing animation studios (e.g. ["Madhouse"]).
  final List<String> studios;

  /// Next episode release schedule if currently airing.
  final AnimeNextAiringEpisode? nextAiringEpisode;

  /// Direct sequel anime entries.
  final List<AnimeSequel> sequels;

  /// Whether any recursive sequel in the franchise is currently releasing
  /// or scheduled to release as a TV or ONA series.
  final bool hasActiveOrUpcomingTvSequel;

  /// Whether any underlying source material (manga/novel adaptation)
  /// is currently actively releasing.
  final bool hasOngoingSourceMaterial;

  /// Convenience getter for all valid AniList IDs among sequels.
  List<int> get sequelIds =>
      sequels.map((s) => s.anilistId).whereType<int>().toList();

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'anilist_id': ?anilistId,
    'mal_id': ?malId,
    'romaji_title': ?romajiTitle,
    'native_title': ?nativeTitle,
    'english_title': ?englishTitle,
    'format': ?format,
    'status': ?status,
    'episodes': ?episodes,
    'mean_score': ?meanScore,
    'studios': studios,
    'next_airing_episode': ?nextAiringEpisode?.toJson(),
    'sequels': sequels.map((s) => s.toJson()).toList(),
    'has_active_or_upcoming_tv_sequel': hasActiveOrUpcomingTvSequel,
    'has_ongoing_source_material': hasOngoingSourceMaterial,
  };

  @override
  List<Object?> get props => [
    anilistId,
    malId,
    romajiTitle,
    nativeTitle,
    englishTitle,
    format,
    status,
    episodes,
    meanScore,
    studios,
    nextAiringEpisode,
    sequels,
    hasActiveOrUpcomingTvSequel,
    hasOngoingSourceMaterial,
  ];
}

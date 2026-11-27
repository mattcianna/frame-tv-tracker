import 'package:equatable/equatable.dart';

/// External IDs linked to a TMDB entity (IMDb, TVDb, Wikidata, etc.).
class TmdbExternalIds extends Equatable {
  /// Creates a [TmdbExternalIds].
  const new({
    this.id,
    this.imdbId,
    this.tvdbId,
    this.freebaseMid,
    this.freebaseId,
    this.tvrageId,
    this.wikidataId,
    this.facebookId,
    this.instagramId,
    this.twitterId,
  });

  /// Deserializes a [TmdbExternalIds] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbExternalIds(
      id: (json['id'] as num?)?.toInt(),
      imdbId: json['imdb_id'] as String?,
      tvdbId: (json['tvdb_id'] as num?)?.toInt(),
      freebaseMid: json['freebase_mid'] as String?,
      freebaseId: json['freebase_id'] as String?,
      tvrageId: (json['tvrage_id'] as num?)?.toInt(),
      wikidataId: json['wikidata_id'] as String?,
      facebookId: json['facebook_id'] as String?,
      instagramId: json['instagram_id'] as String?,
      twitterId: json['twitter_id'] as String?,
    );
  }

  /// TMDB entity ID.
  final int? id;

  /// IMDb ID (e.g. "tt0903747").
  final String? imdbId;

  /// TheTVDB series ID.
  final int? tvdbId;

  /// Freebase MID.
  final String? freebaseMid;

  /// Freebase ID.
  final String? freebaseId;

  /// TVRage ID.
  final int? tvrageId;

  /// Wikidata ID (e.g. "Q1079").
  final String? wikidataId;

  /// Facebook username/ID.
  final String? facebookId;

  /// Instagram username.
  final String? instagramId;

  /// Twitter/X username.
  final String? twitterId;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'imdb_id': imdbId,
    'tvdb_id': tvdbId,
    'freebase_mid': freebaseMid,
    'freebase_id': freebaseId,
    'tvrage_id': tvrageId,
    'wikidata_id': wikidataId,
    'facebook_id': facebookId,
    'instagram_id': instagramId,
    'twitter_id': twitterId,
  };

  @override
  List<Object?> get props => [
    id,
    imdbId,
    tvdbId,
    freebaseMid,
    freebaseId,
    tvrageId,
    wikidataId,
    facebookId,
    instagramId,
    twitterId,
  ];
}

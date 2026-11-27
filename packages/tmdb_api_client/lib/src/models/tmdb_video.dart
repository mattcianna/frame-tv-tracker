import 'package:equatable/equatable.dart';

/// Represents a trailer, teaser, or clip video attached to a TMDB entity.
class TmdbVideo extends Equatable {
  /// Creates a [TmdbVideo].
  const new({
    required this.id,
    required this.key,
    required this.name,
    required this.site,
    required this.type,
    this.official = false,
    this.size,
    this.publishedAt,
  });

  /// Deserializes a [TmdbVideo] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbVideo(
      id: json['id'] as String? ?? '',
      key: json['key'] as String? ?? '',
      name: json['name'] as String? ?? '',
      site: json['site'] as String? ?? '',
      type: json['type'] as String? ?? '',
      official: json['official'] as bool? ?? false,
      size: (json['size'] as num?)?.toInt(),
      publishedAt: json['published_at'] as String?,
    );
  }

  /// TMDB video ID.
  final String id;

  /// Video platform key (e.g. YouTube video ID).
  final String key;

  /// Title or name of the video clip.
  final String name;

  /// Video hosting site (e.g. "YouTube", "Vimeo").
  final String site;

  /// Type of video (e.g. "Trailer", "Teaser", "Featurette").
  final String type;

  /// Whether this is an official studio release.
  final bool official;

  /// Resolution size (e.g. 1080, 720).
  final int? size;

  /// ISO 8601 publication timestamp.
  final String? publishedAt;

  /// Computes YouTube URL if [site] is YouTube and [key] is not empty.
  String? get youtubeUrl => site.toLowerCase() == 'youtube' && key.isNotEmpty
      ? 'https://www.youtube.com/watch?v=$key'
      : null;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'key': key,
    'name': name,
    'site': site,
    'type': type,
    'official': official,
    'size': size,
    'published_at': publishedAt,
  };

  @override
  List<Object?> get props => [
    id,
    key,
    name,
    site,
    type,
    official,
    size,
    publishedAt,
  ];
}

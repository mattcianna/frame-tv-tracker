import 'package:equatable/equatable.dart';

/// Represents a related sequel entry for an anime title.
class AnimeSequel extends Equatable {
  /// Creates an [AnimeSequel].
  const new({required this.title, this.anilistId, this.format, this.status});

  /// Deserializes an [AnimeSequel] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawId = json['anilist_id'] ?? json['anilistId'];
    return AnimeSequel(
      title: json['title'] as String? ?? '',
      anilistId: (rawId as num?)?.toInt(),
      format: json['format'] as String?,
      status: json['status'] as String?,
    );
  }

  /// Title of the sequel (romaji or english).
  final String title;

  /// AniList ID of the sequel if available.
  final int? anilistId;

  /// Format of the sequel (e.g. "TV", "MOVIE", "OVA").
  final String? format;

  /// Airing status of the sequel (e.g. "RELEASING", "NOT_YET_RELEASED",
  /// "FINISHED").
  final String? status;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'title': title,
    'anilist_id': anilistId,
    'format': format,
    'status': status,
  };

  @override
  List<Object?> get props => [title, anilistId, format, status];
}

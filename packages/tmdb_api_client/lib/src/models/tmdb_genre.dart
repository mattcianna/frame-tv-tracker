import 'package:equatable/equatable.dart';

/// Represents a genre in TMDB.
class TmdbGenre extends Equatable {
  /// Creates a [TmdbGenre].
  const new({required this.id, required this.name});

  /// Deserializes a [TmdbGenre] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbGenre(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
    );
  }

  /// TMDB genre ID.
  final int id;

  /// Genre name (e.g. "Animation", "Drama").
  final String name;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  @override
  List<Object?> get props => [id, name];
}

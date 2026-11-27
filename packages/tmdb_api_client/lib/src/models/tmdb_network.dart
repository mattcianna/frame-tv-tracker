import 'package:equatable/equatable.dart';

/// Represents a TV broadcast network in TMDB.
class TmdbNetwork extends Equatable {
  /// Creates a [TmdbNetwork].
  const new({
    required this.id,
    required this.name,
    this.logoPath,
    this.originCountry,
  });

  /// Deserializes a [TmdbNetwork] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbNetwork(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      logoPath: json['logo_path'] as String?,
      originCountry: json['origin_country'] as String?,
    );
  }

  /// TMDB network ID.
  final int id;

  /// Network name (e.g. "HBO", "Tokyo MX").
  final String name;

  /// Logo image path.
  final String? logoPath;

  /// Country of origin.
  final String? originCountry;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'logo_path': logoPath,
    'origin_country': originCountry,
  };

  @override
  List<Object?> get props => [id, name, logoPath, originCountry];
}

import 'package:equatable/equatable.dart';

/// Represents a show creator in TMDB.
class TmdbCreator extends Equatable {
  /// Creates a [TmdbCreator].
  const new({
    required this.id,
    required this.name,
    this.creditId,
    this.profilePath,
    this.gender,
  });

  /// Deserializes a [TmdbCreator] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbCreator(
      id: (json['id'] as num?)?.toInt() ?? 0,
      name: json['name'] as String? ?? '',
      creditId: json['credit_id'] as String?,
      profilePath: json['profile_path'] as String?,
      gender: (json['gender'] as num?)?.toInt(),
    );
  }

  /// Person ID in TMDB.
  final int id;

  /// Creator's full name.
  final String name;

  /// Specific credit ID.
  final String? creditId;

  /// Profile image path.
  final String? profilePath;

  /// Gender indicator.
  final int? gender;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'credit_id': creditId,
    'profile_path': profilePath,
    'gender': gender,
  };

  @override
  List<Object?> get props => [id, name, creditId, profilePath, gender];
}

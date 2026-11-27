import 'package:equatable/equatable.dart';

/// Next scheduled airing episode information for an ongoing anime series.
class AnimeNextAiringEpisode extends Equatable {
  /// Creates an [AnimeNextAiringEpisode].
  const new({required this.episode, required this.airingAtEpoch});

  /// Deserializes an [AnimeNextAiringEpisode] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawAiring = json['airing_at_epoch'] ?? json['airingAt'];
    return AnimeNextAiringEpisode(
      episode: (json['episode'] as num?)?.toInt() ?? 0,
      airingAtEpoch: (rawAiring as num?)?.toInt() ?? 0,
    );
  }

  /// Episode number (e.g. 5).
  final int episode;

  /// Airing timestamp in UTC seconds since Unix epoch.
  final int airingAtEpoch;

  /// DateTime representation of airing timestamp in UTC.
  DateTime get airingAtDateTime =>
      DateTime.fromMillisecondsSinceEpoch(airingAtEpoch * 1000, isUtc: true);

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'episode': episode,
    'airing_at_epoch': airingAtEpoch,
  };

  @override
  List<Object?> get props => [episode, airingAtEpoch];
}

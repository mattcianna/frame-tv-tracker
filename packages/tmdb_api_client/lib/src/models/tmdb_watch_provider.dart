import 'package:equatable/equatable.dart';

/// Represents a streaming or purchase watch provider in TMDB (JustWatch data).
class TmdbWatchProvider extends Equatable {
  /// Creates a [TmdbWatchProvider].
  const new({
    required this.providerId,
    required this.providerName,
    this.logoPath,
    this.displayPriority,
  });

  /// Deserializes a [TmdbWatchProvider] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    return TmdbWatchProvider(
      providerId: (json['provider_id'] as num?)?.toInt() ?? 0,
      providerName: json['provider_name'] as String? ?? '',
      logoPath: json['logo_path'] as String?,
      displayPriority: (json['display_priority'] as num?)?.toInt(),
    );
  }

  /// JustWatch provider ID.
  final int providerId;

  /// Display name of the provider (e.g. "Netflix", "Crunchyroll", "Max").
  final String providerName;

  /// Provider logo image path.
  final String? logoPath;

  /// Regional display priority.
  final int? displayPriority;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'provider_id': providerId,
    'provider_name': providerName,
    'logo_path': logoPath,
    'display_priority': displayPriority,
  };

  @override
  List<Object?> get props => [
    providerId,
    providerName,
    logoPath,
    displayPriority,
  ];
}

/// Watch provider listings grouped for a specific country/region code.
class TmdbCountryWatchProviders extends Equatable {
  /// Creates a [TmdbCountryWatchProviders].
  const new({
    this.link,
    this.flatrate = const [],
    this.rent = const [],
    this.buy = const [],
    this.free = const [],
    this.ads = const [],
  });

  /// Deserializes from a country results entry JSON map.
  factory fromJson(Map<String, dynamic> json) {
    List<TmdbWatchProvider> parseList(dynamic list) {
      if (list is! List) return const [];
      return list
          .whereType<Map<String, dynamic>>()
          .map(TmdbWatchProvider.fromJson)
          .toList();
    }

    return TmdbCountryWatchProviders(
      link: json['link'] as String?,
      flatrate: parseList(json['flatrate']),
      rent: parseList(json['rent']),
      buy: parseList(json['buy']),
      free: parseList(json['free']),
      ads: parseList(json['ads']),
    );
  }

  /// Direct deep link to TMDB/JustWatch page for this title in this country.
  final String? link;

  /// Subscription streaming providers (e.g. Netflix, Disney+).
  final List<TmdbWatchProvider> flatrate;

  /// VOD rental providers.
  final List<TmdbWatchProvider> rent;

  /// VOD purchase/buy providers.
  final List<TmdbWatchProvider> buy;

  /// Free streaming providers.
  final List<TmdbWatchProvider> free;

  /// Ad-supported free streaming providers.
  final List<TmdbWatchProvider> ads;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'link': link,
    'flatrate': flatrate.map((e) => e.toJson()).toList(),
    'rent': rent.map((e) => e.toJson()).toList(),
    'buy': buy.map((e) => e.toJson()).toList(),
    'free': free.map((e) => e.toJson()).toList(),
    'ads': ads.map((e) => e.toJson()).toList(),
  };

  @override
  List<Object?> get props => [link, flatrate, rent, buy, free, ads];
}

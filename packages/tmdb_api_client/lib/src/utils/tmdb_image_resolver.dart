/// Supported TMDB poster image sizes.
enum TmdbPosterSize {
  /// Width 92px.
  w92('w92'),

  /// Width 154px.
  w154('w154'),

  /// Width 185px.
  w185('w185'),

  /// Width 342px.
  w342('w342'),

  /// Width 500px (standard poster size).
  w500('w500'),

  /// Width 780px.
  w780('w780'),

  /// Original uncompressed size.
  original('original');

  new(this.value);

  /// TMDB CDN path fragment.
  final String value;
}

/// Supported TMDB backdrop image sizes.
enum TmdbBackdropSize {
  /// Width 300px.
  w300('w300'),

  /// Width 780px (standard backdrop size).
  w780('w780'),

  /// Width 1280px (HD backdrop).
  w1280('w1280'),

  /// Original uncompressed size.
  original('original');

  new(this.value);

  /// TMDB CDN path fragment.
  final String value;
}

/// Supported TMDB episode still image sizes.
enum TmdbStillSize {
  /// Width 92px.
  w92('w92'),

  /// Width 185px.
  w185('w185'),

  /// Width 300px (standard still size).
  w300('w300'),

  /// Original uncompressed size.
  original('original');

  new(this.value);

  /// TMDB CDN path fragment.
  final String value;
}

/// Supported TMDB network/logo image sizes.
enum TmdbLogoSize {
  /// Width 45px.
  w45('w45'),

  /// Width 92px.
  w92('w92'),

  /// Width 154px.
  w154('w154'),

  /// Width 185px.
  w185('w185'),

  /// Width 300px (standard logo size).
  w300('w300'),

  /// Width 500px.
  w500('w500'),

  /// Original uncompressed size.
  original('original');

  new(this.value);

  /// TMDB CDN path fragment.
  final String value;
}

/// Utility for building fully-qualified CDN image URLs from TMDB partial paths.
class TmdbImageResolver {
  const new _();

  /// TMDB image CDN base URL.
  static const String baseUrl = 'https://image.tmdb.org/t/p/';

  /// Resolves a poster URL. Returns null if [path] is null or empty.
  static String? posterUrl(
    String? path, {
    TmdbPosterSize size = TmdbPosterSize.w500,
  }) {
    if (path == null || path.trim().isEmpty) return null;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$baseUrl${size.value}/$cleanPath';
  }

  /// Resolves a backdrop URL. Returns null if [path] is null or empty.
  static String? backdropUrl(
    String? path, {
    TmdbBackdropSize size = TmdbBackdropSize.w780,
  }) {
    if (path == null || path.trim().isEmpty) return null;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$baseUrl${size.value}/$cleanPath';
  }

  /// Resolves an episode still URL. Returns null if [path] is null or empty.
  static String? stillUrl(
    String? path, {
    TmdbStillSize size = TmdbStillSize.w300,
  }) {
    if (path == null || path.trim().isEmpty) return null;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$baseUrl${size.value}/$cleanPath';
  }

  /// Resolves a network/logo URL. Returns null if [path] is null or empty.
  static String? logoUrl(
    String? path, {
    TmdbLogoSize size = TmdbLogoSize.w300,
  }) {
    if (path == null || path.trim().isEmpty) return null;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$baseUrl${size.value}/$cleanPath';
  }

  /// Resolves an uncompressed original image URL.
  static String? originalUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '${baseUrl}original/$cleanPath';
  }
}

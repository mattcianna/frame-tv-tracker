/// Utility for natural sorting and parsing of TV episode keys
/// in the canonical `'S<seasonNumber>E<episodeNumber>'` format (e.g. `'S1E1'`).
class EpisodeComparator {
  const new _();

  static final RegExp _episodeRegex = RegExp(
    r'^S(\d+)E(\d+)$',
    caseSensitive: false,
  );

  /// Natural comparison of two episode keys.
  ///
  /// Examples:
  /// - `'S1E2'` comes before `'S1E10'` (returns -1)
  /// - `'S1E10'` comes before `'S2E1'` (returns -1)
  /// - `'S0E1'` comes before `'S1E1'` (returns -1)
  /// - Equal keys return 0
  /// - Non-conforming keys fall back to standard lexical comparison.
  static int compare(String a, String b) {
    final parsedA = parse(a);
    final parsedB = parse(b);

    if (parsedA != null && parsedB != null) {
      final seasonCompare = parsedA.season.compareTo(parsedB.season);
      if (seasonCompare != 0) return seasonCompare;
      return parsedA.episode.compareTo(parsedB.episode);
    }

    if (parsedA != null) return -1;
    if (parsedB != null) return 1;

    return a.compareTo(b);
  }

  /// Parses an episode key into `(int season, int episode)` or returns `null`
  /// if [key] does not conform to `'S<season>E<episode>'`.
  static ({int season, int episode})? parse(String key) {
    final match = _episodeRegex.firstMatch(key.trim());
    if (match == null) return null;

    final season = int.tryParse(match.group(1)!);
    final episode = int.tryParse(match.group(2)!);
    if (season == null || episode == null) return null;

    return (season: season, episode: episode);
  }

  /// Formats [season] and [episode] into `'S${season}E$episode'`.
  static String format(int season, int episode) => 'S${season}E$episode';
}

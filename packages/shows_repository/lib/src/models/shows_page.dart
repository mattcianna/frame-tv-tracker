import 'package:equatable/equatable.dart';
import 'package:shows_repository/src/models/show_summary.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

/// Paginated list of [ShowSummary] items returned by search, trending,
/// popular, or discover queries.
class ShowsPage extends Equatable {
  /// Creates a [ShowsPage].
  const new({
    required this.page,
    required this.shows,
    required this.totalPages,
    required this.totalResults,
  });

  /// Creates a [ShowsPage] from a [TmdbPaginatedShows] result.
  factory fromTmdb(TmdbPaginatedShows paginated) {
    return ShowsPage(
      page: paginated.page,
      shows: paginated.results.map(ShowSummary.fromTmdb).toList(),
      totalPages: paginated.totalPages,
      totalResults: paginated.totalResults,
    );
  }

  /// Deserializes a [ShowsPage] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawShows = json['shows'] ?? json['results'];
    final shows = rawShows is List
        ? rawShows
              .whereType<Map<String, dynamic>>()
              .map(ShowSummary.fromJson)
              .toList()
        : <ShowSummary>[];

    return ShowsPage(
      page: (json['page'] as num?)?.toInt() ?? 1,
      shows: shows,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
      totalResults: (json['total_results'] as num?)?.toInt() ?? shows.length,
    );
  }

  /// Current page number (1-based).
  final int page;

  /// Shows returned on this page.
  final List<ShowSummary> shows;

  /// Total available pages for this query.
  final int totalPages;

  /// Total count of matching results across all pages.
  final int totalResults;

  /// Whether there is a subsequent page available.
  bool get hasNextPage => page < totalPages;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'page': page,
    'shows': shows.map((s) => s.toJson()).toList(),
    'total_pages': totalPages,
    'total_results': totalResults,
  };

  @override
  List<Object?> get props => [page, shows, totalPages, totalResults];
}

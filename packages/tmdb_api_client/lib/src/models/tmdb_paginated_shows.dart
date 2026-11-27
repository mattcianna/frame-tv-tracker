import 'package:equatable/equatable.dart';
import 'package:tmdb_api_client/src/models/tmdb_show_summary.dart';

/// Paginated list of TV show summaries returned by TMDB list endpoints.
class TmdbPaginatedShows extends Equatable {
  /// Creates a [TmdbPaginatedShows].
  const new({
    required this.page,
    required this.totalPages,
    required this.totalResults,
    required this.results,
  });

  /// Deserializes a [TmdbPaginatedShows] from JSON map.
  factory fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    final results = rawResults is List
        ? rawResults
              .whereType<Map<String, dynamic>>()
              .map(TmdbShowSummary.fromJson)
              .toList()
        : <TmdbShowSummary>[];

    return TmdbPaginatedShows(
      page: (json['page'] as num?)?.toInt() ?? 1,
      totalPages: (json['total_pages'] as num?)?.toInt() ?? 1,
      totalResults: (json['total_results'] as num?)?.toInt() ?? results.length,
      results: results,
    );
  }

  /// Current page number.
  final int page;

  /// Total number of pages available.
  final int totalPages;

  /// Total number of results across all pages.
  final int totalResults;

  /// List of show summaries for this page.
  final List<TmdbShowSummary> results;

  /// Serializes to JSON map.
  Map<String, dynamic> toJson() => {
    'page': page,
    'total_pages': totalPages,
    'total_results': totalResults,
    'results': results.map((e) => e.toJson()).toList(),
  };

  @override
  List<Object?> get props => [page, totalPages, totalResults, results];
}

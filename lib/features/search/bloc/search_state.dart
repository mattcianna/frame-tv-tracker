import 'package:equatable/equatable.dart';
import 'package:frame/features/search/bloc/search_event.dart';
import 'package:shows_repository/shows_repository.dart';

/// Status of the active search/discovery feed request.
enum SearchStatus {
  /// Initial idle state.
  initial,

  /// Request in flight.
  loading,

  /// Request succeeded.
  success,

  /// Request failed.
  failure,
}

/// Categorized failure kinds for search errors.
enum SearchErrorKind {
  /// HTTP 429 rate limit exceeded.
  rateLimit,

  /// Network connectivity failure or offline.
  network,

  /// Generic or unexpected repository error.
  generic,
}

/// {@template search_state}
/// State representation for discovery feeds, search querying, and pagination.
/// {@endtemplate}
class SearchState extends Equatable {
  /// {@macro search_state}
  const new({
    this.status = SearchStatus.initial,
    this.query = '',
    this.category = DiscoverCategory.trending,
    this.animeOnly = false,
    this.results = const [],
    this.page = 1,
    this.totalPages = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorKind,
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
    this.isKidsProfile = false,
  });

  /// The active request status.
  final SearchStatus status;

  /// The active search query text.
  final String query;

  /// The selected discover category when [isSearching] is false.
  final DiscoverCategory category;

  /// Whether the search results should be filtered strictly to anime.
  final bool animeOnly;

  /// The accumulated list of fetched show summaries.
  final List<ShowSummary> results;

  /// The current page number.
  final int page;

  /// Total number of pages available from TMDB.
  final int totalPages;

  /// Whether additional pages can be fetched.
  final bool hasMore;

  /// Whether an append pagination request is currently loading.
  final bool isLoadingMore;

  /// Categorized error kind if [status] is [SearchStatus.failure].
  final SearchErrorKind? errorKind;

  /// Preferred content language code (e.g. 'en-US', 'it-IT').
  final String preferredContentLocale;

  /// Country code for streaming provider availability (e.g. 'US', 'IT').
  final String watchRegion;

  /// Whether the active profile is a kids profile.
  final bool isKidsProfile;

  /// Whether the user has typed an active search query.
  bool get isSearching => query.trim().isNotEmpty;

  /// Whether the initial/refresh request is loading.
  bool get isLoading => status == SearchStatus.loading;

  /// Whether the search or feed request completed successfully.
  bool get isSuccess => status == SearchStatus.success;

  /// Whether the search or feed request failed.
  bool get isFailure => status == SearchStatus.failure;

  /// Creates a copy of this state with optional updated properties.
  SearchState copyWith({
    SearchStatus? status,
    String? query,
    DiscoverCategory? category,
    bool? animeOnly,
    List<ShowSummary>? results,
    int? page,
    int? totalPages,
    bool? hasMore,
    bool? isLoadingMore,
    SearchErrorKind? Function()? errorKind,
    String? preferredContentLocale,
    String? watchRegion,
    bool? isKidsProfile,
  }) {
    return SearchState(
      status: status ?? this.status,
      query: query ?? this.query,
      category: category ?? this.category,
      animeOnly: animeOnly ?? this.animeOnly,
      results: results ?? this.results,
      page: page ?? this.page,
      totalPages: totalPages ?? this.totalPages,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorKind: errorKind != null ? errorKind() : this.errorKind,
      preferredContentLocale:
          preferredContentLocale ?? this.preferredContentLocale,
      watchRegion: watchRegion ?? this.watchRegion,
      isKidsProfile: isKidsProfile ?? this.isKidsProfile,
    );
  }

  @override
  List<Object?> get props => [
    status,
    query,
    category,
    animeOnly,
    results,
    page,
    totalPages,
    hasMore,
    isLoadingMore,
    errorKind,
    preferredContentLocale,
    watchRegion,
    isKidsProfile,
  ];
}

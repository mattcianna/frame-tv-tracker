import 'package:equatable/equatable.dart';

/// Categories available for browsing in discover mode when not searching.
enum DiscoverCategory {
  /// Trending TV shows for the current week.
  trending,

  /// Currently popular TV series.
  popular,

  /// TV shows currently on the air.
  onTheAir,

  /// Curated anime television series.
  anime,
}

/// {@template search_event}
/// Base event for discovery browsing and title search.
/// {@endtemplate}
abstract class SearchEvent extends Equatable {
  /// {@macro search_event}
  const new();

  @override
  List<Object?> get props => [];
}

/// Initial event to start loading the default discovery feed.
class SearchStarted extends SearchEvent {
  /// {@macro search_event}
  const new();
}

/// Event dispatched when the user types in the search query input.
class SearchQueryChanged extends SearchEvent {
  /// {@macro search_event}
  const new(this.query);

  /// The updated query text.
  final String query;

  @override
  List<Object?> get props => [query];
}

/// Event dispatched when the user selects a different discovery category tab.
class SearchCategoryChanged extends SearchEvent {
  /// {@macro search_event}
  const new(this.category);

  /// The newly selected category.
  final DiscoverCategory category;

  @override
  List<Object?> get props => [category];
}

/// Event dispatched to toggle the anime-only search filter.
class SearchAnimeOnlyToggled extends SearchEvent {
  /// {@macro search_event}
  const new();
}

/// Event dispatched to explicitly set the anime-only search filter.
class SearchAnimeOnlyChanged extends SearchEvent {
  /// {@macro search_event}
  const new({required this.animeOnly});

  /// Whether only anime results should be returned.
  final bool animeOnly;

  @override
  List<Object?> get props => [animeOnly];
}

/// Event dispatched when the user pulls to refresh or taps retry.
class SearchRefreshed extends SearchEvent {
  /// {@macro search_event}
  const new();
}

/// Event dispatched when scrolling near the bottom to paginate next page.
class SearchLoadMore extends SearchEvent {
  /// {@macro search_event}
  const new();
}

/// Event dispatched when content language or region preferences update.
class SearchLocaleUpdated extends SearchEvent {
  /// {@macro search_event}
  const new({
    this.preferredContentLocale,
    this.watchRegion,
    this.isKidsProfile,
  });

  /// Updated content language code (e.g. 'en-US').
  final String? preferredContentLocale;

  /// Updated 2-letter ISO country code for streaming availability.
  final String? watchRegion;

  /// Whether current active household profile is a kids profile.
  final bool? isKidsProfile;

  @override
  List<Object?> get props => [
    preferredContentLocale,
    watchRegion,
    isKidsProfile,
  ];
}

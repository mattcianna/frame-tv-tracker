part of 'library_bloc.dart';

/// Base class for all [LibraryEvent]s.
sealed class LibraryEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Dispatched when the library screen is opened or subscriptions start.
final class LibraryStarted extends LibraryEvent {
  /// Creates a [LibraryStarted] event.
  const new({
    required this.uid,
    required this.profileId,
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
  });

  /// Firebase user UID.
  final String uid;

  /// Active household profile ID.
  final String profileId;

  /// Content locale code (e.g. `'en-US'`).
  final String preferredContentLocale;

  /// ISO 2-letter watch region (e.g. `'US'`).
  final String watchRegion;

  @override
  List<Object?> get props => [
    uid,
    profileId,
    preferredContentLocale,
    watchRegion,
  ];
}

/// Dispatched when the user selects or deselects a status filter chip.
final class LibraryStatusFilterChanged extends LibraryEvent {
  /// Creates a [LibraryStatusFilterChanged] event.
  const new(this.status);

  /// Selected watch status filter, or null for all.
  final WatchStatus? status;

  @override
  List<Object?> get props => [status];
}

/// Dispatched when the user selects a media type filter (All, TV, Anime).
final class LibraryMediaTypeFilterChanged extends LibraryEvent {
  /// Creates a [LibraryMediaTypeFilterChanged] event.
  const new(this.filter);

  /// Selected media type filter.
  final LibraryMediaTypeFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// Dispatched when the search filter query text changes.
final class LibrarySearchQueryChanged extends LibraryEvent {
  /// Creates a [LibrarySearchQueryChanged] event.
  const new(this.query);

  /// Current search query string.
  final String query;

  @override
  List<Object?> get props => [query];
}

/// Dispatched on pull-to-refresh or AppBar refresh action.
final class LibraryRefreshRequested extends LibraryEvent {
  /// Creates a [LibraryRefreshRequested] event.
  const new();
}

/// Dispatched when user taps the 1-tap `Watch SxEy` quick button on a card.
final class LibraryQuickMarkNextWatchedRequested extends LibraryEvent {
  /// Creates a [LibraryQuickMarkNextWatchedRequested] event.
  const new(this.entry);

  /// Target library entry to advance watch progress for.
  final LibraryEntry entry;

  @override
  List<Object?> get props => [entry];
}

/// Internal event dispatched when the Firestore library stream emits.
final class _LibraryEntriesUpdated extends LibraryEvent {
  const new(this.entries);

  final List<LibraryEntry> entries;

  @override
  List<Object?> get props => [entries];
}

/// Internal event dispatched when the household profiles stream emits.
final class _HouseholdProfilesUpdated extends LibraryEvent {
  const new(this.profiles);

  final List<HouseholdProfile> profiles;

  @override
  List<Object?> get props => [profiles];
}

/// Dispatched when user switches household profile via the switcher.
final class LibraryProfileSelected extends LibraryEvent {
  /// Creates a [LibraryProfileSelected] event.
  const new(this.profileId);

  /// New selected profile ID.
  final String profileId;

  @override
  List<Object?> get props => [profileId];
}

/// Dispatched when the library view closes or resets.
final class LibraryStopped extends LibraryEvent {
  /// Creates a [LibraryStopped] event.
  const new();
}

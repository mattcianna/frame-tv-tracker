part of 'show_detail_bloc.dart';

/// Base class for all [ShowDetailEvent]s.
sealed class ShowDetailEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Dispatched to initialize show details, seasons, and library entry stream.
final class ShowDetailStarted extends ShowDetailEvent {
  /// Creates a [ShowDetailStarted] event.
  const new({
    required this.seriesId,
    required this.uid,
    required this.profileId,
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
  });

  /// TMDB series identifier.
  final String seriesId;

  /// User Auth UID.
  final String uid;

  /// Active household profile ID.
  final String profileId;

  /// Content locale code (e.g. `'en-US'`).
  final String preferredContentLocale;

  /// Target watch region (e.g. `'US'`).
  final String watchRegion;

  @override
  List<Object?> get props => [
    seriesId,
    uid,
    profileId,
    preferredContentLocale,
    watchRegion,
  ];
}

/// Dispatched to force refresh show details and seasons from TMDB.
final class ShowDetailRefreshed extends ShowDetailEvent {
  /// Creates a [ShowDetailRefreshed] event.
  const new();
}

/// Internal event fired when library entry stream emits a new value.
final class _ShowDetailLibraryEntryUpdated extends ShowDetailEvent {
  const new(this.entry);

  final LibraryEntry? entry;

  @override
  List<Object?> get props => [entry];
}

/// Dispatched when the user toggles an episode's watched status.
final class ShowDetailEpisodeToggled extends ShowDetailEvent {
  /// Creates a [ShowDetailEpisodeToggled] event.
  const new({required this.episode, required this.isWatched});

  /// Episode item to toggle.
  final EpisodeItem episode;

  /// Target watched state.
  final bool isWatched;

  @override
  List<Object?> get props => [episode, isWatched];
}

/// Dispatched when the user marks an entire season as watched or unwatched.
final class ShowDetailSeasonMarkedWatched extends ShowDetailEvent {
  /// Creates a [ShowDetailSeasonMarkedWatched] event.
  const new({required this.season, required this.isWatched});

  /// Season to mark.
  final SeasonDetail season;

  /// Whether all episodes in this season should be marked watched.
  final bool isWatched;

  @override
  List<Object?> get props => [season, isWatched];
}

/// Dispatched when the user requests marking all previous episodes as watched.
final class ShowDetailBulkPreviousRequested extends ShowDetailEvent {
  /// Creates a [ShowDetailBulkPreviousRequested] event.
  const new(this.targetEpisode);

  /// Highest episode to catch up to.
  final EpisodeItem targetEpisode;

  @override
  List<Object?> get props => [targetEpisode];
}

/// Dispatched when the user confirms bulk catch-up in the bottom sheet.
final class ShowDetailBulkPreviousConfirmed extends ShowDetailEvent {
  /// Creates a [ShowDetailBulkPreviousConfirmed] event.
  const new();
}

/// Dispatched when the user cancels or dismisses the bulk catch-up sheet.
final class ShowDetailBulkPreviousDismissed extends ShowDetailEvent {
  /// Creates a [ShowDetailBulkPreviousDismissed] event.
  const new();
}

/// Dispatched when the user updates the watch status.
final class ShowDetailStatusChanged extends ShowDetailEvent {
  /// Creates a [ShowDetailStatusChanged] event.
  const new(this.status);

  /// Desired watch status.
  final WatchStatus status;

  @override
  List<Object?> get props => [status];
}

/// Dispatched when adding a show to the personal library.
final class ShowDetailAddedToLibrary extends ShowDetailEvent {
  /// Creates a [ShowDetailAddedToLibrary] event.
  const new([this.status = WatchStatus.watching]);

  /// Initial status for the new entry.
  final WatchStatus status;

  @override
  List<Object?> get props => [status];
}

/// Dispatched when removing this series from the personal library.
final class ShowDetailRemovedFromLibrary extends ShowDetailEvent {
  /// Creates a [ShowDetailRemovedFromLibrary] event.
  const new();
}

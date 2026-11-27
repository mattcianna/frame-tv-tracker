part of 'library_bloc.dart';

/// Loading status of the library state.
enum LibraryStatus {
  /// Initial idle state.
  initial,

  /// Loading initial stream data.
  loading,

  /// Data successfully loaded and watching.
  success,

  /// Failure encountered while loading data.
  failure,
}

/// User feedback notification for quick 1-tap episode marking.
final class LibraryQuickMarkFeedback extends Equatable {
  /// Creates a [LibraryQuickMarkFeedback].
  const new({
    required this.seriesId,
    required this.seriesTitle,
    required this.episodeKey,
    this.isError = false,
  });

  /// Series TMDB ID.
  final String seriesId;

  /// Series localized display title.
  final String seriesTitle;

  /// Episode key marked (e.g. `'S1E5'`).
  final String episodeKey;

  /// Whether the operation resulted in an error.
  final bool isError;

  @override
  List<Object?> get props => [seriesId, seriesTitle, episodeKey, isError];
}

/// State representation for the Library feature.
final class LibraryState extends Equatable {
  /// Creates a [LibraryState].
  const new({
    this.status = LibraryStatus.initial,
    this.uid = '',
    this.profileId = '',
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
    this.allEntries = const [],
    this.householdProfiles = const [],
    this.selectedStatus,
    this.mediaTypeFilter = LibraryMediaTypeFilter.all,
    this.searchQuery = '',
    this.errorMessage,
    this.isRefreshing = false,
    this.markingWatchedSeriesIds = const <String>{},
    this.quickMarkFeedback,
  });

  /// Current loading status.
  final LibraryStatus status;

  /// Firebase user UID.
  final String uid;

  /// Active household profile ID.
  final String profileId;

  /// Preferred content locale code.
  final String preferredContentLocale;

  /// Target watch region (e.g. `'US'`).
  final String watchRegion;

  /// Full list of raw entries from Firestore for this profile.
  final List<LibraryEntry> allEntries;

  /// Household profiles belonging to this user.
  final List<HouseholdProfile> householdProfiles;

  /// Active [WatchStatus] filter chip, or null for all.
  final WatchStatus? selectedStatus;

  /// Media type filter (All, TV Series, Anime).
  final LibraryMediaTypeFilter mediaTypeFilter;

  /// Active search query string for title filtering.
  final String searchQuery;

  /// Optional error message on failure.
  final String? errorMessage;

  /// Whether a manual/pull-to-refresh check is currently executing.
  final bool isRefreshing;

  /// Set of series IDs currently executing a 1-tap watch mutation.
  final Set<String> markingWatchedSeriesIds;

  /// Latest outcome from a quick 1-tap watch action.
  final LibraryQuickMarkFeedback? quickMarkFeedback;

  /// Returns whether the user's library contains zero entries overall.
  bool get isLibraryEmpty => allEntries.isEmpty;

  /// Active household profile if found in [householdProfiles].
  HouseholdProfile? get activeProfile {
    for (final profile in householdProfiles) {
      if (profile.profileId == profileId) return profile;
    }
    return householdProfiles.isNotEmpty ? householdProfiles.first : null;
  }

  /// Whether the view should display the 3-section Koma layout.
  ///
  /// Active when no status filter is selected, no search query is typed,
  /// and media type is [LibraryMediaTypeFilter.all].
  bool get isHomeSectionsView =>
      selectedStatus == null &&
      searchQuery.trim().isEmpty &&
      mediaTypeFilter == LibraryMediaTypeFilter.all;

  /// Entries in the **Countdown** section:
  /// - `Watching` status
  /// - Not concluded (`!entry.isSeriesConcluded`)
  /// - Valid upcoming air date
  ///   (`parseUpcomingAirDate(entry.nextAirDate) != null`)
  /// Sorted soonest-first by air date, with series title as tie-breaker.
  List<LibraryEntry> get countdownEntries {
    return allEntries.where((entry) {
      if (entry.status != WatchStatus.watching) return false;
      if (entry.isSeriesConcluded) return false;
      return parseUpcomingAirDate(entry.nextAirDate) != null;
    }).toList()..sort((a, b) {
      final dateA = parseUpcomingAirDate(a.nextAirDate)!;
      final dateB = parseUpcomingAirDate(b.nextAirDate)!;
      final cmp = dateA.compareTo(dateB);
      if (cmp != 0) return cmp;
      return a.title.compareTo(b.title);
    });
  }

  /// Entries in the **To Watch** section:
  /// - `Watching` with unwatched aired episodes, OR
  /// - `Plan to Watch`.
  List<LibraryEntry> get toWatchEntries => allEntries.where((entry) {
    if (entry.status == WatchStatus.planToWatch) return true;
    if (entry.status == WatchStatus.watching) {
      return calculateUnwatchedCount(entry) > 0;
    }
    return false;
  }).toList();

  /// Entries in the **Caught Up** section:
  /// - `Watching` with 0 unwatched aired episodes AND
  ///   `!entry.isSeriesConcluded`.
  /// Concluded series are never shown in Caught Up.
  List<LibraryEntry> get caughtUpEntries => allEntries.where((entry) {
    return entry.status == WatchStatus.watching &&
        calculateUnwatchedCount(entry) == 0 &&
        !entry.isSeriesConcluded;
  }).toList();

  /// Entries in the **Completed** section:
  /// - `WatchStatus.completed`, OR
  /// - Concluded series with 0 unwatched aired episodes (excluding On Hold / Dropped).
  List<LibraryEntry> get completedEntries => allEntries.where((entry) {
    if (entry.status == WatchStatus.completed) return true;
    if (entry.isSeriesConcluded &&
        calculateUnwatchedCount(entry) == 0 &&
        entry.status != WatchStatus.onHold &&
        entry.status != WatchStatus.dropped) {
      return true;
    }
    return false;
  }).toList();

  /// Entries in the **On Hold / Dropped** section:
  /// - `WatchStatus.onHold` or `WatchStatus.dropped`.
  List<LibraryEntry> get onHoldDroppedEntries => allEntries.where((entry) {
    return entry.status == WatchStatus.onHold ||
        entry.status == WatchStatus.dropped;
  }).toList();

  /// Convenience accessor combining completed and on-hold/dropped entries.
  List<LibraryEntry> get onHoldFinishedEntries => [
    ...completedEntries,
    ...onHoldDroppedEntries,
  ];

  /// Filtered list of entries based on search query, status chip,
  /// and media type.
  List<LibraryEntry> get filteredEntries {
    final query = searchQuery.trim().toLowerCase();
    return allEntries.where((entry) {
      // 1. Status filter
      if (selectedStatus != null && entry.status != selectedStatus) {
        return false;
      }
      // 2. Media type filter
      if (mediaTypeFilter == LibraryMediaTypeFilter.tv && entry.isAnime) {
        return false;
      }
      if (mediaTypeFilter == LibraryMediaTypeFilter.anime && !entry.isAnime) {
        return false;
      }
      // 3. Search query
      if (query.isNotEmpty) {
        final matchesTitle = entry.title.toLowerCase().contains(query);
        final matchesOriginal =
            entry.originalTitle?.toLowerCase().contains(query) ?? false;
        if (!matchesTitle && !matchesOriginal) return false;
      }
      return true;
    }).toList();
  }

  /// Whether active filters returned zero results when library is not empty.
  bool get isFilterEmpty => !isLibraryEmpty && filteredEntries.isEmpty;

  /// Copies this [LibraryState] with updated fields.
  LibraryState copyWith({
    LibraryStatus? status,
    String? uid,
    String? profileId,
    String? preferredContentLocale,
    String? watchRegion,
    List<LibraryEntry>? allEntries,
    List<HouseholdProfile>? householdProfiles,
    WatchStatus? Function()? selectedStatus,
    LibraryMediaTypeFilter? mediaTypeFilter,
    String? searchQuery,
    String? Function()? errorMessage,
    bool? isRefreshing,
    Set<String>? markingWatchedSeriesIds,
    LibraryQuickMarkFeedback? Function()? quickMarkFeedback,
  }) {
    return LibraryState(
      status: status ?? this.status,
      uid: uid ?? this.uid,
      profileId: profileId ?? this.profileId,
      preferredContentLocale:
          preferredContentLocale ?? this.preferredContentLocale,
      watchRegion: watchRegion ?? this.watchRegion,
      allEntries: allEntries ?? this.allEntries,
      householdProfiles: householdProfiles ?? this.householdProfiles,
      selectedStatus: selectedStatus != null
          ? selectedStatus()
          : this.selectedStatus,
      mediaTypeFilter: mediaTypeFilter ?? this.mediaTypeFilter,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      markingWatchedSeriesIds:
          markingWatchedSeriesIds ?? this.markingWatchedSeriesIds,
      quickMarkFeedback: quickMarkFeedback != null
          ? quickMarkFeedback()
          : this.quickMarkFeedback,
    );
  }

  @override
  List<Object?> get props => [
    status,
    uid,
    profileId,
    preferredContentLocale,
    watchRegion,
    allEntries,
    householdProfiles,
    selectedStatus,
    mediaTypeFilter,
    searchQuery,
    errorMessage,
    isRefreshing,
    markingWatchedSeriesIds,
    quickMarkFeedback,
  ];
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'Your TV & anime episode progress tracker';

  @override
  String get loginTitle => 'Sign in to Frame';

  @override
  String get signUpTitle => 'Create Frame account';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get displayNameLabel => 'Display name (optional)';

  @override
  String get signInButton => 'Sign In';

  @override
  String get signUpButton => 'Create Account';

  @override
  String get switchToSignUp => 'New here? Create an account';

  @override
  String get switchToSignIn => 'Already have an account? Sign in';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get devQuickLoginButton => 'QA Test Account Sign-In';

  @override
  String get authInvalidCredentialsError => 'Invalid email or password.';

  @override
  String get authEmailAlreadyInUseError =>
      'An account with this email already exists.';

  @override
  String get authWeakPasswordError => 'Password must be at least 6 characters.';

  @override
  String get authNetworkError =>
      'Network error. Check your connection and try again.';

  @override
  String get authGoogleCancelledError => 'Google sign-in was cancelled.';

  @override
  String get authUnknownError => 'Authentication failed. Please try again.';

  @override
  String get authEmailRequiredError => 'Enter your email address.';

  @override
  String get authPasswordRequiredError => 'Enter your password.';

  @override
  String get navLibrary => 'Library';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get statusAll => 'All';

  @override
  String get statusWatching => 'Watching';

  @override
  String get statusPlanToWatch => 'Plan to Watch';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusOnHold => 'On Hold';

  @override
  String get statusDropped => 'Dropped';

  @override
  String get libraryTitle => 'Library';

  @override
  String get homeSectionWatching => 'Watching';

  @override
  String get homeSectionCaughtUp => 'Caught Up';

  @override
  String get homeSectionOnHoldFinished => 'On Hold / Finished';

  @override
  String get homeUpToDateTitle => 'You\'re all caught up!';

  @override
  String get homeUpToDateDescription =>
      'No unwatched episodes waiting for you.';

  @override
  String get homeUpToDateAction => 'Discover Shows';

  @override
  String get markAllCaughtUpAction => 'Mark all aired episodes as watched';

  @override
  String sectionCollapseSemantics(String section) {
    return 'Toggle $section section';
  }

  @override
  String get librarySearchHint => 'Filter library...';

  @override
  String get libraryEmptyTitle => 'Your library is empty';

  @override
  String get libraryEmptyDescription =>
      'Search TMDB & AniList to track TV series, anime, seasons, and episodes.';

  @override
  String get libraryEmptyAction => 'Discover Shows';

  @override
  String get libraryFilterEmptyTitle => 'No titles match this filter';

  @override
  String get libraryFilterEmptyDescription =>
      'Try clearing your search or selecting another watch status.';

  @override
  String get libraryClearFilters => 'Clear filters';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count unwatched';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'Ep. $episode';
  }

  @override
  String get removeFromLibrary => 'Remove from library';

  @override
  String get removeFromLibraryConfirmTitle => 'Remove from library?';

  @override
  String get removeFromLibraryConfirmBody =>
      'This removes the series and its watch progress from your profile. Watch history events remain intact.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get confirmAction => 'Confirm';

  @override
  String get removeAction => 'Remove';

  @override
  String get retryAction => 'Retry';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get saveAction => 'Save';

  @override
  String get deleteAction => 'Delete';

  @override
  String get editAction => 'Edit';

  @override
  String get closeAction => 'Close';

  @override
  String get loadingLabel => 'Loading...';

  @override
  String get genericErrorTitle => 'Something went wrong';

  @override
  String get discoverTitle => 'Discover';

  @override
  String get discoverSearchHint => 'Search TV series & anime...';

  @override
  String get discoverPopularHeader => 'Trending & Popular';

  @override
  String get discoverResultsHeader => 'Search results';

  @override
  String get discoverEmptyTitle => 'No series found';

  @override
  String get discoverEmptyDescription =>
      'No matching series or anime found for your query.';

  @override
  String get discoverRateLimitError =>
      'API rate limit reached. Please wait a moment and retry.';

  @override
  String get discoverOfflineNotice =>
      'Offline mode: showing cached results where available.';

  @override
  String get seriesDetailTitle => 'Series Details';

  @override
  String get addToLibrary => 'Add to Library';

  @override
  String get inLibrary => 'In Library';

  @override
  String get changeStatus => 'Change status';

  @override
  String get synopsisTitle => 'Overview';

  @override
  String get noSynopsis => 'No overview available.';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'Ep. $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'Ep. $episode airs in ${days}d ${hours}h';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'Next air date: $date';
  }

  @override
  String get animeBadgeLabel => 'Anime';

  @override
  String get studioLabel => 'Studio';

  @override
  String get scoreLabel => 'Score';

  @override
  String get statusLabel => 'Status';

  @override
  String get networkLabel => 'Network';

  @override
  String get genresLabel => 'Genres';

  @override
  String get firstAirDateLabel => 'First aired';

  @override
  String get watchProvidersTitle => 'Where to Watch';

  @override
  String get watchProvidersStream => 'Stream';

  @override
  String get watchProvidersBuy => 'Buy';

  @override
  String get watchProvidersRent => 'Rent';

  @override
  String noWatchProviders(String region) {
    return 'No streaming providers found in $region.';
  }

  @override
  String get watchTrailerAction => 'Watch Trailer';

  @override
  String get trailerUnavailable => 'No trailer available.';

  @override
  String get justWatchAttribution => 'Streaming data provided by JustWatch';

  @override
  String get seasonsAndEpisodesTitle => 'Seasons & Episodes';

  @override
  String seasonLabel(String number) {
    return 'Season $number';
  }

  @override
  String get specialsLabel => 'Specials / OVAs';

  @override
  String episodeLabel(String number) {
    return 'Ep. $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'Mark episode as watched';

  @override
  String get markEpisodeUnwatchedTooltip => 'Mark episode as unwatched';

  @override
  String get markSeasonWatchedTooltip => 'Mark season as watched';

  @override
  String get markPreviousWatchedTooltip => 'Mark previous episodes as watched';

  @override
  String get bulkWatchSheetTitle => 'Mark previous episodes as watched?';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return 'Mark $episodeKey and all $count previous unwatched episodes as watched in your library?';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return 'Mark $count Episodes';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return 'All previous episodes up to $episodeKey are already watched.';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'Aired $date';
  }

  @override
  String get episodeOverviewEmpty => 'No episode description available.';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '$watched/$total watched';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return 'Continue $episodeKey';
  }

  @override
  String get profilesTitle => 'Profiles';

  @override
  String get switchProfileTitle => 'Who is watching?';

  @override
  String get addProfileButton => 'Add Profile';

  @override
  String get editProfileTitle => 'Edit Profile';

  @override
  String get newProfileTitle => 'Create Profile';

  @override
  String get profileNameLabel => 'Profile name';

  @override
  String get profileNameRequired => 'Please enter a profile name.';

  @override
  String get avatarColorLabel => 'Avatar Color';

  @override
  String get avatarIconLabel => 'Avatar Icon';

  @override
  String get kidsProfileToggle => 'Kids Profile';

  @override
  String get kidsProfileDescription =>
      'Restricts content to age-appropriate titles.';

  @override
  String get deleteProfileButton => 'Delete Profile';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'Delete profile $name?';
  }

  @override
  String get deleteProfileConfirmBody =>
      'This will permanently delete this profile, its library, and watch progress. This action cannot be undone.';

  @override
  String get cannotDeleteLastProfile => 'You cannot delete the only profile.';

  @override
  String get activeProfileIndicator => 'Active Profile';

  @override
  String get manageProfilesButton => 'Manage Profiles';

  @override
  String get historyTitle => 'Watch History';

  @override
  String get historyEmptyTitle => 'No watch history yet';

  @override
  String get historyEmptyDescription =>
      'Watch an episode or season to start tracking your timeline.';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return 'Watched $episodeKey of $seriesTitle';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return 'Completed Season $season of $seriesTitle ($count ep.)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return 'Marked $count episodes watched of $seriesTitle';
  }

  @override
  String get historyClearButton => 'Clear History';

  @override
  String get historyClearConfirmTitle => 'Clear Watch History?';

  @override
  String get historyClearConfirmBody =>
      'This removes all logged watch history entries. Your library progress remains unchanged.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String settingsSignedInAs(String email) {
    return 'Signed in as $email';
  }

  @override
  String get settingsProfilesSection => 'Household Profiles';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeMode => 'Theme';

  @override
  String get settingsThemeLight => 'Daylight Ticket Cream';

  @override
  String get settingsThemeDark => 'Theater OLED';

  @override
  String get settingsThemeSystem => 'System Default';

  @override
  String get settingsUiLanguage => 'App Language';

  @override
  String get settingsContentLocale => 'Preferred Content Language';

  @override
  String get settingsWatchRegion => 'Streaming Region';

  @override
  String get settingsNotificationsSection => 'Notifications';

  @override
  String get settingsNotificationsToggle => 'New Episode Release Alerts';

  @override
  String get settingsNotificationsSubtitle =>
      'Receive alerts when tracked shows or anime release new episodes.';

  @override
  String get settingsSyncTokenButton => 'Sync Push Notifications Token';

  @override
  String get settingsTokenSyncedMessage =>
      'Push notifications token synced successfully.';

  @override
  String get settingsStorageSection => 'Data & Storage';

  @override
  String get settingsClearCacheButton => 'Clear Local Cache';

  @override
  String get settingsCacheClearedMessage => 'Local cache cleared.';

  @override
  String get settingsSavedMessage => 'Settings saved.';

  @override
  String get settingsSignOutButton => 'Sign Out';

  @override
  String get settingsSignOutConfirmTitle => 'Sign out of Frame?';

  @override
  String get settingsSignOutConfirmBody =>
      'Your library and watch history remain safely backed up in the cloud.';

  @override
  String get settingsAboutSection => 'About';

  @override
  String settingsAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title, $status, $watched of $total episodes watched';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title, Anime, $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count unwatched episodes';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '$percent% completed';
  }

  @override
  String statusChipSemantics(String label) {
    return '$label filter status';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return 'Mark $episodeKey as watched';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return 'Mark $episodeKey as unwatched';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return 'Mark previous episodes as watched up to $episodeKey';
  }

  @override
  String get episodeRowTapHint => 'Toggle watched state';

  @override
  String get episodeRowLongPressHint => 'Mark previous episodes as watched';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: Season $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$watched of $total episodes';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '$percent% complete, $watched of $total episodes watched';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return 'Backdrop banner for $title';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return 'Poster for $title';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return 'Watch $episodeKey';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return 'Watch $episodeKey, mark $title $episodeKey as watched';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return 'Marked $title $episodeKey as watched';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return 'Mark $episodeKey as watched';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return 'Mark $episodeKey as watched, latest unwatched episode of $title';
  }

  @override
  String get showPasswordTooltip => 'Show password';

  @override
  String get hidePasswordTooltip => 'Hide password';

  @override
  String get clearSearchTooltip => 'Clear search query';

  @override
  String profileAvatarSemantics(String name) {
    return 'Profile avatar for $name';
  }

  @override
  String switchProfileSemantics(String name) {
    return 'Switch to profile $name';
  }

  @override
  String get externalLinkError => 'Unable to open link in external browser.';

  @override
  String get episodeUnavailableNotice =>
      'This episode is currently unavailable.';

  @override
  String get airStatusOngoing => 'Ongoing';

  @override
  String get airStatusConcluded => 'Concluded';

  @override
  String get homeSectionCompleted => 'Completed';

  @override
  String get homeSectionOnHoldDropped => 'On Hold / Dropped';

  @override
  String get episodeUpcomingBadge => 'Unaired';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '$watched/$aired aired • $upcoming unaired';
  }

  @override
  String get noAiredEpisodesNotice => 'No aired episodes in this season yet.';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'Only available once the series concludes; watch all aired episodes to appear in Caught Up.';

  @override
  String get statusWatchingAutoCompletedHint =>
      'All aired episodes are watched — this concluded series is Completed.';

  @override
  String get homeSectionCountdown => 'Countdown';

  @override
  String get countdownToday => 'Airs today';

  @override
  String get countdownTomorrow => 'Tomorrow';

  @override
  String countdownInDays(int days) {
    return 'In ${days}d';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '${days}d ${hours}h';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String countdownSeasonLabel(String season) {
    return 'Season $season';
  }

  @override
  String get airStatusUnclear => 'Unclear';
}

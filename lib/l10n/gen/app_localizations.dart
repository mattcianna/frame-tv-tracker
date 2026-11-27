import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh'),
  ];

  /// Application brand name
  ///
  /// In en, this message translates to:
  /// **'Frame'**
  String get appTitle;

  /// Application tagline
  ///
  /// In en, this message translates to:
  /// **'Your TV & anime episode progress tracker'**
  String get appTagline;

  /// Login screen title
  ///
  /// In en, this message translates to:
  /// **'Sign in to Frame'**
  String get loginTitle;

  /// Sign up screen title
  ///
  /// In en, this message translates to:
  /// **'Create Frame account'**
  String get signUpTitle;

  /// Email input field label
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// Password input field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Display name input field label
  ///
  /// In en, this message translates to:
  /// **'Display name (optional)'**
  String get displayNameLabel;

  /// Sign in button text
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signInButton;

  /// Sign up button text
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get signUpButton;

  /// Switch from sign in to sign up
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get switchToSignUp;

  /// Switch from sign up to sign in
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get switchToSignIn;

  /// Sign in with Google button
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// Developer sign in button
  ///
  /// In en, this message translates to:
  /// **'QA Test Account Sign-In'**
  String get devQuickLoginButton;

  /// Auth error message for invalid credentials
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password.'**
  String get authInvalidCredentialsError;

  /// Auth error message when email is taken
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get authEmailAlreadyInUseError;

  /// Auth error message for weak password
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters.'**
  String get authWeakPasswordError;

  /// Auth error message for network failure
  ///
  /// In en, this message translates to:
  /// **'Network error. Check your connection and try again.'**
  String get authNetworkError;

  /// Auth error message for cancelled Google sign-in
  ///
  /// In en, this message translates to:
  /// **'Google sign-in was cancelled.'**
  String get authGoogleCancelledError;

  /// Generic authentication error message
  ///
  /// In en, this message translates to:
  /// **'Authentication failed. Please try again.'**
  String get authUnknownError;

  /// Validation error for missing email
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get authEmailRequiredError;

  /// Validation error for missing password
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get authPasswordRequiredError;

  /// Bottom nav library tab label
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// Bottom nav discover tab label
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get navDiscover;

  /// Bottom nav history tab label
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// Bottom nav settings tab label
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Filter status for all series
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get statusAll;

  /// Watch status watching
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get statusWatching;

  /// Watch status plan to watch
  ///
  /// In en, this message translates to:
  /// **'Plan to Watch'**
  String get statusPlanToWatch;

  /// Watch status completed
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// Watch status on hold
  ///
  /// In en, this message translates to:
  /// **'On Hold'**
  String get statusOnHold;

  /// Watch status dropped
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get statusDropped;

  /// Library view title
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// Home section title for watching series
  ///
  /// In en, this message translates to:
  /// **'Watching'**
  String get homeSectionWatching;

  /// Home section title for caught up series
  ///
  /// In en, this message translates to:
  /// **'Caught Up'**
  String get homeSectionCaughtUp;

  /// Home section title for on hold or finished series
  ///
  /// In en, this message translates to:
  /// **'On Hold / Finished'**
  String get homeSectionOnHoldFinished;

  /// Header when user has watched all available episodes
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up!'**
  String get homeUpToDateTitle;

  /// Description when user has watched all available episodes
  ///
  /// In en, this message translates to:
  /// **'No unwatched episodes waiting for you.'**
  String get homeUpToDateDescription;

  /// Action button to discover new shows
  ///
  /// In en, this message translates to:
  /// **'Discover Shows'**
  String get homeUpToDateAction;

  /// Action to mark all episodes caught up
  ///
  /// In en, this message translates to:
  /// **'Mark all aired episodes as watched'**
  String get markAllCaughtUpAction;

  /// Accessibility action to collapse or expand a section
  ///
  /// In en, this message translates to:
  /// **'Toggle {section} section'**
  String sectionCollapseSemantics(String section);

  /// Hint text for library filter search bar
  ///
  /// In en, this message translates to:
  /// **'Filter library...'**
  String get librarySearchHint;

  /// Empty state title for library
  ///
  /// In en, this message translates to:
  /// **'Your library is empty'**
  String get libraryEmptyTitle;

  /// Empty state description for library
  ///
  /// In en, this message translates to:
  /// **'Search TMDB & AniList to track TV series, anime, seasons, and episodes.'**
  String get libraryEmptyDescription;

  /// Action button on empty library
  ///
  /// In en, this message translates to:
  /// **'Discover Shows'**
  String get libraryEmptyAction;

  /// Empty state title when search or filter has no results
  ///
  /// In en, this message translates to:
  /// **'No titles match this filter'**
  String get libraryFilterEmptyTitle;

  /// Empty state description when filter has no results
  ///
  /// In en, this message translates to:
  /// **'Try clearing your search or selecting another watch status.'**
  String get libraryFilterEmptyDescription;

  /// Action button to clear active filters
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get libraryClearFilters;

  /// Count of unwatched episodes badge
  ///
  /// In en, this message translates to:
  /// **'{count} unwatched'**
  String libraryUnwatchedEpisodes(int count);

  /// Last watched episode label
  ///
  /// In en, this message translates to:
  /// **'Ep. {episode}'**
  String episodesWatchedProgress(String episode);

  /// Action to remove series from library
  ///
  /// In en, this message translates to:
  /// **'Remove from library'**
  String get removeFromLibrary;

  /// Confirmation title for removing series
  ///
  /// In en, this message translates to:
  /// **'Remove from library?'**
  String get removeFromLibraryConfirmTitle;

  /// Confirmation message for removing series
  ///
  /// In en, this message translates to:
  /// **'This removes the series and its watch progress from your profile. Watch history events remain intact.'**
  String get removeFromLibraryConfirmBody;

  /// Cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// Confirm button label
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmAction;

  /// Remove button label
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeAction;

  /// Retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryAction;

  /// Refresh button tooltip
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshTooltip;

  /// Save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// Delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// Edit button label
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// Close button label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeAction;

  /// Loading indicator label
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingLabel;

  /// Generic error title
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get genericErrorTitle;

  /// Discover view title
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get discoverTitle;

  /// Search input hint for discover view
  ///
  /// In en, this message translates to:
  /// **'Search TV series & anime...'**
  String get discoverSearchHint;

  /// Header for trending shows in discover
  ///
  /// In en, this message translates to:
  /// **'Trending & Popular'**
  String get discoverPopularHeader;

  /// Header for search results
  ///
  /// In en, this message translates to:
  /// **'Search results'**
  String get discoverResultsHeader;

  /// Title when search returns no shows
  ///
  /// In en, this message translates to:
  /// **'No series found'**
  String get discoverEmptyTitle;

  /// Description when search returns no shows
  ///
  /// In en, this message translates to:
  /// **'No matching series or anime found for your query.'**
  String get discoverEmptyDescription;

  /// Error message when rate limited
  ///
  /// In en, this message translates to:
  /// **'API rate limit reached. Please wait a moment and retry.'**
  String get discoverRateLimitError;

  /// Notice when offline
  ///
  /// In en, this message translates to:
  /// **'Offline mode: showing cached results where available.'**
  String get discoverOfflineNotice;

  /// Details view title
  ///
  /// In en, this message translates to:
  /// **'Series Details'**
  String get seriesDetailTitle;

  /// Add show to library button
  ///
  /// In en, this message translates to:
  /// **'Add to Library'**
  String get addToLibrary;

  /// Indicates show is in library
  ///
  /// In en, this message translates to:
  /// **'In Library'**
  String get inLibrary;

  /// Change watch status button
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get changeStatus;

  /// Overview/synopsis section title
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get synopsisTitle;

  /// Fallback text when overview is missing
  ///
  /// In en, this message translates to:
  /// **'No overview available.'**
  String get noSynopsis;

  /// Episodes progress count
  ///
  /// In en, this message translates to:
  /// **'Ep. {watched} / {total}'**
  String episodesProgressFraction(int watched, int total);

  /// Countdown to next episode air date
  ///
  /// In en, this message translates to:
  /// **'Ep. {episode} airs in {days}d {hours}h'**
  String nextEpisodeCountdown(String episode, int days, int hours);

  /// Next airing date label
  ///
  /// In en, this message translates to:
  /// **'Next air date: {date}'**
  String nextAirDateLabel(String date);

  /// Badge indicating title is an anime
  ///
  /// In en, this message translates to:
  /// **'Anime'**
  String get animeBadgeLabel;

  /// Studio production label
  ///
  /// In en, this message translates to:
  /// **'Studio'**
  String get studioLabel;

  /// Score/rating label
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get scoreLabel;

  /// Air status label
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// Broadcasting network label
  ///
  /// In en, this message translates to:
  /// **'Network'**
  String get networkLabel;

  /// Genres section label
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genresLabel;

  /// First air date label
  ///
  /// In en, this message translates to:
  /// **'First aired'**
  String get firstAirDateLabel;

  /// Watch providers section title
  ///
  /// In en, this message translates to:
  /// **'Where to Watch'**
  String get watchProvidersTitle;

  /// Streaming option tab or section
  ///
  /// In en, this message translates to:
  /// **'Stream'**
  String get watchProvidersStream;

  /// Purchase option tab or section
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get watchProvidersBuy;

  /// Rent option tab or section
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get watchProvidersRent;

  /// Message when no providers exist in the user's region
  ///
  /// In en, this message translates to:
  /// **'No streaming providers found in {region}.'**
  String noWatchProviders(String region);

  /// Action button to open YouTube trailer
  ///
  /// In en, this message translates to:
  /// **'Watch Trailer'**
  String get watchTrailerAction;

  /// Notice when trailer is not found
  ///
  /// In en, this message translates to:
  /// **'No trailer available.'**
  String get trailerUnavailable;

  /// JustWatch data credit attribution
  ///
  /// In en, this message translates to:
  /// **'Streaming data provided by JustWatch'**
  String get justWatchAttribution;

  /// Seasons and episodes header
  ///
  /// In en, this message translates to:
  /// **'Seasons & Episodes'**
  String get seasonsAndEpisodesTitle;

  /// Season title label
  ///
  /// In en, this message translates to:
  /// **'Season {number}'**
  String seasonLabel(String number);

  /// Label for season 0 / specials / OVAs
  ///
  /// In en, this message translates to:
  /// **'Specials / OVAs'**
  String get specialsLabel;

  /// Episode number label
  ///
  /// In en, this message translates to:
  /// **'Ep. {number}'**
  String episodeLabel(String number);

  /// Standard episode key notation
  ///
  /// In en, this message translates to:
  /// **'S{season}E{episode}'**
  String episodeKeyFormat(String season, String episode);

  /// Tooltip to mark episode watched
  ///
  /// In en, this message translates to:
  /// **'Mark episode as watched'**
  String get markEpisodeWatchedTooltip;

  /// Tooltip to mark episode unwatched
  ///
  /// In en, this message translates to:
  /// **'Mark episode as unwatched'**
  String get markEpisodeUnwatchedTooltip;

  /// Tooltip to mark entire season watched
  ///
  /// In en, this message translates to:
  /// **'Mark season as watched'**
  String get markSeasonWatchedTooltip;

  /// Tooltip to mark all previous episodes watched
  ///
  /// In en, this message translates to:
  /// **'Mark previous episodes as watched'**
  String get markPreviousWatchedTooltip;

  /// Bulk mark previous dialog title
  ///
  /// In en, this message translates to:
  /// **'Mark previous episodes as watched?'**
  String get bulkWatchSheetTitle;

  /// Bulk mark previous confirmation message
  ///
  /// In en, this message translates to:
  /// **'Mark {episodeKey} and all {count} previous unwatched episodes as watched in your library?'**
  String bulkWatchSheetMessage(String episodeKey, int count);

  /// Bulk mark confirm button label
  ///
  /// In en, this message translates to:
  /// **'Mark {count} Episodes'**
  String bulkWatchSheetConfirm(int count);

  /// Notice when all previous episodes are already marked watched
  ///
  /// In en, this message translates to:
  /// **'All previous episodes up to {episodeKey} are already watched.'**
  String bulkWatchAllAlreadyWatched(String episodeKey);

  /// Episode original broadcast date
  ///
  /// In en, this message translates to:
  /// **'Aired {date}'**
  String episodeAirDateLabel(String date);

  /// Fallback text when episode overview is empty
  ///
  /// In en, this message translates to:
  /// **'No episode description available.'**
  String get episodeOverviewEmpty;

  /// Season progress ratio
  ///
  /// In en, this message translates to:
  /// **'{watched}/{total} watched'**
  String seasonProgressSummary(int watched, int total);

  /// Continue watching button label
  ///
  /// In en, this message translates to:
  /// **'Continue {episodeKey}'**
  String continueEpisodeLabel(String episodeKey);

  /// Household profiles title
  ///
  /// In en, this message translates to:
  /// **'Profiles'**
  String get profilesTitle;

  /// Switch profile prompt
  ///
  /// In en, this message translates to:
  /// **'Who is watching?'**
  String get switchProfileTitle;

  /// Button to create new household profile
  ///
  /// In en, this message translates to:
  /// **'Add Profile'**
  String get addProfileButton;

  /// Title for editing household profile
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfileTitle;

  /// Title for creating new profile
  ///
  /// In en, this message translates to:
  /// **'Create Profile'**
  String get newProfileTitle;

  /// Label for profile name input
  ///
  /// In en, this message translates to:
  /// **'Profile name'**
  String get profileNameLabel;

  /// Validation error for profile name
  ///
  /// In en, this message translates to:
  /// **'Please enter a profile name.'**
  String get profileNameRequired;

  /// Label for avatar color selector
  ///
  /// In en, this message translates to:
  /// **'Avatar Color'**
  String get avatarColorLabel;

  /// Label for avatar icon selector
  ///
  /// In en, this message translates to:
  /// **'Avatar Icon'**
  String get avatarIconLabel;

  /// Switch for kids profile
  ///
  /// In en, this message translates to:
  /// **'Kids Profile'**
  String get kidsProfileToggle;

  /// Description of kids profile mode
  ///
  /// In en, this message translates to:
  /// **'Restricts content to age-appropriate titles.'**
  String get kidsProfileDescription;

  /// Button to delete a household profile
  ///
  /// In en, this message translates to:
  /// **'Delete Profile'**
  String get deleteProfileButton;

  /// Confirmation title for deleting profile
  ///
  /// In en, this message translates to:
  /// **'Delete profile {name}?'**
  String deleteProfileConfirmTitle(String name);

  /// Confirmation body for deleting profile
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete this profile, its library, and watch progress. This action cannot be undone.'**
  String get deleteProfileConfirmBody;

  /// Error preventing deletion of last profile
  ///
  /// In en, this message translates to:
  /// **'You cannot delete the only profile.'**
  String get cannotDeleteLastProfile;

  /// Badge indicating active profile
  ///
  /// In en, this message translates to:
  /// **'Active Profile'**
  String get activeProfileIndicator;

  /// Button to enter manage profiles screen
  ///
  /// In en, this message translates to:
  /// **'Manage Profiles'**
  String get manageProfilesButton;

  /// Watch history screen title
  ///
  /// In en, this message translates to:
  /// **'Watch History'**
  String get historyTitle;

  /// Empty state title for watch history
  ///
  /// In en, this message translates to:
  /// **'No watch history yet'**
  String get historyEmptyTitle;

  /// Empty state description for watch history
  ///
  /// In en, this message translates to:
  /// **'Watch an episode or season to start tracking your timeline.'**
  String get historyEmptyDescription;

  /// History event for single episode
  ///
  /// In en, this message translates to:
  /// **'Watched {episodeKey} of {seriesTitle}'**
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle);

  /// History event for full season
  ///
  /// In en, this message translates to:
  /// **'Completed Season {season} of {seriesTitle} ({count} ep.)'**
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  );

  /// History event for bulk marked episodes
  ///
  /// In en, this message translates to:
  /// **'Marked {count} episodes watched of {seriesTitle}'**
  String historyActionBulkWatched(int count, String seriesTitle);

  /// Button to clear watch history
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get historyClearButton;

  /// Confirmation dialog title for clearing history
  ///
  /// In en, this message translates to:
  /// **'Clear Watch History?'**
  String get historyClearConfirmTitle;

  /// Confirmation dialog message for clearing history
  ///
  /// In en, this message translates to:
  /// **'This removes all logged watch history entries. Your library progress remains unchanged.'**
  String get historyClearConfirmBody;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Settings section for account
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccountSection;

  /// Current logged in email address
  ///
  /// In en, this message translates to:
  /// **'Signed in as {email}'**
  String settingsSignedInAs(String email);

  /// Settings section for profiles
  ///
  /// In en, this message translates to:
  /// **'Household Profiles'**
  String get settingsProfilesSection;

  /// Settings section for theme and appearance
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// Theme selector title
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsThemeMode;

  /// Light theme name
  ///
  /// In en, this message translates to:
  /// **'Daylight Ticket Cream'**
  String get settingsThemeLight;

  /// Dark theme name
  ///
  /// In en, this message translates to:
  /// **'Theater OLED'**
  String get settingsThemeDark;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get settingsThemeSystem;

  /// Application display language selector
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get settingsUiLanguage;

  /// Metadata/synopsis content language
  ///
  /// In en, this message translates to:
  /// **'Preferred Content Language'**
  String get settingsContentLocale;

  /// Streaming providers country region
  ///
  /// In en, this message translates to:
  /// **'Streaming Region'**
  String get settingsWatchRegion;

  /// Settings section for push notifications
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotificationsSection;

  /// Toggle switch for episode notifications
  ///
  /// In en, this message translates to:
  /// **'New Episode Release Alerts'**
  String get settingsNotificationsToggle;

  /// Subtitle describing notifications feature
  ///
  /// In en, this message translates to:
  /// **'Receive alerts when tracked shows or anime release new episodes.'**
  String get settingsNotificationsSubtitle;

  /// Button to resync push token
  ///
  /// In en, this message translates to:
  /// **'Sync Push Notifications Token'**
  String get settingsSyncTokenButton;

  /// Snackbar message when token is synced
  ///
  /// In en, this message translates to:
  /// **'Push notifications token synced successfully.'**
  String get settingsTokenSyncedMessage;

  /// Settings section for storage and cache
  ///
  /// In en, this message translates to:
  /// **'Data & Storage'**
  String get settingsStorageSection;

  /// Button to clear local API cache
  ///
  /// In en, this message translates to:
  /// **'Clear Local Cache'**
  String get settingsClearCacheButton;

  /// Snackbar message when cache is cleared
  ///
  /// In en, this message translates to:
  /// **'Local cache cleared.'**
  String get settingsCacheClearedMessage;

  /// Snackbar message when preferences are saved
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSavedMessage;

  /// Sign out button
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get settingsSignOutButton;

  /// Sign out dialog title
  ///
  /// In en, this message translates to:
  /// **'Sign out of Frame?'**
  String get settingsSignOutConfirmTitle;

  /// Sign out dialog message
  ///
  /// In en, this message translates to:
  /// **'Your library and watch history remain safely backed up in the cloud.'**
  String get settingsSignOutConfirmBody;

  /// Settings section for app info
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// App version label
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsAppVersion(String version);

  /// Accessibility semantics for series card
  ///
  /// In en, this message translates to:
  /// **'{title}, {status}, {watched} of {total} episodes watched'**
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  );

  /// Accessibility semantics for anime card
  ///
  /// In en, this message translates to:
  /// **'{title}, Anime, {status}'**
  String seriesCardAnimeSemantics(String title, String status);

  /// Accessibility semantics for unwatched count
  ///
  /// In en, this message translates to:
  /// **'{count} unwatched episodes'**
  String seriesCardUnwatchedSemantics(int count);

  /// Accessibility semantics for completion percentage
  ///
  /// In en, this message translates to:
  /// **'{percent}% completed'**
  String seriesCardProgressSemantics(int percent);

  /// Accessibility semantics for status filter chip
  ///
  /// In en, this message translates to:
  /// **'{label} filter status'**
  String statusChipSemantics(String label);

  /// Accessibility semantics for mark watched button
  ///
  /// In en, this message translates to:
  /// **'Mark {episodeKey} as watched'**
  String episodeRowMarkWatchedSemantics(String episodeKey);

  /// Accessibility semantics for mark unwatched button
  ///
  /// In en, this message translates to:
  /// **'Mark {episodeKey} as unwatched'**
  String episodeRowMarkUnwatchedSemantics(String episodeKey);

  /// Accessibility semantics for mark previous watched button
  ///
  /// In en, this message translates to:
  /// **'Mark previous episodes as watched up to {episodeKey}'**
  String episodeRowMarkPreviousSemantics(String episodeKey);

  /// Accessibility tap hint for episode row
  ///
  /// In en, this message translates to:
  /// **'Toggle watched state'**
  String get episodeRowTapHint;

  /// Accessibility long press hint for episode row
  ///
  /// In en, this message translates to:
  /// **'Mark previous episodes as watched'**
  String get episodeRowLongPressHint;

  /// Accessibility semantics for season action
  ///
  /// In en, this message translates to:
  /// **'{action}: Season {seasonNumber}'**
  String seasonTileMarkSemantics(String action, String seasonNumber);

  /// Progress header summary text
  ///
  /// In en, this message translates to:
  /// **'{watched} of {total} episodes'**
  String progressHeaderSummary(int watched, int total);

  /// Accessibility semantics for progress header
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete, {watched} of {total} episodes watched'**
  String progressHeaderSemantics(int percent, int watched, int total);

  /// Accessibility semantics for backdrop image
  ///
  /// In en, this message translates to:
  /// **'Backdrop banner for {title}'**
  String progressHeaderBackdropSemantics(String title);

  /// Accessibility semantics for poster image
  ///
  /// In en, this message translates to:
  /// **'Poster for {title}'**
  String progressHeaderPosterSemantics(String title);

  /// Quick action button to mark episode watched
  ///
  /// In en, this message translates to:
  /// **'Watch {episodeKey}'**
  String homeQuickMarkWatchedLabel(String episodeKey);

  /// Accessibility semantics for quick mark watched action
  ///
  /// In en, this message translates to:
  /// **'Watch {episodeKey}, mark {title} {episodeKey} as watched'**
  String homeQuickMarkWatchedSemantics(String title, String episodeKey);

  /// Snackbar message after quick mark watched
  ///
  /// In en, this message translates to:
  /// **'Marked {title} {episodeKey} as watched'**
  String homeQuickMarkWatchedSuccess(String title, String episodeKey);

  /// Details quick mark watched button label
  ///
  /// In en, this message translates to:
  /// **'Mark {episodeKey} as watched'**
  String detailQuickMarkLatestLabel(String episodeKey);

  /// Accessibility semantics for details quick mark
  ///
  /// In en, this message translates to:
  /// **'Mark {episodeKey} as watched, latest unwatched episode of {title}'**
  String detailQuickMarkLatestSemantics(String episodeKey, String title);

  /// Tooltip to show password text
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPasswordTooltip;

  /// Tooltip to hide password text
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePasswordTooltip;

  /// Tooltip to clear search input
  ///
  /// In en, this message translates to:
  /// **'Clear search query'**
  String get clearSearchTooltip;

  /// Accessibility semantics for profile avatar
  ///
  /// In en, this message translates to:
  /// **'Profile avatar for {name}'**
  String profileAvatarSemantics(String name);

  /// Accessibility semantics for switching profile
  ///
  /// In en, this message translates to:
  /// **'Switch to profile {name}'**
  String switchProfileSemantics(String name);

  /// Error message when external URL fails to open
  ///
  /// In en, this message translates to:
  /// **'Unable to open link in external browser.'**
  String get externalLinkError;

  /// Notice when episode is unavailable
  ///
  /// In en, this message translates to:
  /// **'This episode is currently unavailable.'**
  String get episodeUnavailableNotice;

  /// Air status indicator for currently running or returning series
  ///
  /// In en, this message translates to:
  /// **'Ongoing'**
  String get airStatusOngoing;

  /// Air status indicator for ended or canceled series
  ///
  /// In en, this message translates to:
  /// **'Concluded'**
  String get airStatusConcluded;

  /// Home section title for completed concluded series
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get homeSectionCompleted;

  /// Home section title for paused or dropped series
  ///
  /// In en, this message translates to:
  /// **'On Hold / Dropped'**
  String get homeSectionOnHoldDropped;

  /// Badge label for future unaired episodes
  ///
  /// In en, this message translates to:
  /// **'Unaired'**
  String get episodeUpcomingBadge;

  /// Summary of watched aired episodes versus upcoming unaired episodes
  ///
  /// In en, this message translates to:
  /// **'{watched}/{aired} aired • {upcoming} unaired'**
  String seasonProgressAiredSummary(int watched, int aired, int upcoming);

  /// Notice when a season has no broadcast episodes yet
  ///
  /// In en, this message translates to:
  /// **'No aired episodes in this season yet.'**
  String get noAiredEpisodesNotice;

  /// Hint explaining that Completed status requires the series to be concluded
  ///
  /// In en, this message translates to:
  /// **'Only available once the series concludes; watch all aired episodes to appear in Caught Up.'**
  String get statusCompletedConcludedOnlyHint;

  /// Hint indicating that a concluded series with all aired episodes watched is considered completed
  ///
  /// In en, this message translates to:
  /// **'All aired episodes are watched — this concluded series is Completed.'**
  String get statusWatchingAutoCompletedHint;

  /// Home section title for upcoming episode and season countdowns
  ///
  /// In en, this message translates to:
  /// **'Countdown'**
  String get homeSectionCountdown;

  /// Countdown badge text when an episode airs today
  ///
  /// In en, this message translates to:
  /// **'Airs today'**
  String get countdownToday;

  /// Countdown badge text when an episode airs tomorrow
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get countdownTomorrow;

  /// Countdown label indicating days remaining until air date
  ///
  /// In en, this message translates to:
  /// **'In {days}d'**
  String countdownInDays(int days);

  /// Countdown label indicating days and hours remaining
  ///
  /// In en, this message translates to:
  /// **'{days}d {hours}h'**
  String countdownInDaysHours(int days, int hours);

  /// Countdown label indicating hours and minutes remaining
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String countdownInHoursMinutes(int hours, int minutes);

  /// Season label on countdown card
  ///
  /// In en, this message translates to:
  /// **'Season {season}'**
  String countdownSeasonLabel(String season);

  /// Air status indicator when broadcast status is unconfirmed or unclear
  ///
  /// In en, this message translates to:
  /// **'Unclear'**
  String get airStatusUnclear;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'en',
    'es',
    'fr',
    'hi',
    'it',
    'ja',
    'pt',
    'ru',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline =>
      'আপনার টিভি ও অ্যানিমে পর্ব ট্র্যাক করার বিশ্বস্ত সঙ্গী';

  @override
  String get loginTitle => 'Frame এ সাইন ইন করুন';

  @override
  String get signUpTitle => 'Frame অ্যাকাউন্ট তৈরি করুন';

  @override
  String get emailLabel => 'ইমেইল';

  @override
  String get passwordLabel => 'পাসওয়ার্ড';

  @override
  String get displayNameLabel => 'প্রদর্শনের নাম (ঐচ্ছিক)';

  @override
  String get signInButton => 'সাইন ইন করুন';

  @override
  String get signUpButton => 'অ্যাকাউন্ট তৈরি করুন';

  @override
  String get switchToSignUp => 'নতুন ব্যবহারকারী? একটি অ্যাকাউন্ট তৈরি করুন';

  @override
  String get switchToSignIn => 'ইতিমধ্যে অ্যাকাউন্ট আছে? সাইন ইন করুন';

  @override
  String get continueWithGoogle => 'Google দিয়ে চালিয়ে যান';

  @override
  String get devQuickLoginButton => 'QA টেস্ট অ্যাকাউন্ট সাইন-ইন';

  @override
  String get authInvalidCredentialsError => 'ভুল ইমেইল বা পাসওয়ার্ড।';

  @override
  String get authEmailAlreadyInUseError =>
      'এই ইমেইল দিয়ে ইতিমধ্যে একটি অ্যাকাউন্ট রয়েছে।';

  @override
  String get authWeakPasswordError => 'পাসওয়ার্ড কমপক্ষে ৬ অক্ষরের হতে হবে।';

  @override
  String get authNetworkError =>
      'নেটওয়ার্ক ত্রুটি। সংযোগ পরীক্ষা করে পুনরায় চেষ্টা করুন।';

  @override
  String get authGoogleCancelledError => 'Google সাইন-ইন বাতিল করা হয়েছে।';

  @override
  String get authUnknownError =>
      'প্রমাণীকরণ ব্যর্থ হয়েছে। দয়া করে আবার চেষ্টা করুন।';

  @override
  String get authEmailRequiredError => 'আপনার ইমেইল ঠিকানা লিখুন।';

  @override
  String get authPasswordRequiredError => 'আপনার পাসওয়ার্ড লিখুন।';

  @override
  String get navLibrary => 'লাইব্রেরি';

  @override
  String get navDiscover => 'আবিষ্কার';

  @override
  String get navHistory => 'ইতিহাস';

  @override
  String get navSettings => 'সেটিংস';

  @override
  String get statusAll => 'সব';

  @override
  String get statusWatching => 'দেখছি';

  @override
  String get statusPlanToWatch => 'দেখার পরিকল্পনা';

  @override
  String get statusCompleted => 'সম্পন্ন';

  @override
  String get statusOnHold => 'স্থগিত';

  @override
  String get statusDropped => 'পরিত্যক্ত';

  @override
  String get libraryTitle => 'লাইব্রেরি';

  @override
  String get homeSectionWatching => 'বর্তমানে দেখছি';

  @override
  String get homeSectionCaughtUp => 'আপ টু ডেট';

  @override
  String get homeSectionOnHoldFinished => 'স্থগিত / সমাপ্ত';

  @override
  String get homeUpToDateTitle => 'আপনি সব পর্ব দেখে ফেলেছেন!';

  @override
  String get homeUpToDateDescription => 'আপনার কোনো না দেখা পর্ব বাকি নেই।';

  @override
  String get homeUpToDateAction => 'নতুন শো খুঁজুন';

  @override
  String get markAllCaughtUpAction =>
      'প্রচারিত সমস্ত পর্ব দেখা হয়েছে হিসেবে চিহ্নিত করুন';

  @override
  String sectionCollapseSemantics(String section) {
    return '$section বিভাগ টগল করুন';
  }

  @override
  String get librarySearchHint => 'লাইব্রেরি ফিল্টার করুন...';

  @override
  String get libraryEmptyTitle => 'আপনার লাইব্রেরি খালি';

  @override
  String get libraryEmptyDescription =>
      'টিভি সিরিজ, অ্যানিমে, সিজন এবং পর্ব ট্র্যাক করতে TMDB ও AniList অনুসন্ধান করুন।';

  @override
  String get libraryEmptyAction => 'শো আবিষ্কার করুন';

  @override
  String get libraryFilterEmptyTitle =>
      'এই ফিল্টারের সাথে কোনো শিরোনাম মেলে না';

  @override
  String get libraryFilterEmptyDescription =>
      'আপনার অনুসন্ধান মুছে ফেলার বা অন্য স্ট্যাটাস নির্বাচন করার চেষ্টা করুন।';

  @override
  String get libraryClearFilters => 'ফিল্টার সাফ করুন';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$countটি না দেখা';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'পর্ব $episode';
  }

  @override
  String get removeFromLibrary => 'লাইব্রেরি থেকে সরান';

  @override
  String get removeFromLibraryConfirmTitle => 'লাইব্রেরি থেকে সরাতে চান?';

  @override
  String get removeFromLibraryConfirmBody =>
      'এটি আপনার প্রোফাইল থেকে সিরিজ এবং এর দেখার অগ্রগতি সরিয়ে দেবে। ইতিহাস অক্ষত থাকবে।';

  @override
  String get cancelAction => 'বাতিল';

  @override
  String get confirmAction => 'নিশ্চিত করুন';

  @override
  String get removeAction => 'সরান';

  @override
  String get retryAction => 'আবার চেষ্টা করুন';

  @override
  String get refreshTooltip => 'রিফ্রেশ';

  @override
  String get saveAction => 'সংরক্ষণ করুন';

  @override
  String get deleteAction => 'মুছুন';

  @override
  String get editAction => 'সম্পাদনা';

  @override
  String get closeAction => 'বন্ধ করুন';

  @override
  String get loadingLabel => 'লোড হচ্ছে...';

  @override
  String get genericErrorTitle => 'কিছু ভুল হয়েছে';

  @override
  String get discoverTitle => 'আবিষ্কার';

  @override
  String get discoverSearchHint => 'টিভি সিরিজ ও অ্যানিমে খুঁজুন...';

  @override
  String get discoverPopularHeader => 'জনপ্রিয় ও ট্রেন্ডিং';

  @override
  String get discoverResultsHeader => 'অনুসন্ধানের ফলাফল';

  @override
  String get discoverEmptyTitle => 'কোনো সিরিজ পাওয়া যায়নি';

  @override
  String get discoverEmptyDescription =>
      'আপনার অনুসন্ধানের সাথে মিলে এমন কোনো সিরিজ বা অ্যানিমে নেই।';

  @override
  String get discoverRateLimitError =>
      'API অনুরোধের সীমা পূর্ণ হয়েছে। দয়া করে কিছুক্ষণ অপেক্ষা করে আবার চেষ্টা করুন।';

  @override
  String get discoverOfflineNotice =>
      'অফলাইন মোড: ক্যাশ করা ফলাফল দেখানো হচ্ছে।';

  @override
  String get seriesDetailTitle => 'সিরিজের বিবরণ';

  @override
  String get addToLibrary => 'লাইব্রেরিতে যোগ করুন';

  @override
  String get inLibrary => 'লাইব্রেরিতে সংরক্ষিত';

  @override
  String get changeStatus => 'স্ট্যাটাস পরিবর্তন করুন';

  @override
  String get synopsisTitle => 'সারসংক্ষেপ';

  @override
  String get noSynopsis => 'কোনো বিবরণ পাওয়া যায়নি।';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'পর্ব $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'পর্ব $episode সম্প্রচারিত হবে $days দিন $hours ঘণ্টায়';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'পরবর্তী সম্প্রচারের তারিখ: $date';
  }

  @override
  String get animeBadgeLabel => 'অ্যানিমে';

  @override
  String get studioLabel => 'স্টুডিও';

  @override
  String get scoreLabel => 'স্কোর';

  @override
  String get statusLabel => 'অবস্থা';

  @override
  String get networkLabel => 'নেটওয়ার্ক';

  @override
  String get genresLabel => 'ধরণ';

  @override
  String get firstAirDateLabel => 'প্রথম প্রচার';

  @override
  String get watchProvidersTitle => 'কোথায় দেখবেন';

  @override
  String get watchProvidersStream => 'স্ট্রিম';

  @override
  String get watchProvidersBuy => 'কিনুন';

  @override
  String get watchProvidersRent => 'ভাড়া';

  @override
  String noWatchProviders(String region) {
    return '$region-এ কোনো স্ট্রিমিং পরিষেবা পাওয়া যায়নি।';
  }

  @override
  String get watchTrailerAction => 'ট্রেলার দেখুন';

  @override
  String get trailerUnavailable => 'কোনো ট্রেলার উপলব্ধ নেই।';

  @override
  String get justWatchAttribution => 'স্ট্রিমিং ডেটা JustWatch দ্বারা সরবরাহিত';

  @override
  String get seasonsAndEpisodesTitle => 'মৌসুম ও পর্ব';

  @override
  String seasonLabel(String number) {
    return 'মৌসুম $number';
  }

  @override
  String get specialsLabel => 'স্পেশাল / ওভা';

  @override
  String episodeLabel(String number) {
    return 'পর্ব $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip =>
      'পর্বটি দেখা হয়েছে হিসেবে চিহ্নিত করুন';

  @override
  String get markEpisodeUnwatchedTooltip =>
      'পর্বটি না দেখা হিসেবে চিহ্নিত করুন';

  @override
  String get markSeasonWatchedTooltip =>
      'সম্পূর্ণ মৌসুম দেখা হয়েছে চিহ্নিত করুন';

  @override
  String get markPreviousWatchedTooltip =>
      'আগের সমস্ত পর্ব দেখা হয়েছে হিসেবে চিহ্নিত করুন';

  @override
  String get bulkWatchSheetTitle =>
      'পূর্ববর্তী পর্বগুলো দেখা হয়েছে হিসেবে চিহ্নিত করবেন?';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return 'আপনার লাইব্রেরিতে $episodeKey এবং আগের সমস্ত $countটি না দেখা পর্ব দেখা হয়েছে হিসেবে চিহ্নিত করবেন?';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return '$countটি পর্ব চিহ্নিত করুন';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return '$episodeKey পর্যন্ত সমস্ত পূর্ববর্তী পর্ব ইতিমধ্যে দেখা হয়ে গেছে।';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'প্রচারিত $date';
  }

  @override
  String get episodeOverviewEmpty => 'কোনো পর্বের বিবরণ পাওয়া যায়নি।';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '$watched/$total দেখা হয়েছে';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return '$episodeKey চালিয়ে যান';
  }

  @override
  String get profilesTitle => 'প্রোফাইলসমূহ';

  @override
  String get switchProfileTitle => 'কে দেখছেন?';

  @override
  String get addProfileButton => 'প্রোফাইল যোগ করুন';

  @override
  String get editProfileTitle => 'প্রোফাইল সম্পাদনা করুন';

  @override
  String get newProfileTitle => 'নতুন প্রোফাইল তৈরি করুন';

  @override
  String get profileNameLabel => 'প্রোফাইলের নাম';

  @override
  String get profileNameRequired => 'দয়া করে একটি প্রোফাইলের নাম লিখুন।';

  @override
  String get avatarColorLabel => 'অ্যাভাটারের রঙ';

  @override
  String get avatarIconLabel => 'অ্যাভাটার আইকন';

  @override
  String get kidsProfileToggle => 'বাচ্চাদের প্রোফাইল';

  @override
  String get kidsProfileDescription =>
      'বয়স-উপযোগী শিরোনামে বিষয়বস্তু সীমাবদ্ধ করে।';

  @override
  String get deleteProfileButton => 'প্রোফাইল মুছুন';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'প্রোফাইল $name মুছে ফেলতে চান?';
  }

  @override
  String get deleteProfileConfirmBody =>
      'এটি এই প্রোফাইল, এর লাইব্রেরি এবং দেখার অগ্রগতি স্থায়ীভাবে মুছে ফেলবে। এই ক্রিয়াটি পূর্বাবস্থায় ফেরানো যাবে না।';

  @override
  String get cannotDeleteLastProfile =>
      'আপনি একমাত্র প্রোফাইলটি মুছতে পারবেন না।';

  @override
  String get activeProfileIndicator => 'সক্রিয় প্রোফাইল';

  @override
  String get manageProfilesButton => 'প্রোফাইল পরিচালনা করুন';

  @override
  String get historyTitle => 'দেখার ইতিহাস';

  @override
  String get historyEmptyTitle => 'এখনও কোনো দেখার ইতিহাস নেই';

  @override
  String get historyEmptyDescription =>
      'আপনার টাইমলাইন ট্র্যাক করা শুরু করতে একটি পর্ব বা মৌসুম দেখুন।';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return '$seriesTitle-এর $episodeKey দেখা হয়েছে';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return '$seriesTitle-এর মৌসুম $season সম্পন্ন ($countটি পর্ব)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return '$seriesTitle-এর $countটি পর্ব দেখা হয়েছে চিহ্নিত করা হয়েছে';
  }

  @override
  String get historyClearButton => 'ইতিহাস সাফ করুন';

  @override
  String get historyClearConfirmTitle => 'দেখার ইতিহাস কি মুছে ফেলতে চান?';

  @override
  String get historyClearConfirmBody =>
      'এটি সমস্ত লগ করা ইতিহাস সরিয়ে দেবে। আপনার লাইব্রেরির অগ্রগতি অপরিবর্তিত থাকবে।';

  @override
  String get settingsTitle => 'সেটিংস';

  @override
  String get settingsAccountSection => 'অ্যাকাউন্ট';

  @override
  String settingsSignedInAs(String email) {
    return '$email হিসেবে সাইন ইন করা আছে';
  }

  @override
  String get settingsProfilesSection => 'পারিবারিক প্রোফাইল';

  @override
  String get settingsAppearanceSection => 'চেহারা ও থিম';

  @override
  String get settingsThemeMode => 'থিম';

  @override
  String get settingsThemeLight => 'ডেলাইট টিকিট ক্রিম (Daylight Ticket Cream)';

  @override
  String get settingsThemeDark => 'থিয়েটার ওলেড (Theater OLED)';

  @override
  String get settingsThemeSystem => 'সিস্টেম ডিফল্ট';

  @override
  String get settingsUiLanguage => 'অ্যাপের ভাষা';

  @override
  String get settingsContentLocale => 'পছন্দের সামগ্রীর ভাষা';

  @override
  String get settingsWatchRegion => 'স্ট্রিমিং অঞ্চল';

  @override
  String get settingsNotificationsSection => 'বিজ্ঞপ্তি';

  @override
  String get settingsNotificationsToggle => 'নতুন পর্ব রিলিজ সতর্কতা';

  @override
  String get settingsNotificationsSubtitle =>
      'আপনার ট্র্যাক করা শো বা অ্যানিমের নতুন পর্ব এলে পুশ বিজ্ঞপ্তি পান।';

  @override
  String get settingsSyncTokenButton => 'পুশ বিজ্ঞপ্তি টোকেন সিঙ্ক করুন';

  @override
  String get settingsTokenSyncedMessage =>
      'পুশ বিজ্ঞপ্তি টোকেন সফলভাবে সিঙ্ক করা হয়েছে।';

  @override
  String get settingsStorageSection => 'ডেটা এবং স্টোরেজ';

  @override
  String get settingsClearCacheButton => 'স্থানীয় ক্যাশ মুছুন';

  @override
  String get settingsCacheClearedMessage => 'স্থানীয় ক্যাশ মুছে ফেলা হয়েছে।';

  @override
  String get settingsSavedMessage => 'সেটিংস সংরক্ষিত হয়েছে।';

  @override
  String get settingsSignOutButton => 'সাইন আউট';

  @override
  String get settingsSignOutConfirmTitle => 'Frame থেকে সাইন আউট করবেন?';

  @override
  String get settingsSignOutConfirmBody =>
      'আপনার লাইব্রেরি এবং দেখার ইতিহাস ক্লাউডে নিরাপদে ব্যাকআপ থাকবে।';

  @override
  String get settingsAboutSection => 'সম্পর্কে';

  @override
  String settingsAppVersion(String version) {
    return 'সংস্করণ $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title, $status, $totalটির মধ্যে $watchedটি পর্ব দেখা হয়েছে';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title, অ্যানিমে, $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$countটি না দেখা পর্ব';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '$percent% সম্পন্ন';
  }

  @override
  String statusChipSemantics(String label) {
    return '$label ফিল্টার স্ট্যাটাস';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return '$episodeKey দেখা হয়েছে হিসেবে চিহ্নিত করুন';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return '$episodeKey না দেখা হিসেবে চিহ্নিত করুন';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return '$episodeKey পর্যন্ত পূর্ববর্তী সমস্ত পর্ব দেখা হয়েছে হিসেবে চিহ্নিত করুন';
  }

  @override
  String get episodeRowTapHint => 'দেখা অবস্থা টগল করতে ট্যাপ করুন';

  @override
  String get episodeRowLongPressHint =>
      'পূর্ববর্তী পর্বগুলো দেখা হয়েছে হিসেবে চিহ্নিত করতে দীর্ঘক্ষণ চাপুন';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: মৌসুম $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$totalটির মধ্যে $watchedটি পর্ব';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '$percent% সম্পন্ন, $totalটির মধ্যে $watchedটি পর্ব দেখা হয়েছে';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return '$title-এর ব্যাকড্রপ ব্যানার';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return '$title-এর পোস্টার';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return '$episodeKey দেখুন';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return '$episodeKey দেখুন, $title-এর $episodeKey দেখা হয়েছে হিসেবে চিহ্নিত করুন';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return '$title-এর $episodeKey দেখা হয়েছে হিসেবে চিহ্নিত করা হয়েছে';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return '$episodeKey দেখা হয়েছে হিসেবে চিহ্নিত করুন';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return '$episodeKey দেখা হয়েছে হিসেবে চিহ্নিত করুন, এটি $title-এর সর্বশেষ না দেখা পর্ব';
  }

  @override
  String get showPasswordTooltip => 'পাসওয়ার্ড দেখান';

  @override
  String get hidePasswordTooltip => 'পাসওয়ার্ড লুকান';

  @override
  String get clearSearchTooltip => 'অনুসন্ধান সাফ করুন';

  @override
  String profileAvatarSemantics(String name) {
    return '$name-এর প্রোফাইল অ্যাভাটার';
  }

  @override
  String switchProfileSemantics(String name) {
    return '$name প্রোফাইলে পরিবর্তন করুন';
  }

  @override
  String get externalLinkError => 'বাহ্যিক ব্রাউজারে লিঙ্কটি খুলতে অক্ষম।';

  @override
  String get episodeUnavailableNotice => 'এই পর্বটি বর্তমানে অনুপলব্ধ।';

  @override
  String get airStatusOngoing => 'চলমান';

  @override
  String get airStatusConcluded => 'সমাপ্ত';

  @override
  String get homeSectionCompleted => 'সম্পন্ন';

  @override
  String get homeSectionOnHoldDropped => 'স্থগিত / পরিত্যক্ত';

  @override
  String get episodeUpcomingBadge => 'অপ্রচারিত';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '$watched/$airedটি প্রচারিত • $upcomingটি অপ্রচারিত';
  }

  @override
  String get noAiredEpisodesNotice =>
      'এই মৌসুমে এখনও কোনো পর্ব প্রচারিত হয়নি।';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'সিরিজ শেষ হলেই কেবল উপলব্ধ; প্রচারিত সমস্ত পর্ব দেখলে \'আপ টু ডেট\'-এ প্রদর্শিত হবে।';

  @override
  String get statusWatchingAutoCompletedHint =>
      'প্রচারিত সমস্ত পর্ব দেখা শেষ — এই সমাপ্ত সিরিজটি সম্পন্ন হয়েছে।';

  @override
  String get homeSectionCountdown => 'কাউন্টডাউন';

  @override
  String get countdownToday => 'আজ প্রচারিত হবে';

  @override
  String get countdownTomorrow => 'আগামীকাল';

  @override
  String countdownInDays(int days) {
    return '$days দিনে';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '$days দিন $hours ঘণ্টা';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '$hours ঘণ্টা $minutes মিনিট';
  }

  @override
  String countdownSeasonLabel(String season) {
    return 'মৌসুম $season';
  }

  @override
  String get airStatusUnclear => 'অনিশ্চিত';
}

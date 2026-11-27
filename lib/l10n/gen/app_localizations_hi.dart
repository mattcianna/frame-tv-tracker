// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'आपका टीवी और एनीमे एपिसोड प्रोग्रेस ट्रैकर';

  @override
  String get loginTitle => 'Frame में साइन इन करें';

  @override
  String get signUpTitle => 'Frame खाता बनाएं';

  @override
  String get emailLabel => 'ईमेल';

  @override
  String get passwordLabel => 'पासवर्ड';

  @override
  String get displayNameLabel => 'प्रदर्शित नाम (वैकल्पिक)';

  @override
  String get signInButton => 'साइन इन करें';

  @override
  String get signUpButton => 'खाता बनाएं';

  @override
  String get switchToSignUp => 'यहाँ नए हैं? खाता बनाएं';

  @override
  String get switchToSignIn => 'क्या आपके पास पहले से खाता है? साइन इन करें';

  @override
  String get continueWithGoogle => 'Google के साथ जारी रखें';

  @override
  String get devQuickLoginButton => 'QA परीक्षण खाता साइन-इन';

  @override
  String get authInvalidCredentialsError => 'अमान्य ईमेल या पासवर्ड।';

  @override
  String get authEmailAlreadyInUseError =>
      'इस ईमेल से जुड़ा एक खाता पहले से मौजूद है।';

  @override
  String get authWeakPasswordError =>
      'पासवर्ड कम से कम 6 अक्षरों का होना चाहिए।';

  @override
  String get authNetworkError =>
      'नेटवर्क त्रुटि। अपना कनेक्शन जांचें और पुनः प्रयास करें।';

  @override
  String get authGoogleCancelledError => 'Google साइन-इन रद्द कर दिया गया।';

  @override
  String get authUnknownError => 'प्रमाणीकरण विफल रहा। कृपया पुनः प्रयास करें।';

  @override
  String get authEmailRequiredError => 'अपना ईमेल पता दर्ज करें।';

  @override
  String get authPasswordRequiredError => 'अपना पासवर्ड दर्ज करें।';

  @override
  String get navLibrary => 'लाइब्रेरी';

  @override
  String get navDiscover => 'खोजें';

  @override
  String get navHistory => 'इतिहास';

  @override
  String get navSettings => 'सेटिंग्स';

  @override
  String get statusAll => 'सभी';

  @override
  String get statusWatching => 'देख रहे हैं';

  @override
  String get statusPlanToWatch => 'देखने की योजना';

  @override
  String get statusCompleted => 'पूर्ण';

  @override
  String get statusOnHold => 'रोक पर';

  @override
  String get statusDropped => 'छोड़ दिया';

  @override
  String get libraryTitle => 'लाइब्रेरी';

  @override
  String get homeSectionWatching => 'देख रहे हैं';

  @override
  String get homeSectionCaughtUp => 'अप टू डेट';

  @override
  String get homeSectionOnHoldFinished => 'रोक पर / समाप्त';

  @override
  String get homeUpToDateTitle => 'आप पूरी तरह से अप टू डेट हैं!';

  @override
  String get homeUpToDateDescription => 'कोई नया एपिसोड बाकी नहीं है।';

  @override
  String get homeUpToDateAction => 'नए शो खोजें';

  @override
  String get markAllCaughtUpAction =>
      'सभी प्रसारित एपिसोड देखे गए के रूप में चिह्नित करें';

  @override
  String sectionCollapseSemantics(String section) {
    return '$section अनुभाग टॉगल करें';
  }

  @override
  String get librarySearchHint => 'लाइब्रेरी में खोजें...';

  @override
  String get libraryEmptyTitle => 'आपकी लाइब्रेरी खाली है';

  @override
  String get libraryEmptyDescription =>
      'टीवी सीरीज़, एनीमे, सीज़न और एपिसोड को ट्रैक करने के लिए TMDB और AniList खोजें।';

  @override
  String get libraryEmptyAction => 'शो खोजें';

  @override
  String get libraryFilterEmptyTitle =>
      'इस फ़िल्टर से कोई शीर्षक मेल नहीं खाता';

  @override
  String get libraryFilterEmptyDescription =>
      'अपनी खोज साफ़ करने या कोई अन्य स्थिति चुनने का प्रयास करें।';

  @override
  String get libraryClearFilters => 'फ़िल्टर हटाएं';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count अनदेखे';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'एपिसोड $episode';
  }

  @override
  String get removeFromLibrary => 'लाइब्रेरी से हटाएं';

  @override
  String get removeFromLibraryConfirmTitle => 'लाइब्रेरी से हटाएं?';

  @override
  String get removeFromLibraryConfirmBody =>
      'यह आपके प्रोफ़ाइल से सीरीज़ और उसकी प्रगति को हटा देगा। इतिहास सुरक्षित रहेगा।';

  @override
  String get cancelAction => 'रद्द करें';

  @override
  String get confirmAction => 'पुष्टि करें';

  @override
  String get removeAction => 'हटाएं';

  @override
  String get retryAction => 'पुनः प्रयास करें';

  @override
  String get refreshTooltip => 'रीफ्रेश करें';

  @override
  String get saveAction => 'सहेजें';

  @override
  String get deleteAction => 'हटाएं';

  @override
  String get editAction => 'संपादित करें';

  @override
  String get closeAction => 'बंद करें';

  @override
  String get loadingLabel => 'लोड हो रहा है...';

  @override
  String get genericErrorTitle => 'कुछ गलत हो गया';

  @override
  String get discoverTitle => 'खोजें';

  @override
  String get discoverSearchHint => 'टीवी सीरीज़ और एनीमे खोजें...';

  @override
  String get discoverPopularHeader => 'ट्रेंडिंग और लोकप्रिय';

  @override
  String get discoverResultsHeader => 'खोज परिणाम';

  @override
  String get discoverEmptyTitle => 'कोई सीरीज़ नहीं मिली';

  @override
  String get discoverEmptyDescription =>
      'आपकी खोज से मेल खाने वाली कोई सीरीज़ या एनीमे नहीं मिला।';

  @override
  String get discoverRateLimitError =>
      'एपीआई दर सीमा समाप्त हो गई है। कृपया थोड़ी देर प्रतीक्षा करें और पुनः प्रयास करें।';

  @override
  String get discoverOfflineNotice =>
      'ऑफ़लाइन मोड: जहाँ उपलब्ध हो कैश्ड परिणाम दिखा रहा है।';

  @override
  String get seriesDetailTitle => 'सीरीज़ विवरण';

  @override
  String get addToLibrary => 'लाइब्रेरी में जोड़ें';

  @override
  String get inLibrary => 'लाइब्रेरी में है';

  @override
  String get changeStatus => 'स्थिति बदलें';

  @override
  String get synopsisTitle => 'सारांश';

  @override
  String get noSynopsis => 'कोई सारांश उपलब्ध नहीं है।';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'एपिसोड $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'एपिसोड $episode $daysदिन $hoursघंटे में प्रसारित होगा';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'अगली प्रसारण तिथि: $date';
  }

  @override
  String get animeBadgeLabel => 'एनीमे';

  @override
  String get studioLabel => 'स्टूडियो';

  @override
  String get scoreLabel => 'स्कोर';

  @override
  String get statusLabel => 'स्थिति';

  @override
  String get networkLabel => 'नेटवर्क';

  @override
  String get genresLabel => 'शैलियाँ';

  @override
  String get firstAirDateLabel => 'पहला प्रसारण';

  @override
  String get watchProvidersTitle => 'कहाँ देखें';

  @override
  String get watchProvidersStream => 'स्ट्रीम';

  @override
  String get watchProvidersBuy => 'खरीदें';

  @override
  String get watchProvidersRent => 'किराए पर लें';

  @override
  String noWatchProviders(String region) {
    return '$region में कोई स्ट्रीमिंग प्रदाता नहीं मिला।';
  }

  @override
  String get watchTrailerAction => 'ट्रेलर देखें';

  @override
  String get trailerUnavailable => 'कोई ट्रेलर उपलब्ध नहीं है।';

  @override
  String get justWatchAttribution =>
      'स्ट्रीमिंग डेटा JustWatch द्वारा प्रदान किया गया';

  @override
  String get seasonsAndEpisodesTitle => 'सीज़न और एपिसोड';

  @override
  String seasonLabel(String number) {
    return 'सीज़न $number';
  }

  @override
  String get specialsLabel => 'विशेष / OVA';

  @override
  String episodeLabel(String number) {
    return 'एपिसोड $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'एपिसोड को देखा हुआ चिह्नित करें';

  @override
  String get markEpisodeUnwatchedTooltip => 'एपिसोड को अनदेखा चिह्नित करें';

  @override
  String get markSeasonWatchedTooltip => 'पूरा सीज़न देखा हुआ चिह्नित करें';

  @override
  String get markPreviousWatchedTooltip =>
      'पिछले सभी एपिसोड देखे हुए चिह्नित करें';

  @override
  String get bulkWatchSheetTitle =>
      'पिछले एपिसोड देखे गए के रूप में चिह्नित करें?';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return 'क्या आप $episodeKey और पिछले सभी $count अनदेखे एपिसोड को अपनी लाइब्रेरी में देखा हुआ चिह्नित करना चाहते हैं?';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return '$count एपिसोड चिह्नित करें';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return '$episodeKey तक के सभी पिछले एपिसोड पहले ही देखे जा चुके हैं।';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'प्रसारित $date';
  }

  @override
  String get episodeOverviewEmpty => 'कोई एपिसोड विवरण उपलब्ध नहीं है।';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '$watched/$total देखा गया';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return '$episodeKey जारी रखें';
  }

  @override
  String get profilesTitle => 'प्रोफ़ाइल';

  @override
  String get switchProfileTitle => 'कौन देख रहा है?';

  @override
  String get addProfileButton => 'प्रोफ़ाइल जोड़ें';

  @override
  String get editProfileTitle => 'प्रोफ़ाइल संपादित करें';

  @override
  String get newProfileTitle => 'नया प्रोफ़ाइल बनाएं';

  @override
  String get profileNameLabel => 'प्रोफ़ाइल का नाम';

  @override
  String get profileNameRequired => 'कृपया प्रोफ़ाइल नाम दर्ज करें।';

  @override
  String get avatarColorLabel => 'अवतार का रंग';

  @override
  String get avatarIconLabel => 'अवतार आइकन';

  @override
  String get kidsProfileToggle => 'बच्चों का प्रोफ़ाइल';

  @override
  String get kidsProfileDescription =>
      'सामग्री को आयु-उपयुक्त शीर्षकों तक सीमित करता है।';

  @override
  String get deleteProfileButton => 'प्रोफ़ाइल हटाएं';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'प्रोफ़ाइल $name हटाएं?';
  }

  @override
  String get deleteProfileConfirmBody =>
      'यह इस प्रोफ़ाइल, इसकी लाइब्रेरी और प्रगति को स्थायी रूप से हटा देगा। यह कार्रवाई पूर्ववत नहीं की जा सकती।';

  @override
  String get cannotDeleteLastProfile =>
      'आप एकमात्र प्रोफ़ाइल को नहीं हटा सकते।';

  @override
  String get activeProfileIndicator => 'सक्रिय प्रोफ़ाइल';

  @override
  String get manageProfilesButton => 'प्रोफ़ाइल प्रबंधित करें';

  @override
  String get historyTitle => 'देखने का इतिहास';

  @override
  String get historyEmptyTitle => 'अभी तक कोई इतिहास नहीं है';

  @override
  String get historyEmptyDescription =>
      'अपनी टाइमलाइन ट्रैक करना शुरू करने के लिए कोई एपिसोड या सीज़न देखें।';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return '$seriesTitle का $episodeKey देखा';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return '$seriesTitle का सीज़न $season पूरा किया ($count एपिसोड)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return '$seriesTitle के $count एपिसोड देखे गए चिह्नित किए';
  }

  @override
  String get historyClearButton => 'इतिहास साफ़ करें';

  @override
  String get historyClearConfirmTitle => 'देखने का इतिहास साफ़ करें?';

  @override
  String get historyClearConfirmBody =>
      'यह सभी लॉग की गई प्रविष्टियों को हटा देगा। आपकी लाइब्रेरी की प्रगति अपरिवर्तित रहेगी।';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsAccountSection => 'खाता';

  @override
  String settingsSignedInAs(String email) {
    return '$email के रूप में साइन इन हैं';
  }

  @override
  String get settingsProfilesSection => 'घरेलू प्रोफ़ाइल';

  @override
  String get settingsAppearanceSection => 'दिखावट';

  @override
  String get settingsThemeMode => 'थीम';

  @override
  String get settingsThemeLight => 'डेलाइट टिकट क्रीम (Daylight Ticket Cream)';

  @override
  String get settingsThemeDark => 'थिएटर ओलेड (Theater OLED)';

  @override
  String get settingsThemeSystem => 'सिस्टम डिफ़ॉल्ट';

  @override
  String get settingsUiLanguage => 'ऐप की भाषा';

  @override
  String get settingsContentLocale => 'पसंदीदा सामग्री भाषा';

  @override
  String get settingsWatchRegion => 'स्ट्रीमिंग क्षेत्र';

  @override
  String get settingsNotificationsSection => 'सूचनाएं';

  @override
  String get settingsNotificationsToggle => 'नए एपिसोड रिलीज अलर्ट';

  @override
  String get settingsNotificationsSubtitle =>
      'जब ट्रैक किए गए शो या एनीमे नए एपिसोड जारी करते हैं तो अलर्ट प्राप्त करें।';

  @override
  String get settingsSyncTokenButton => 'पुश अधिसूचना टोकन सिंक करें';

  @override
  String get settingsTokenSyncedMessage =>
      'पुश अधिसूचना टोकन सफलतापूर्वक सिंक किया गया।';

  @override
  String get settingsStorageSection => 'डेटा और संग्रहण';

  @override
  String get settingsClearCacheButton => 'स्थानीय कैश साफ़ करें';

  @override
  String get settingsCacheClearedMessage => 'स्थानीय कैश साफ़ किया गया।';

  @override
  String get settingsSavedMessage => 'सेटिंग्स सहेजी गईं।';

  @override
  String get settingsSignOutButton => 'साइन आउट';

  @override
  String get settingsSignOutConfirmTitle => 'Frame से साइन आउट करें?';

  @override
  String get settingsSignOutConfirmBody =>
      'आपकी लाइब्रेरी और देखने का इतिहास क्लाउड में सुरक्षित रहेगा।';

  @override
  String get settingsAboutSection => 'ऐप के बारे में';

  @override
  String settingsAppVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title, $status, $total में से $watched एपिसोड देखे गए';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title, एनीमे, $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count अनदेखे एपिसोड';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '$percent% पूर्ण';
  }

  @override
  String statusChipSemantics(String label) {
    return '$label फ़िल्टर स्थिति';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return '$episodeKey को देखा हुआ चिह्नित करें';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return '$episodeKey को अनदेखा चिह्नित करें';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return '$episodeKey तक के पिछले एपिसोड देखे गए के रूप में चिह्नित करें';
  }

  @override
  String get episodeRowTapHint => 'देखे जाने की स्थिति टॉगल करें';

  @override
  String get episodeRowLongPressHint =>
      'पिछले एपिसोड को देखा गया चिह्नित करने के लिए देर तक दबाएं';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: सीज़न $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$total में से $watched एपिसोड';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '$percent% पूर्ण, $total में से $watched एपिसोड देखे गए';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return '$title के लिए बैकड्रॉप बैनर';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return '$title का पोस्टर';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return '$episodeKey देखें';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return '$episodeKey देखें, $title $episodeKey को देखा गया चिह्नित करें';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return '$title $episodeKey को देखा गया चिह्नित किया';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return '$episodeKey को देखा हुआ चिह्नित करें';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return '$episodeKey को देखा हुआ चिह्नित करें, $title का नवीनतम अनदेखा एपिसोड';
  }

  @override
  String get showPasswordTooltip => 'पासवर्ड दिखाएं';

  @override
  String get hidePasswordTooltip => 'पासवर्ड छिपाएं';

  @override
  String get clearSearchTooltip => 'खोज क्वेरी साफ़ करें';

  @override
  String profileAvatarSemantics(String name) {
    return '$name का प्रोफ़ाइल अवतार';
  }

  @override
  String switchProfileSemantics(String name) {
    return 'प्रोफ़ाइल $name पर स्विच करें';
  }

  @override
  String get externalLinkError => 'बाहरी ब्राउज़र में लिंक खोलने में असमर्थ।';

  @override
  String get episodeUnavailableNotice => 'यह एपिसोड वर्तमान में अनुपलब्ध है।';

  @override
  String get airStatusOngoing => 'जारी है';

  @override
  String get airStatusConcluded => 'समाप्त';

  @override
  String get homeSectionCompleted => 'पूर्ण';

  @override
  String get homeSectionOnHoldDropped => 'रोक पर / छोड़े गए';

  @override
  String get episodeUpcomingBadge => 'अप्रसारित';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '$watched/$aired प्रसारित • $upcoming अप्रसारित';
  }

  @override
  String get noAiredEpisodesNotice =>
      'इस सीज़न में अभी तक कोई एपिसोड प्रसारित नहीं हुआ है।';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'केवल सीरीज़ समाप्त होने पर उपलब्ध है; सभी प्रसारित एपिसोड देखने पर \'अप टू डेट\' में दिखाई देंगे।';

  @override
  String get statusWatchingAutoCompletedHint =>
      'सभी प्रसारित एपिसोड देख लिए गए हैं — यह समाप्त सीरीज़ पूर्ण हो चुकी है।';

  @override
  String get homeSectionCountdown => 'उल्टी गिनती';

  @override
  String get countdownToday => 'आज प्रसारित';

  @override
  String get countdownTomorrow => 'कल';

  @override
  String countdownInDays(int days) {
    return '$days दिन में';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '$daysदिन $hoursघंटे';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '$hoursघंटे $minutesमिनट';
  }

  @override
  String countdownSeasonLabel(String season) {
    return 'सीज़न $season';
  }

  @override
  String get airStatusUnclear => 'अनिश्चित';
}

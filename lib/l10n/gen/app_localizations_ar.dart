// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'متتبع تقدم حلقات المسلسلات والأنمي الخاص بك';

  @override
  String get loginTitle => 'تسجيل الدخول إلى Frame';

  @override
  String get signUpTitle => 'إنشاء حساب Frame';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get displayNameLabel => 'الاسم الظاهر (اختياري)';

  @override
  String get signInButton => 'تسجيل الدخول';

  @override
  String get signUpButton => 'إنشاء حساب';

  @override
  String get switchToSignUp => 'جديد هنا؟ أنشئ حساباً';

  @override
  String get switchToSignIn => 'هل لديك حساب بالفعل؟ تسجيل الدخول';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get devQuickLoginButton => 'تسجيل الدخول بحساب اختبار QA';

  @override
  String get authInvalidCredentialsError =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authEmailAlreadyInUseError =>
      'يوجد حساب مسجل بالفعل بهذا البريد الإلكتروني.';

  @override
  String get authWeakPasswordError =>
      'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل.';

  @override
  String get authNetworkError =>
      'خطأ في الشبكة. تحقق من اتصالك وحاول مرة أخرى.';

  @override
  String get authGoogleCancelledError =>
      'تم إلغاء تسجيل الدخول باستخدام Google.';

  @override
  String get authUnknownError => 'فشلت المصادقة. يرجى المحاولة مرة أخرى.';

  @override
  String get authEmailRequiredError => 'أدخل عنوان بريدك الإلكتروني.';

  @override
  String get authPasswordRequiredError => 'أدخل كلمة المرور الخاصة بك.';

  @override
  String get navLibrary => 'المكتبة';

  @override
  String get navDiscover => 'استكشف';

  @override
  String get navHistory => 'السجل';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get statusAll => 'الكل';

  @override
  String get statusWatching => 'أشاهده';

  @override
  String get statusPlanToWatch => 'أخطط لمشاهدته';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusOnHold => 'معلق';

  @override
  String get statusDropped => 'متوقف';

  @override
  String get libraryTitle => 'المكتبة';

  @override
  String get homeSectionWatching => 'قيد المشاهدة';

  @override
  String get homeSectionCaughtUp => 'مواكب للعرض';

  @override
  String get homeSectionOnHoldFinished => 'معلق / مكتمل';

  @override
  String get homeUpToDateTitle => 'أنت مواكب لجميع الحلقات!';

  @override
  String get homeUpToDateDescription => 'لا توجد حلقات غير مشاهدة في انتظارك.';

  @override
  String get homeUpToDateAction => 'استكشف مسلسلات جديدة';

  @override
  String get markAllCaughtUpAction => 'تحديد جميع الحلقات المعروضة كمشاهدة';

  @override
  String sectionCollapseSemantics(String section) {
    return 'تبديل قسم $section';
  }

  @override
  String get librarySearchHint => 'تصفية المكتبة...';

  @override
  String get libraryEmptyTitle => 'مكتبتك فارغة';

  @override
  String get libraryEmptyDescription =>
      'ابحث في TMDB و AniList لتتبع المسلسلات والأنمي والمواسم والحلقات.';

  @override
  String get libraryEmptyAction => 'استكشف العروض';

  @override
  String get libraryFilterEmptyTitle => 'لا توجد عناوين تطابق هذا التصنيف';

  @override
  String get libraryFilterEmptyDescription =>
      'جرب مسح البحث أو تحديد حالة مشاهدة أخرى.';

  @override
  String get libraryClearFilters => 'مسح التصفيات';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count غير مشاهدة';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'حلقة $episode';
  }

  @override
  String get removeFromLibrary => 'إزالة من المكتبة';

  @override
  String get removeFromLibraryConfirmTitle => 'إزالة من المكتبة؟';

  @override
  String get removeFromLibraryConfirmBody =>
      'سيؤدي هذا إلى إزالة المسلسل وتقدم مشاهدته من ملفك الشخصي. سيبقى سجل المشاهدة محفوظاً.';

  @override
  String get cancelAction => 'إلغاء';

  @override
  String get confirmAction => 'تأكيد';

  @override
  String get removeAction => 'إزالة';

  @override
  String get retryAction => 'إعادة المحاولة';

  @override
  String get refreshTooltip => 'تحديث';

  @override
  String get saveAction => 'حفظ';

  @override
  String get deleteAction => 'حذف';

  @override
  String get editAction => 'تعديل';

  @override
  String get closeAction => 'إغلاق';

  @override
  String get loadingLabel => 'جارٍ التحميل...';

  @override
  String get genericErrorTitle => 'حدث خطأ ما';

  @override
  String get discoverTitle => 'استكشف';

  @override
  String get discoverSearchHint => 'ابحث عن المسلسلات والأنمي...';

  @override
  String get discoverPopularHeader => 'الرائج والشائع';

  @override
  String get discoverResultsHeader => 'نتائج البحث';

  @override
  String get discoverEmptyTitle => 'لم يتم العثور على مسلسلات';

  @override
  String get discoverEmptyDescription =>
      'لم يتم العثور على مسلسلات أو أنمي مطابق لبحثك.';

  @override
  String get discoverRateLimitError =>
      'تم الوصول إلى الحد الأقصى للطلبات. يرجى الانتظار قليلاً والمحاولة مجدداً.';

  @override
  String get discoverOfflineNotice =>
      'وضع عدم الاتصال: عرض النتائج المخزنة مؤقتاً عند توفرها.';

  @override
  String get seriesDetailTitle => 'تفاصيل المسلسل';

  @override
  String get addToLibrary => 'إضافة إلى المكتبة';

  @override
  String get inLibrary => 'في المكتبة';

  @override
  String get changeStatus => 'تغيير الحالة';

  @override
  String get synopsisTitle => 'نظرة عامة';

  @override
  String get noSynopsis => 'لا توجد نظرة عامة متاحة.';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'حلقة $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'الحلقة $episode تُعرض بعد $days يوم و $hours ساعة';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'موعد البث القادم: $date';
  }

  @override
  String get animeBadgeLabel => 'أنمي';

  @override
  String get studioLabel => 'الاستوديو';

  @override
  String get scoreLabel => 'التقييم';

  @override
  String get statusLabel => 'الحالة';

  @override
  String get networkLabel => 'الشبكة';

  @override
  String get genresLabel => 'الأنواع';

  @override
  String get firstAirDateLabel => 'أول عرض';

  @override
  String get watchProvidersTitle => 'أين تشاهد';

  @override
  String get watchProvidersStream => 'بث مباشر';

  @override
  String get watchProvidersBuy => 'شراء';

  @override
  String get watchProvidersRent => 'استئجار';

  @override
  String noWatchProviders(String region) {
    return 'لم يتم العثور على منصات بث في $region.';
  }

  @override
  String get watchTrailerAction => 'مشاهدة الإعلان';

  @override
  String get trailerUnavailable => 'لا يوجد إعلان متاح.';

  @override
  String get justWatchAttribution => 'بيانات البث مقدمة من JustWatch';

  @override
  String get seasonsAndEpisodesTitle => 'المواسم والحلقات';

  @override
  String seasonLabel(String number) {
    return 'الموسم $number';
  }

  @override
  String get specialsLabel => 'حلقات خاصة / OVA';

  @override
  String episodeLabel(String number) {
    return 'حلقة $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'تحديد الحلقة كمشاهدة';

  @override
  String get markEpisodeUnwatchedTooltip => 'تحديد الحلقة كغير مشاهدة';

  @override
  String get markSeasonWatchedTooltip => 'تحديد الموسم كاملاً كمشاهد';

  @override
  String get markPreviousWatchedTooltip => 'تحديد جميع الحلقات السابقة كمشاهدة';

  @override
  String get bulkWatchSheetTitle => 'تحديد الحلقات السابقة كمشاهدة؟';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return 'هل تريد تحديد $episodeKey وجميع الحلقات السابقة غير المشاهدة البالغ عددها $count كمشاهدة في مكتبتك؟';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return 'تحديد $count حلقة';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return 'جميع الحلقات السابقة حتى $episodeKey تمت مشاهدتها بالفعل.';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'تاريخ العرض $date';
  }

  @override
  String get episodeOverviewEmpty => 'لا يوجد وصف متاح لهذه الحلقة.';

  @override
  String seasonProgressSummary(int watched, int total) {
    return 'تمت مشاهدة $watched/$total';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return 'متابعة $episodeKey';
  }

  @override
  String get profilesTitle => 'الملفات الشخصية';

  @override
  String get switchProfileTitle => 'من يشاهد؟';

  @override
  String get addProfileButton => 'إضافة ملف شخصي';

  @override
  String get editProfileTitle => 'تعديل الملف الشخصي';

  @override
  String get newProfileTitle => 'إنشاء ملف شخصي';

  @override
  String get profileNameLabel => 'اسم الملف الشخصي';

  @override
  String get profileNameRequired => 'يرجى إدخال اسم للملف الشخصي.';

  @override
  String get avatarColorLabel => 'لون الصورة الرمزية';

  @override
  String get avatarIconLabel => 'أيقونة الصورة الرمزية';

  @override
  String get kidsProfileToggle => 'ملف للأطفال';

  @override
  String get kidsProfileDescription =>
      'يقيد المحتوى للعناوين المناسبة للأعمار الصغيرة.';

  @override
  String get deleteProfileButton => 'حذف الملف الشخصي';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'حذف الملف الشخصي $name؟';
  }

  @override
  String get deleteProfileConfirmBody =>
      'سيؤدي هذا إلى حذف هذا الملف الشخصي ومكتبته وتقدم مشاهدته نهائياً. لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get cannotDeleteLastProfile =>
      'لا يمكنك حذف الملف الشخصي الوحيد المتبقي.';

  @override
  String get activeProfileIndicator => 'الملف النشط';

  @override
  String get manageProfilesButton => 'إدارة الملفات الشخصية';

  @override
  String get historyTitle => 'سجل المشاهدة';

  @override
  String get historyEmptyTitle => 'لا يوجد سجل مشاهدة حتى الآن';

  @override
  String get historyEmptyDescription =>
      'شاهد حلقة أو موسماً للبدء في تتبع خطك الزمني.';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return 'تمت مشاهدة $episodeKey من $seriesTitle';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return 'اكتمل الموسم $season من $seriesTitle ($count حلقة)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return 'تم تحديد $count حلقة كمشاهدة من $seriesTitle';
  }

  @override
  String get historyClearButton => 'مسح السجل';

  @override
  String get historyClearConfirmTitle => 'مسح سجل المشاهدة؟';

  @override
  String get historyClearConfirmBody =>
      'سيؤدي هذا إلى إزالة جميع الإدخالات المسجلة. سيبقى تقدم مكتبتك كما هو دون تغيير.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsAccountSection => 'الحساب';

  @override
  String settingsSignedInAs(String email) {
    return 'تم تسجيل الدخول باسم $email';
  }

  @override
  String get settingsProfilesSection => 'ملفات العائلة الشخصية';

  @override
  String get settingsAppearanceSection => 'المظهر';

  @override
  String get settingsThemeMode => 'السمة';

  @override
  String get settingsThemeLight =>
      'تذكرة النهار الكريمية (Daylight Ticket Cream)';

  @override
  String get settingsThemeDark => 'سينما OLED (Theater OLED)';

  @override
  String get settingsThemeSystem => 'تلقائي حسب النظام';

  @override
  String get settingsUiLanguage => 'لغة التطبيق';

  @override
  String get settingsContentLocale => 'لغة المحتوى المفضلة';

  @override
  String get settingsWatchRegion => 'منطقة البث';

  @override
  String get settingsNotificationsSection => 'الإشعارات';

  @override
  String get settingsNotificationsToggle => 'تنبيهات الحلقات الجديدة';

  @override
  String get settingsNotificationsSubtitle =>
      'احصل على تنبيهات عند نزول حلقات جديدة من المسلسلات والأنمي التي تتابعها.';

  @override
  String get settingsSyncTokenButton => 'مزامنة رمز الإشعارات';

  @override
  String get settingsTokenSyncedMessage => 'تمت مزامنة رمز الإشعارات بنجاح.';

  @override
  String get settingsStorageSection => 'البيانات والتخزين';

  @override
  String get settingsClearCacheButton => 'مسح التخزين المؤقت المحلي';

  @override
  String get settingsCacheClearedMessage => 'تم مسح التخزين المؤقت المحلي.';

  @override
  String get settingsSavedMessage => 'تم حفظ الإعدادات.';

  @override
  String get settingsSignOutButton => 'تسجيل الخروج';

  @override
  String get settingsSignOutConfirmTitle => 'تسجيل الخروج من Frame؟';

  @override
  String get settingsSignOutConfirmBody =>
      'ستظل مكتبتك وسجل مشاهدتك محفوظين بأمان في السحابة.';

  @override
  String get settingsAboutSection => 'حول التطبيق';

  @override
  String settingsAppVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title، $status، تمت مشاهدة $watched من $total حلقة';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title، أنمي، $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count حلقة غير مشاهدة';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return 'مكتمل بنسبة $percent٪';
  }

  @override
  String statusChipSemantics(String label) {
    return 'تصفية حسب الحالة $label';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return 'تحديد $episodeKey كمشاهدة';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return 'تحديد $episodeKey كغير مشاهدة';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return 'تحديد الحلقات السابقة كمشاهدة حتى $episodeKey';
  }

  @override
  String get episodeRowTapHint => 'انقر للتبديل بين المشاهدة وعدمها';

  @override
  String get episodeRowLongPressHint =>
      'اضغط مطولاً لتحديد الحلقات السابقة كمشاهدة';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: الموسم $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$watched من أصل $total حلقة';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return 'مكتمل بنسبة $percent٪، تمت مشاهدة $watched من $total حلقة';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return 'خلفية بانر لـ $title';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return 'ملصق لـ $title';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return 'مشاهدة $episodeKey';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return 'مشاهدة $episodeKey، تحديد $title $episodeKey كمشاهدة';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return 'تم تحديد $title $episodeKey كمشاهدة';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return 'تحديد $episodeKey كمشاهدة';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return 'تحديد $episodeKey كمشاهدة، وهي أحدث حلقة غير مشاهدة من $title';
  }

  @override
  String get showPasswordTooltip => 'إظهار كلمة المرور';

  @override
  String get hidePasswordTooltip => 'إخفاء كلمة المرور';

  @override
  String get clearSearchTooltip => 'مسح نص البحث';

  @override
  String profileAvatarSemantics(String name) {
    return 'الصورة الرمزية للملف الشخصي $name';
  }

  @override
  String switchProfileSemantics(String name) {
    return 'التبديل إلى الملف الشخصي $name';
  }

  @override
  String get externalLinkError => 'تعذر فتح الرابط في المتصفح الخارجي.';

  @override
  String get episodeUnavailableNotice => 'هذه الحلقة غير متوفرة حالياً.';

  @override
  String get airStatusOngoing => 'مستمر';

  @override
  String get airStatusConcluded => 'منتهٍ';

  @override
  String get homeSectionCompleted => 'مكتمل';

  @override
  String get homeSectionOnHoldDropped => 'معلق / متوقف';

  @override
  String get episodeUpcomingBadge => 'لم يُعرض بعد';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return 'عُرض $watched/$aired • لم يُعرض $upcoming';
  }

  @override
  String get noAiredEpisodesNotice => 'لم تُعرض أي حلقة في هذا الموسم بعد.';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'متاح فقط بمجرد انتهاء المسلسل؛ شاهد جميع الحلقات المعروضة لتظهر في قسم مواكب للعرض.';

  @override
  String get statusWatchingAutoCompletedHint =>
      'تمت مشاهدة جميع الحلقات المعروضة — هذا المسلسل المنتهي مكتمل الآن.';

  @override
  String get homeSectionCountdown => 'العد التنازلي';

  @override
  String get countdownToday => 'يُعرض اليوم';

  @override
  String get countdownTomorrow => 'غداً';

  @override
  String countdownInDays(int days) {
    return 'خلال $days ي';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '$days يوم و $hours س';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '$hours س و $minutes د';
  }

  @override
  String countdownSeasonLabel(String season) {
    return 'الموسم $season';
  }

  @override
  String get airStatusUnclear => 'غير مؤكد';
}

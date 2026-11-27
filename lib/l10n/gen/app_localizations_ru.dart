// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'Ваш трекер серий сериалов и аниме';

  @override
  String get loginTitle => 'Войти в Frame';

  @override
  String get signUpTitle => 'Создать аккаунт Frame';

  @override
  String get emailLabel => 'Электронная почта';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get displayNameLabel => 'Имя профиля (необязательно)';

  @override
  String get signInButton => 'Войти';

  @override
  String get signUpButton => 'Создать аккаунт';

  @override
  String get switchToSignUp => 'Впервые здесь? Создать аккаунт';

  @override
  String get switchToSignIn => 'Уже есть аккаунт? Войти';

  @override
  String get continueWithGoogle => 'Продолжить с Google';

  @override
  String get devQuickLoginButton => 'Вход в тестовый аккаунт QA';

  @override
  String get authInvalidCredentialsError =>
      'Неверный адрес электронной почты или пароль.';

  @override
  String get authEmailAlreadyInUseError =>
      'Аккаунт с таким адресом электронной почты уже существует.';

  @override
  String get authWeakPasswordError =>
      'Пароль должен содержать не менее 6 символов.';

  @override
  String get authNetworkError =>
      'Ошибка сети. Проверьте подключение и повторите попытку.';

  @override
  String get authGoogleCancelledError => 'Вход через Google был отменен.';

  @override
  String get authUnknownError =>
      'Ошибка аутентификации. Пожалуйста, попробуйте снова.';

  @override
  String get authEmailRequiredError => 'Введите адрес электронной почты.';

  @override
  String get authPasswordRequiredError => 'Введите пароль.';

  @override
  String get navLibrary => 'Медиатека';

  @override
  String get navDiscover => 'Поиск';

  @override
  String get navHistory => 'История';

  @override
  String get navSettings => 'Настройки';

  @override
  String get statusAll => 'Все';

  @override
  String get statusWatching => 'Смотрю';

  @override
  String get statusPlanToWatch => 'В планах';

  @override
  String get statusCompleted => 'Завершено';

  @override
  String get statusOnHold => 'На паузе';

  @override
  String get statusDropped => 'Брошено';

  @override
  String get libraryTitle => 'Медиатека';

  @override
  String get homeSectionWatching => 'Смотрю сейчас';

  @override
  String get homeSectionCaughtUp => 'Всё просмотрено';

  @override
  String get homeSectionOnHoldFinished => 'На паузе / Завершено';

  @override
  String get homeUpToDateTitle => 'Вы посмотрели все вышедшие серии!';

  @override
  String get homeUpToDateDescription => 'У вас нет неразобранных серий.';

  @override
  String get homeUpToDateAction => 'Найти сериалы';

  @override
  String get markAllCaughtUpAction =>
      'Отметить все вышедшие серии просмотренными';

  @override
  String sectionCollapseSemantics(String section) {
    return 'Свернуть или развернуть раздел $section';
  }

  @override
  String get librarySearchHint => 'Поиск по медиатеке...';

  @override
  String get libraryEmptyTitle => 'Ваша медиатека пуста';

  @override
  String get libraryEmptyDescription =>
      'Ищите в TMDB и AniList, чтобы отслеживать сериалы, аниме, сезоны и серии.';

  @override
  String get libraryEmptyAction => 'Найти сериалы';

  @override
  String get libraryFilterEmptyTitle => 'Ничего не найдено по этому фильтру';

  @override
  String get libraryFilterEmptyDescription =>
      'Попробуйте очистить поиск или выбрать другой статус просмотра.';

  @override
  String get libraryClearFilters => 'Сбросить фильтры';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count не просмотрено';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'Сер. $episode';
  }

  @override
  String get removeFromLibrary => 'Удалить из медиатеки';

  @override
  String get removeFromLibraryConfirmTitle => 'Удалить из медиатеки?';

  @override
  String get removeFromLibraryConfirmBody =>
      'Это удалит сериал и прогресс просмотра из профиля. История просмотров сохранится.';

  @override
  String get cancelAction => 'Отмена';

  @override
  String get confirmAction => 'Подтвердить';

  @override
  String get removeAction => 'Удалить';

  @override
  String get retryAction => 'Повторить';

  @override
  String get refreshTooltip => 'Обновить';

  @override
  String get saveAction => 'Сохранить';

  @override
  String get deleteAction => 'Удалить';

  @override
  String get editAction => 'Редактировать';

  @override
  String get closeAction => 'Закрыть';

  @override
  String get loadingLabel => 'Загрузка...';

  @override
  String get genericErrorTitle => 'Что-то пошло не так';

  @override
  String get discoverTitle => 'Поиск';

  @override
  String get discoverSearchHint => 'Поиск сериалов и аниме...';

  @override
  String get discoverPopularHeader => 'Популярное и в тренде';

  @override
  String get discoverResultsHeader => 'Результаты поиска';

  @override
  String get discoverEmptyTitle => 'Сериалы не найдены';

  @override
  String get discoverEmptyDescription =>
      'По вашему запросу не найдено ни одного сериала или аниме.';

  @override
  String get discoverRateLimitError =>
      'Превышен лимит запросов API. Пожалуйста, подождите и повторите попытку.';

  @override
  String get discoverOfflineNotice =>
      'Офлайн-режим: показаны сохраненные результаты, если доступны.';

  @override
  String get seriesDetailTitle => 'О сериале';

  @override
  String get addToLibrary => 'Добавить в медиатеку';

  @override
  String get inLibrary => 'В медиатеке';

  @override
  String get changeStatus => 'Изменить статус';

  @override
  String get synopsisTitle => 'Описание';

  @override
  String get noSynopsis => 'Описание отсутствует.';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'Сер. $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'Сер. $episode выйдет через $daysд. $hoursч.';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'Следующая серия: $date';
  }

  @override
  String get animeBadgeLabel => 'Аниме';

  @override
  String get studioLabel => 'Студия';

  @override
  String get scoreLabel => 'Рейтинг';

  @override
  String get statusLabel => 'Статус';

  @override
  String get networkLabel => 'Телеканал/Платформа';

  @override
  String get genresLabel => 'Жанры';

  @override
  String get firstAirDateLabel => 'Премьера';

  @override
  String get watchProvidersTitle => 'Где смотреть';

  @override
  String get watchProvidersStream => 'Стриминг';

  @override
  String get watchProvidersBuy => 'Купить';

  @override
  String get watchProvidersRent => 'Аренда';

  @override
  String noWatchProviders(String region) {
    return 'В регионе $region сервисы стриминга не найдены.';
  }

  @override
  String get watchTrailerAction => 'Смотреть трейлер';

  @override
  String get trailerUnavailable => 'Трейлер отсутствует.';

  @override
  String get justWatchAttribution =>
      'Информация о стриминге предоставлена JustWatch';

  @override
  String get seasonsAndEpisodesTitle => 'Сезоны и серии';

  @override
  String seasonLabel(String number) {
    return 'Сезон $number';
  }

  @override
  String get specialsLabel => 'Спецвыпуски / OVA';

  @override
  String episodeLabel(String number) {
    return 'Сер. $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'Отметить серию просмотренной';

  @override
  String get markEpisodeUnwatchedTooltip => 'Отметить серию непросмотренной';

  @override
  String get markSeasonWatchedTooltip => 'Отметить весь сезон просмотренным';

  @override
  String get markPreviousWatchedTooltip =>
      'Отметить все предыдущие серии просмотренными';

  @override
  String get bulkWatchSheetTitle => 'Отметить предыдущие серии просмотренными?';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return 'Отметить $episodeKey и все $count предыдущих непросмотренных серий как просмотренные?';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return 'Отметить $count серий';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return 'Все предыдущие серии до $episodeKey уже просмотрены.';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'Вышел $date';
  }

  @override
  String get episodeOverviewEmpty => 'Описание серии отсутствует.';

  @override
  String seasonProgressSummary(int watched, int total) {
    return 'Просмотрено $watched из $total';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return 'Продолжить: $episodeKey';
  }

  @override
  String get profilesTitle => 'Профили';

  @override
  String get switchProfileTitle => 'Кто смотрит?';

  @override
  String get addProfileButton => 'Добавить профиль';

  @override
  String get editProfileTitle => 'Редактировать профиль';

  @override
  String get newProfileTitle => 'Создать профиль';

  @override
  String get profileNameLabel => 'Имя профиля';

  @override
  String get profileNameRequired => 'Пожалуйста, введите имя профиля.';

  @override
  String get avatarColorLabel => 'Цвет аватара';

  @override
  String get avatarIconLabel => 'Иконка аватара';

  @override
  String get kidsProfileToggle => 'Детский профиль';

  @override
  String get kidsProfileDescription =>
      'Ограничивает контент только подходящими по возрасту названиями.';

  @override
  String get deleteProfileButton => 'Удалить профиль';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'Удалить профиль $name?';
  }

  @override
  String get deleteProfileConfirmBody =>
      'Это безвозвратно удалит профиль, его медиатеку и историю просмотров. Это действие нельзя отменить.';

  @override
  String get cannotDeleteLastProfile =>
      'Нельзя удалить единственный оставшийся профиль.';

  @override
  String get activeProfileIndicator => 'Активный профиль';

  @override
  String get manageProfilesButton => 'Управление профилями';

  @override
  String get historyTitle => 'История просмотров';

  @override
  String get historyEmptyTitle => 'История просмотров пуста';

  @override
  String get historyEmptyDescription =>
      'Посмотрите серию или сезон, чтобы начать собирать хронологию просмотров.';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return 'Просмотрено $episodeKey из $seriesTitle';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return 'Завершен $season сезон $seriesTitle ($count сер.)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return 'Отмечено $count серий в $seriesTitle';
  }

  @override
  String get historyClearButton => 'Очистить историю';

  @override
  String get historyClearConfirmTitle => 'Очистить историю просмотров?';

  @override
  String get historyClearConfirmBody =>
      'Это удалит все записи из журнала просмотров. Прогресс в медиатеке сохранится.';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsAccountSection => 'Аккаунт';

  @override
  String settingsSignedInAs(String email) {
    return 'Вы вошли как $email';
  }

  @override
  String get settingsProfilesSection => 'Профили семьи';

  @override
  String get settingsAppearanceSection => 'Оформление';

  @override
  String get settingsThemeMode => 'Тема оформления';

  @override
  String get settingsThemeLight => 'Дневной билет (Daylight Ticket Cream)';

  @override
  String get settingsThemeDark => 'Кинозал OLED (Theater OLED)';

  @override
  String get settingsThemeSystem => 'Системная тема';

  @override
  String get settingsUiLanguage => 'Язык интерфейса';

  @override
  String get settingsContentLocale => 'Предпочитаемый язык описания';

  @override
  String get settingsWatchRegion => 'Регион стриминга';

  @override
  String get settingsNotificationsSection => 'Уведомления';

  @override
  String get settingsNotificationsToggle => 'Уведомления о выходе новых серий';

  @override
  String get settingsNotificationsSubtitle =>
      'Получайте оповещения при выходе новых серий отслеживаемых сериалов и аниме.';

  @override
  String get settingsSyncTokenButton => 'Синхронизировать токен уведомлений';

  @override
  String get settingsTokenSyncedMessage =>
      'Токен push-уведомлений успешно синхронизирован.';

  @override
  String get settingsStorageSection => 'Данные и хранилище';

  @override
  String get settingsClearCacheButton => 'Очистить локальный кэш';

  @override
  String get settingsCacheClearedMessage => 'Локальный кэш очищен.';

  @override
  String get settingsSavedMessage => 'Настройки сохранены.';

  @override
  String get settingsSignOutButton => 'Выйти';

  @override
  String get settingsSignOutConfirmTitle => 'Выйти из Frame?';

  @override
  String get settingsSignOutConfirmBody =>
      'Ваша медиатека и история надежно сохранены в облаке.';

  @override
  String get settingsAboutSection => 'О приложении';

  @override
  String settingsAppVersion(String version) {
    return 'Версия $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title, $status, просмотрено $watched из $total серий';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title, Аниме, $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count непросмотренных серий';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return 'Завершено на $percent%';
  }

  @override
  String statusChipSemantics(String label) {
    return 'Фильтр статуса: $label';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return 'Отметить $episodeKey как просмотренную';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return 'Отметить $episodeKey как непросмотренную';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return 'Отметить предыдущие серии просмотренными до $episodeKey';
  }

  @override
  String get episodeRowTapHint => 'Нажмите, чтобы изменить статус просмотра';

  @override
  String get episodeRowLongPressHint =>
      'Удерживайте, чтобы отметить предыдущие серии просмотренными';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: Сезон $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$watched из $total серий';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return 'Завершено на $percent%, просмотрено $watched из $total серий';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return 'Фоновый баннер для $title';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return 'Постер $title';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return 'Смотреть $episodeKey';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return 'Посмотреть $episodeKey, отметить $title $episodeKey как просмотренную';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return '$title $episodeKey отмечена как просмотренная';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return 'Отметить $episodeKey просмотренной';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return 'Отметить $episodeKey просмотренной, самая свежая непросмотренная серия $title';
  }

  @override
  String get showPasswordTooltip => 'Показать пароль';

  @override
  String get hidePasswordTooltip => 'Скрыть пароль';

  @override
  String get clearSearchTooltip => 'Очистить строку поиска';

  @override
  String profileAvatarSemantics(String name) {
    return 'Аватар профиля $name';
  }

  @override
  String switchProfileSemantics(String name) {
    return 'Переключиться на профиль $name';
  }

  @override
  String get externalLinkError =>
      'Не удалось открыть ссылку во внешнем браузере.';

  @override
  String get episodeUnavailableNotice =>
      'Эта серия в данный момент недоступна.';

  @override
  String get airStatusOngoing => 'Выходит';

  @override
  String get airStatusConcluded => 'Завершен';

  @override
  String get homeSectionCompleted => 'Завершенные';

  @override
  String get homeSectionOnHoldDropped => 'На паузе / Брошенные';

  @override
  String get episodeUpcomingBadge => 'Не вышло';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return 'Вышло $watched из $aired • $upcoming еще не вышло';
  }

  @override
  String get noAiredEpisodesNotice => 'В этом сезоне пока нет вышедших серий.';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'Доступно только после завершения сериала; посмотрите все вышедшие серии, чтобы оказаться во «Всё просмотрено».';

  @override
  String get statusWatchingAutoCompletedHint =>
      'Все вышедшие серии просмотрены — этот завершенный сериал теперь в статусе «Завершено».';

  @override
  String get homeSectionCountdown => 'Скоро выйдут';

  @override
  String get countdownToday => 'Выходит сегодня';

  @override
  String get countdownTomorrow => 'Завтра';

  @override
  String countdownInDays(int days) {
    return 'Через $days д.';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '$daysд. $hoursч.';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '$hoursч. $minutesмин.';
  }

  @override
  String countdownSeasonLabel(String season) {
    return 'Сезон $season';
  }

  @override
  String get airStatusUnclear => 'Неизвестно';
}

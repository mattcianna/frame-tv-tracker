// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => '您的电视剧与动漫追番进度追踪器';

  @override
  String get loginTitle => '登录 Frame';

  @override
  String get signUpTitle => '创建 Frame 账号';

  @override
  String get emailLabel => '电子邮箱';

  @override
  String get passwordLabel => '密码';

  @override
  String get displayNameLabel => '昵称（可选）';

  @override
  String get signInButton => '登录';

  @override
  String get signUpButton => '创建账号';

  @override
  String get switchToSignUp => '新用户？创建新账号';

  @override
  String get switchToSignIn => '已有账号？立即登录';

  @override
  String get continueWithGoogle => '使用 Google 账号登录';

  @override
  String get devQuickLoginButton => 'QA 测试账号快捷登录';

  @override
  String get authInvalidCredentialsError => '邮箱或密码错误。';

  @override
  String get authEmailAlreadyInUseError => '该邮箱已被注册。';

  @override
  String get authWeakPasswordError => '密码长度至少需要 6 个字符。';

  @override
  String get authNetworkError => '网络连接错误，请检查网络后重试。';

  @override
  String get authGoogleCancelledError => '已取消 Google 登录。';

  @override
  String get authUnknownError => '认证失败，请重试。';

  @override
  String get authEmailRequiredError => '请输入您的电子邮箱。';

  @override
  String get authPasswordRequiredError => '请输入您的密码。';

  @override
  String get navLibrary => '片库';

  @override
  String get navDiscover => '发现';

  @override
  String get navHistory => '历史';

  @override
  String get navSettings => '设置';

  @override
  String get statusAll => '全部';

  @override
  String get statusWatching => '在看';

  @override
  String get statusPlanToWatch => '想看';

  @override
  String get statusCompleted => '已看完';

  @override
  String get statusOnHold => '搁置';

  @override
  String get statusDropped => '弃剧';

  @override
  String get libraryTitle => '片库';

  @override
  String get homeSectionWatching => '正在观看';

  @override
  String get homeSectionCaughtUp => '已追平';

  @override
  String get homeSectionOnHoldFinished => '搁置 / 已看完';

  @override
  String get homeUpToDateTitle => '您已追平所有更新！';

  @override
  String get homeUpToDateDescription => '目前没有待观看的新剧集。';

  @override
  String get homeUpToDateAction => '探索新剧集';

  @override
  String get markAllCaughtUpAction => '将所有已播出剧集标记为已看';

  @override
  String sectionCollapseSemantics(String section) {
    return '折叠或展开 $section 分区';
  }

  @override
  String get librarySearchHint => '在片库中筛选...';

  @override
  String get libraryEmptyTitle => '片库还是空的';

  @override
  String get libraryEmptyDescription => '搜索 TMDB 与 AniList，跟踪电视剧、动漫、季和每集追看进度。';

  @override
  String get libraryEmptyAction => '探索剧集';

  @override
  String get libraryFilterEmptyTitle => '未找到符合条件的剧集';

  @override
  String get libraryFilterEmptyDescription => '尝试清除搜索词或选择其他观看状态。';

  @override
  String get libraryClearFilters => '清除筛选条件';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count 集未看';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return '第 $episode 集';
  }

  @override
  String get removeFromLibrary => '从片库中移除';

  @override
  String get removeFromLibraryConfirmTitle => '从片库移除此作品？';

  @override
  String get removeFromLibraryConfirmBody => '这将从此档案中移除此剧集及其观看进度。历史记录仍会保留。';

  @override
  String get cancelAction => '取消';

  @override
  String get confirmAction => '确认';

  @override
  String get removeAction => '移除';

  @override
  String get retryAction => '重试';

  @override
  String get refreshTooltip => '刷新';

  @override
  String get saveAction => '保存';

  @override
  String get deleteAction => '删除';

  @override
  String get editAction => '编辑';

  @override
  String get closeAction => '关闭';

  @override
  String get loadingLabel => '加载中...';

  @override
  String get genericErrorTitle => '出错了';

  @override
  String get discoverTitle => '探索发现';

  @override
  String get discoverSearchHint => '搜索电视剧和动漫...';

  @override
  String get discoverPopularHeader => '热门与流行';

  @override
  String get discoverResultsHeader => '搜索结果';

  @override
  String get discoverEmptyTitle => '未找到相关剧集';

  @override
  String get discoverEmptyDescription => '未找到与搜索词匹配的电视剧或动漫。';

  @override
  String get discoverRateLimitError => '已达到接口频率限制，请稍等片刻后重试。';

  @override
  String get discoverOfflineNotice => '离线模式：仅显示本地缓存的结果。';

  @override
  String get seriesDetailTitle => '剧集详情';

  @override
  String get addToLibrary => '加入片库';

  @override
  String get inLibrary => '已在片库中';

  @override
  String get changeStatus => '更改状态';

  @override
  String get synopsisTitle => '简介';

  @override
  String get noSynopsis => '暂无简介内容。';

  @override
  String episodesProgressFraction(int watched, int total) {
    return '第 $watched / $total 集';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return '第 $episode 集将在 $days天 $hours小时后播出';
  }

  @override
  String nextAirDateLabel(String date) {
    return '下次播出时间：$date';
  }

  @override
  String get animeBadgeLabel => '动漫';

  @override
  String get studioLabel => '动画制作';

  @override
  String get scoreLabel => '评分';

  @override
  String get statusLabel => '状态';

  @override
  String get networkLabel => '电视网/平台';

  @override
  String get genresLabel => '类型';

  @override
  String get firstAirDateLabel => '首播日期';

  @override
  String get watchProvidersTitle => '播放平台';

  @override
  String get watchProvidersStream => '流媒体';

  @override
  String get watchProvidersBuy => '购买';

  @override
  String get watchProvidersRent => '租借';

  @override
  String noWatchProviders(String region) {
    return '在 $region 未找到可用的流媒体播放平台。';
  }

  @override
  String get watchTrailerAction => '播放预告片';

  @override
  String get trailerUnavailable => '暂无预告片。';

  @override
  String get justWatchAttribution => '流媒体播放信息由 JustWatch 提供';

  @override
  String get seasonsAndEpisodesTitle => '季与剧集';

  @override
  String seasonLabel(String number) {
    return '第 $number 季';
  }

  @override
  String get specialsLabel => '特别篇 / OVA';

  @override
  String episodeLabel(String number) {
    return '第 $number 集';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => '标记本集为已看';

  @override
  String get markEpisodeUnwatchedTooltip => '标记本集为未看';

  @override
  String get markSeasonWatchedTooltip => '标记全季为已看';

  @override
  String get markPreviousWatchedTooltip => '将之前的所有剧集标记为已看';

  @override
  String get bulkWatchSheetTitle => '将之前的剧集标记为已看？';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return '是否将 $episodeKey 以及之前的全部 $count 集未看剧集标记为已看？';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return '标记这 $count 集';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return '截至 $episodeKey 的所有前置剧集均已标记为已看。';
  }

  @override
  String episodeAirDateLabel(String date) {
    return '播出日期：$date';
  }

  @override
  String get episodeOverviewEmpty => '暂无本集剧情简介。';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '已看 $watched/$total 集';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return '继续观看 $episodeKey';
  }

  @override
  String get profilesTitle => '家庭档案';

  @override
  String get switchProfileTitle => '谁在观看？';

  @override
  String get addProfileButton => '添加新档案';

  @override
  String get editProfileTitle => '编辑档案';

  @override
  String get newProfileTitle => '创建档案';

  @override
  String get profileNameLabel => '档案名称';

  @override
  String get profileNameRequired => '请输入档案名称。';

  @override
  String get avatarColorLabel => '头像颜色';

  @override
  String get avatarIconLabel => '头像图标';

  @override
  String get kidsProfileToggle => '儿童模式';

  @override
  String get kidsProfileDescription => '仅显示适合儿童年龄段的内容。';

  @override
  String get deleteProfileButton => '删除档案';

  @override
  String deleteProfileConfirmTitle(String name) {
    return '删除档案 $name？';
  }

  @override
  String get deleteProfileConfirmBody => '此操作将永久删除此档案、片库及观看记录，且无法撤销。';

  @override
  String get cannotDeleteLastProfile => '不能删除唯一的档案。';

  @override
  String get activeProfileIndicator => '当前档案';

  @override
  String get manageProfilesButton => '管理档案';

  @override
  String get historyTitle => '观看历史';

  @override
  String get historyEmptyTitle => '暂无观看历史记录';

  @override
  String get historyEmptyDescription => '标记任意剧集或整季，即可开始构建您的追看时间轴。';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return '观看了《$seriesTitle》$episodeKey';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return '看完了《$seriesTitle》第 $season 季（共 $count 集）';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return '将《$seriesTitle》的 $count 集标记为已看';
  }

  @override
  String get historyClearButton => '清空历史';

  @override
  String get historyClearConfirmTitle => '清空观看历史？';

  @override
  String get historyClearConfirmBody => '这将清空所有历史时间轴记录。片库进度不会受到影响。';

  @override
  String get settingsTitle => '设置';

  @override
  String get settingsAccountSection => '账号';

  @override
  String settingsSignedInAs(String email) {
    return '已登录账号：$email';
  }

  @override
  String get settingsProfilesSection => '家庭档案';

  @override
  String get settingsAppearanceSection => '外观主题';

  @override
  String get settingsThemeMode => '主题模式';

  @override
  String get settingsThemeLight => '日间电影票米白 (Daylight Ticket Cream)';

  @override
  String get settingsThemeDark => '暗夜影院 OLED (Theater OLED)';

  @override
  String get settingsThemeSystem => '跟随系统';

  @override
  String get settingsUiLanguage => '应用界面语言';

  @override
  String get settingsContentLocale => '剧集内容首选语言';

  @override
  String get settingsWatchRegion => '流媒体地区';

  @override
  String get settingsNotificationsSection => '通知推送';

  @override
  String get settingsNotificationsToggle => '新剧集开播通知';

  @override
  String get settingsNotificationsSubtitle => '追踪的电视剧或动漫上线新剧集时接收推送。';

  @override
  String get settingsSyncTokenButton => '同步推送通知凭证';

  @override
  String get settingsTokenSyncedMessage => '推送通知凭证同步成功。';

  @override
  String get settingsStorageSection => '数据与缓存';

  @override
  String get settingsClearCacheButton => '清除本地缓存';

  @override
  String get settingsCacheClearedMessage => '本地缓存已清除。';

  @override
  String get settingsSavedMessage => '设置已保存。';

  @override
  String get settingsSignOutButton => '退出登录';

  @override
  String get settingsSignOutConfirmTitle => '退出登录 Frame？';

  @override
  String get settingsSignOutConfirmBody => '您的片库与观看历史安全保存在云端，随时可以重新登录。';

  @override
  String get settingsAboutSection => '关于';

  @override
  String settingsAppVersion(String version) {
    return '版本 $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title，$status，已看 $watched/$total 集';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title，动漫，$status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count 集未看剧集';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '已完成 $percent%';
  }

  @override
  String statusChipSemantics(String label) {
    return '筛选状态：$label';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return '将 $episodeKey 标记为已看';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return '将 $episodeKey 标记为未看';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return '将截至 $episodeKey 的之前剧集标记为已看';
  }

  @override
  String get episodeRowTapHint => '轻触切换观看状态';

  @override
  String get episodeRowLongPressHint => '长按将之前的剧集批量标记为已看';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action：第 $seasonNumber 季';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$watched / $total 集';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '已完成 $percent%，已看 $watched/$total 集';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return '《$title》背景横幅';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return '《$title》海报封面';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return '已看 $episodeKey';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return '观看 $episodeKey，并将《$title》$episodeKey 标记为已看';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return '已将《$title》$episodeKey 标记为已看';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return '将 $episodeKey 标记为已看';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return '将 $episodeKey 标记为已看，这是《$title》最新的未看剧集';
  }

  @override
  String get showPasswordTooltip => '显示密码';

  @override
  String get hidePasswordTooltip => '隐藏密码';

  @override
  String get clearSearchTooltip => '清空搜索内容';

  @override
  String profileAvatarSemantics(String name) {
    return '$name 的档案头像';
  }

  @override
  String switchProfileSemantics(String name) {
    return '切换到档案 $name';
  }

  @override
  String get externalLinkError => '无法在外部浏览器中打开链接。';

  @override
  String get episodeUnavailableNotice => '该剧集目前暂不可用。';

  @override
  String get airStatusOngoing => '连载中';

  @override
  String get airStatusConcluded => '已完结';

  @override
  String get homeSectionCompleted => '已完结';

  @override
  String get homeSectionOnHoldDropped => '搁置 / 弃剧';

  @override
  String get episodeUpcomingBadge => '未播出';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '已播 $watched/$aired 集 • $upcoming 集未播';
  }

  @override
  String get noAiredEpisodesNotice => '本季尚无已播出的剧集。';

  @override
  String get statusCompletedConcludedOnlyHint =>
      '仅在剧集完结后可用；观看所有已播剧集将显示在“已追平”中。';

  @override
  String get statusWatchingAutoCompletedHint => '所有已播剧集均已看完——此已完结剧集状态为“已完结”。';

  @override
  String get homeSectionCountdown => '开播倒计时';

  @override
  String get countdownToday => '今日播出';

  @override
  String get countdownTomorrow => '明天';

  @override
  String countdownInDays(int days) {
    return '$days 天后';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '$days天 $hours小时';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '$hours小时 $minutes分钟';
  }

  @override
  String countdownSeasonLabel(String season) {
    return '第 $season 季';
  }

  @override
  String get airStatusUnclear => '待定';
}

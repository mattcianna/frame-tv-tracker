// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'ドラマ・アニメの視聴進行トラッカー';

  @override
  String get loginTitle => 'Frame にサインイン';

  @override
  String get signUpTitle => 'Frame アカウントを作成';

  @override
  String get emailLabel => 'メールアドレス';

  @override
  String get passwordLabel => 'パスワード';

  @override
  String get displayNameLabel => '表示名（任意）';

  @override
  String get signInButton => 'サインイン';

  @override
  String get signUpButton => 'アカウント作成';

  @override
  String get switchToSignUp => '初めてですか？ アカウントを作成';

  @override
  String get switchToSignIn => 'すでにアカウントをお持ちですか？ サインイン';

  @override
  String get continueWithGoogle => 'Google で続ける';

  @override
  String get devQuickLoginButton => 'QA テストアカウントでサインイン';

  @override
  String get authInvalidCredentialsError => 'メールアドレスまたはパスワードが正しくありません。';

  @override
  String get authEmailAlreadyInUseError => 'このメールアドレスのアカウントは既に存在します。';

  @override
  String get authWeakPasswordError => 'パスワードは6文字以上である必要があります。';

  @override
  String get authNetworkError => 'ネットワークエラー。接続を確認して再試行してください。';

  @override
  String get authGoogleCancelledError => 'Google サインインがキャンセルされました。';

  @override
  String get authUnknownError => '認証に失敗しました。もう一度お試しください。';

  @override
  String get authEmailRequiredError => 'メールアドレスを入力してください。';

  @override
  String get authPasswordRequiredError => 'パスワードを入力してください。';

  @override
  String get navLibrary => 'ライブラリ';

  @override
  String get navDiscover => '見つける';

  @override
  String get navHistory => '履歴';

  @override
  String get navSettings => '設定';

  @override
  String get statusAll => 'すべて';

  @override
  String get statusWatching => '視聴中';

  @override
  String get statusPlanToWatch => '視聴予定';

  @override
  String get statusCompleted => '視聴完了';

  @override
  String get statusOnHold => '一時中断';

  @override
  String get statusDropped => '視聴中止';

  @override
  String get libraryTitle => 'ライブラリ';

  @override
  String get homeSectionWatching => '視聴中';

  @override
  String get homeSectionCaughtUp => '最新話まで視聴済み';

  @override
  String get homeSectionOnHoldFinished => '中断 / 完了';

  @override
  String get homeUpToDateTitle => 'すべて最新話まで追いつきました！';

  @override
  String get homeUpToDateDescription => '視聴待ちのエピソードはありません。';

  @override
  String get homeUpToDateAction => '作品を探す';

  @override
  String get markAllCaughtUpAction => '放送済みの全エピソードを視聴済みにする';

  @override
  String sectionCollapseSemantics(String section) {
    return '$section セクションの表示を切り替え';
  }

  @override
  String get librarySearchHint => 'ライブラリを絞り込み...';

  @override
  String get libraryEmptyTitle => 'ライブラリが空です';

  @override
  String get libraryEmptyDescription =>
      'TMDB と AniList を検索して、ドラマ・アニメ・シーズン・話数を管理しましょう。';

  @override
  String get libraryEmptyAction => '作品を見つける';

  @override
  String get libraryFilterEmptyTitle => '該当する作品が見つかりません';

  @override
  String get libraryFilterEmptyDescription => '検索条件をクリアするか、別のステータスを選択してください。';

  @override
  String get libraryClearFilters => 'フィルターを解除';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '未視聴 $count 話';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return '第 $episode 話';
  }

  @override
  String get removeFromLibrary => 'ライブラリから削除';

  @override
  String get removeFromLibraryConfirmTitle => 'ライブラリから削除しますか？';

  @override
  String get removeFromLibraryConfirmBody =>
      'このプロフィールから作品と視聴進行状況を削除します。視聴履歴は保持されます。';

  @override
  String get cancelAction => 'キャンセル';

  @override
  String get confirmAction => '確認';

  @override
  String get removeAction => '削除';

  @override
  String get retryAction => '再試行';

  @override
  String get refreshTooltip => '更新';

  @override
  String get saveAction => '保存';

  @override
  String get deleteAction => '削除';

  @override
  String get editAction => '編集';

  @override
  String get closeAction => '閉じる';

  @override
  String get loadingLabel => '読み込み中...';

  @override
  String get genericErrorTitle => '問題が発生しました';

  @override
  String get discoverTitle => '見つける';

  @override
  String get discoverSearchHint => 'ドラマ・アニメを検索...';

  @override
  String get discoverPopularHeader => 'トレンド・人気作品';

  @override
  String get discoverResultsHeader => '検索結果';

  @override
  String get discoverEmptyTitle => '作品が見つかりませんでした';

  @override
  String get discoverEmptyDescription => '検索条件に一致するドラマまたはアニメは見つかりませんでした。';

  @override
  String get discoverRateLimitError => 'API リクエスト制限に達しました。しばらく待ってから再試行してください。';

  @override
  String get discoverOfflineNotice => 'オフラインモード：キャッシュされた結果を表示しています。';

  @override
  String get seriesDetailTitle => '作品詳細';

  @override
  String get addToLibrary => 'ライブラリに追加';

  @override
  String get inLibrary => 'ライブラリ登録済み';

  @override
  String get changeStatus => 'ステータス変更';

  @override
  String get synopsisTitle => 'あらすじ';

  @override
  String get noSynopsis => 'あらすじ情報はありません。';

  @override
  String episodesProgressFraction(int watched, int total) {
    return '第 $watched / $total 話';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return '第 $episode 話の配信まで $days日 $hours時間';
  }

  @override
  String nextAirDateLabel(String date) {
    return '次回放送日: $date';
  }

  @override
  String get animeBadgeLabel => 'アニメ';

  @override
  String get studioLabel => 'アニメ制作会社';

  @override
  String get scoreLabel => 'スコア';

  @override
  String get statusLabel => 'ステータス';

  @override
  String get networkLabel => '放送局・配信元';

  @override
  String get genresLabel => 'ジャンル';

  @override
  String get firstAirDateLabel => '初回放送日';

  @override
  String get watchProvidersTitle => '配信サービス';

  @override
  String get watchProvidersStream => '見放題';

  @override
  String get watchProvidersBuy => '購入';

  @override
  String get watchProvidersRent => 'レンタル';

  @override
  String noWatchProviders(String region) {
    return '$region では利用可能な配信サービスが見つかりませんでした。';
  }

  @override
  String get watchTrailerAction => '予告編を見る';

  @override
  String get trailerUnavailable => '予告編はありません。';

  @override
  String get justWatchAttribution => '配信情報は JustWatch より提供されています';

  @override
  String get seasonsAndEpisodesTitle => 'シーズン・エピソード';

  @override
  String seasonLabel(String number) {
    return 'シーズン $number';
  }

  @override
  String get specialsLabel => 'スペシャル / OVA';

  @override
  String episodeLabel(String number) {
    return '第 $number 話';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'エピソードを視聴済みにする';

  @override
  String get markEpisodeUnwatchedTooltip => 'エピソードを未視聴にする';

  @override
  String get markSeasonWatchedTooltip => 'シーズンを視聴済みにする';

  @override
  String get markPreviousWatchedTooltip => 'これより前のエピソードをすべて視聴済みにする';

  @override
  String get bulkWatchSheetTitle => 'これより前のエピソードを視聴済みにしますか？';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return '$episodeKey とそれ以前の未視聴エピソード（計 $count 話）をすべて視聴済みにしますか？';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return '$count 話を視聴済みにする';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return '$episodeKey までの全エピソードは既に視聴済みです。';
  }

  @override
  String episodeAirDateLabel(String date) {
    return '放送日: $date';
  }

  @override
  String get episodeOverviewEmpty => 'このエピソードのあらすじはありません。';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '$watched/$total 視聴完了';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return '$episodeKey を視聴';
  }

  @override
  String get profilesTitle => 'プロフィール';

  @override
  String get switchProfileTitle => '誰が観ていますか？';

  @override
  String get addProfileButton => 'プロフィールを追加';

  @override
  String get editProfileTitle => 'プロフィールを編集';

  @override
  String get newProfileTitle => 'プロフィール作成';

  @override
  String get profileNameLabel => 'プロフィール名';

  @override
  String get profileNameRequired => 'プロフィール名を入力してください。';

  @override
  String get avatarColorLabel => 'アバターカラー';

  @override
  String get avatarIconLabel => 'アバターアイコン';

  @override
  String get kidsProfileToggle => 'キッズプロフィール';

  @override
  String get kidsProfileDescription => '年齢制限に適した作品のみに限定します。';

  @override
  String get deleteProfileButton => 'プロフィールを削除';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'プロフィール「$name」を削除しますか？';
  }

  @override
  String get deleteProfileConfirmBody =>
      'このプロフィール、ライブラリ、および視聴進行状況が完全に削除されます。この操作は取り消せません。';

  @override
  String get cannotDeleteLastProfile => '唯一のプロフィールを削除することはできません。';

  @override
  String get activeProfileIndicator => '使用中のプロフィール';

  @override
  String get manageProfilesButton => 'プロフィール管理';

  @override
  String get historyTitle => '視聴履歴';

  @override
  String get historyEmptyTitle => '視聴履歴がまだありません';

  @override
  String get historyEmptyDescription => 'エピソードやシーズンを視聴済みにするとタイムラインが記録されます。';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return '『$seriesTitle』$episodeKey を視聴しました';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return '『$seriesTitle』シーズン $season を完走（全 $count 話）';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return '『$seriesTitle』の $count 話を視聴済みに設定';
  }

  @override
  String get historyClearButton => '履歴を消去';

  @override
  String get historyClearConfirmTitle => '視聴履歴を消去しますか？';

  @override
  String get historyClearConfirmBody =>
      'すべての視聴履歴エントリが削除されます。ライブラリの進行状況は維持されます。';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsAccountSection => 'アカウント';

  @override
  String settingsSignedInAs(String email) {
    return '$email としてサインイン中';
  }

  @override
  String get settingsProfilesSection => 'ファミリープロフィール';

  @override
  String get settingsAppearanceSection => '外観';

  @override
  String get settingsThemeMode => 'テーマ';

  @override
  String get settingsThemeLight => 'デイライト・チケットクリーム';

  @override
  String get settingsThemeDark => 'シアター OLED';

  @override
  String get settingsThemeSystem => 'システムのデフォルト';

  @override
  String get settingsUiLanguage => 'アプリの言語';

  @override
  String get settingsContentLocale => '作品情報の優先言語';

  @override
  String get settingsWatchRegion => '配信地域';

  @override
  String get settingsNotificationsSection => '通知';

  @override
  String get settingsNotificationsToggle => '最新エピソードの配信通知';

  @override
  String get settingsNotificationsSubtitle =>
      '追跡中のドラマやアニメの最新話が配信された際に通知を受け取ります。';

  @override
  String get settingsSyncTokenButton => 'プッシュ通知トークンを同期';

  @override
  String get settingsTokenSyncedMessage => 'プッシュ通知トークンを正常に同期しました。';

  @override
  String get settingsStorageSection => 'データとストレージ';

  @override
  String get settingsClearCacheButton => 'ローカルキャッシュを削除';

  @override
  String get settingsCacheClearedMessage => 'ローカルキャッシュをクリアしました。';

  @override
  String get settingsSavedMessage => '設定を保存しました。';

  @override
  String get settingsSignOutButton => 'サインアウト';

  @override
  String get settingsSignOutConfirmTitle => 'Frame からサインアウトしますか？';

  @override
  String get settingsSignOutConfirmBody => 'ライブラリと視聴履歴はクラウドに安全にバックアップされています。';

  @override
  String get settingsAboutSection => 'アプリについて';

  @override
  String settingsAppVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title、$status、全 $total 話中 $watched 話視聴完了';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title、アニメ、$status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '未視聴エピソード $count 話';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '$percent% 視聴完了';
  }

  @override
  String statusChipSemantics(String label) {
    return 'ステータス絞り込み: $label';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return '$episodeKey を視聴済みにする';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return '$episodeKey を未視聴にする';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return '$episodeKey までの前話をすべて視聴済みにする';
  }

  @override
  String get episodeRowTapHint => 'タップして視聴状態を切り替え';

  @override
  String get episodeRowLongPressHint => '長押しで前のエピソードを一括視聴済みにする';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: シーズン $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '全 $total 話中 $watched 話';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '$percent% 完了、全 $total 話中 $watched 話視聴済み';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return '『$title』の背景バナー';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return '『$title』のポスター画像';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return '$episodeKey を視聴';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return '$episodeKey を視聴し、『$title』$episodeKey を視聴済みにする';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return '『$title』$episodeKey を視聴済みにしました';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return '$episodeKey を視聴済みにする';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return '$episodeKey を視聴済みにする（『$title』の最新未視聴エピソード）';
  }

  @override
  String get showPasswordTooltip => 'パスワードを表示';

  @override
  String get hidePasswordTooltip => 'パスワードを隠す';

  @override
  String get clearSearchTooltip => '検索ワードをクリア';

  @override
  String profileAvatarSemantics(String name) {
    return '「$name」のプロフィールアバター';
  }

  @override
  String switchProfileSemantics(String name) {
    return '「$name」のプロフィールに切り替え';
  }

  @override
  String get externalLinkError => '外部ブラウザでリンクを開けませんでした。';

  @override
  String get episodeUnavailableNotice => 'このエピソードは現在利用できません。';

  @override
  String get airStatusOngoing => '放送中';

  @override
  String get airStatusConcluded => '完結';

  @override
  String get homeSectionCompleted => '完了';

  @override
  String get homeSectionOnHoldDropped => '中断 / 中止';

  @override
  String get episodeUpcomingBadge => '未放送';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '放送済み $watched/$aired 話 • 未放送 $upcoming 話';
  }

  @override
  String get noAiredEpisodesNotice => 'このシーズンにはまだ放送されたエピソードがありません。';

  @override
  String get statusCompletedConcludedOnlyHint =>
      '作品完結時のみ利用可能です。全放送話を視聴すると「最新話まで視聴済み」に表示されます。';

  @override
  String get statusWatchingAutoCompletedHint =>
      '放送済みの全エピソードを視聴しました — この完结作品は「視聴完了」です。';

  @override
  String get homeSectionCountdown => 'カウントダウン';

  @override
  String get countdownToday => '本日放送';

  @override
  String get countdownTomorrow => '明日';

  @override
  String countdownInDays(int days) {
    return '$days 日後';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '$days日 $hours時間';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '$hours時間 $minutes分';
  }

  @override
  String countdownSeasonLabel(String season) {
    return 'シーズン $season';
  }

  @override
  String get airStatusUnclear => '未定';
}

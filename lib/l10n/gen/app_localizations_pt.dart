// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'Seu rastreador de episódios de séries e animes';

  @override
  String get loginTitle => 'Entrar no Frame';

  @override
  String get signUpTitle => 'Criar conta no Frame';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Senha';

  @override
  String get displayNameLabel => 'Nome de exibição (opcional)';

  @override
  String get signInButton => 'Entrar';

  @override
  String get signUpButton => 'Criar conta';

  @override
  String get switchToSignUp => 'Novo por aqui? Crie uma conta';

  @override
  String get switchToSignIn => 'Já tem uma conta? Entrar';

  @override
  String get continueWithGoogle => 'Continuar com o Google';

  @override
  String get devQuickLoginButton => 'Login de conta de teste QA';

  @override
  String get authInvalidCredentialsError => 'E-mail ou senha inválidos.';

  @override
  String get authEmailAlreadyInUseError =>
      'Já existe uma conta com este e-mail.';

  @override
  String get authWeakPasswordError =>
      'A senha deve ter pelo menos 6 caracteres.';

  @override
  String get authNetworkError =>
      'Erro de rede. Verifique sua conexão e tente novamente.';

  @override
  String get authGoogleCancelledError => 'O login com o Google foi cancelado.';

  @override
  String get authUnknownError => 'Falha na autenticação. Tente novamente.';

  @override
  String get authEmailRequiredError => 'Insira seu endereço de e-mail.';

  @override
  String get authPasswordRequiredError => 'Insira sua senha.';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navDiscover => 'Explorar';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navSettings => 'Configurações';

  @override
  String get statusAll => 'Todos';

  @override
  String get statusWatching => 'Assistindo';

  @override
  String get statusPlanToWatch => 'Planejo assistir';

  @override
  String get statusCompleted => 'Concluído';

  @override
  String get statusOnHold => 'Em pausa';

  @override
  String get statusDropped => 'Abandonado';

  @override
  String get libraryTitle => 'Biblioteca';

  @override
  String get homeSectionWatching => 'Assistindo';

  @override
  String get homeSectionCaughtUp => 'Em dia';

  @override
  String get homeSectionOnHoldFinished => 'Em pausa / Finalizados';

  @override
  String get homeUpToDateTitle => 'Você está em dia com tudo!';

  @override
  String get homeUpToDateDescription =>
      'Nenhum episódio não assistido esperando por você.';

  @override
  String get homeUpToDateAction => 'Descobrir séries';

  @override
  String get markAllCaughtUpAction =>
      'Marcar todos os episódios exibidos como assistidos';

  @override
  String sectionCollapseSemantics(String section) {
    return 'Alternar seção $section';
  }

  @override
  String get librarySearchHint => 'Filtrar biblioteca...';

  @override
  String get libraryEmptyTitle => 'Sua biblioteca está vazia';

  @override
  String get libraryEmptyDescription =>
      'Pesquise no TMDB e AniList para acompanhar séries de TV, animes, temporadas e episódios.';

  @override
  String get libraryEmptyAction => 'Descobrir séries';

  @override
  String get libraryFilterEmptyTitle =>
      'Nenhum título corresponde a este filtro';

  @override
  String get libraryFilterEmptyDescription =>
      'Tente limpar a pesquisa ou selecionar outro status de exibição.';

  @override
  String get libraryClearFilters => 'Limpar filtros';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count não assistidos';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'Ep. $episode';
  }

  @override
  String get removeFromLibrary => 'Remover da biblioteca';

  @override
  String get removeFromLibraryConfirmTitle => 'Remover da biblioteca?';

  @override
  String get removeFromLibraryConfirmBody =>
      'Isso removerá a série e seu progresso deste perfil. O histórico permanecerá intacto.';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get confirmAction => 'Confirmar';

  @override
  String get removeAction => 'Remover';

  @override
  String get retryAction => 'Tentar novamente';

  @override
  String get refreshTooltip => 'Atualizar';

  @override
  String get saveAction => 'Salvar';

  @override
  String get deleteAction => 'Excluir';

  @override
  String get editAction => 'Editar';

  @override
  String get closeAction => 'Fechar';

  @override
  String get loadingLabel => 'Carregando...';

  @override
  String get genericErrorTitle => 'Algo deu errado';

  @override
  String get discoverTitle => 'Explorar';

  @override
  String get discoverSearchHint => 'Pesquisar séries e animes...';

  @override
  String get discoverPopularHeader => 'Em alta e populares';

  @override
  String get discoverResultsHeader => 'Resultados da pesquisa';

  @override
  String get discoverEmptyTitle => 'Nenhuma série encontrada';

  @override
  String get discoverEmptyDescription =>
      'Nenhuma série ou anime correspondente à sua busca foi encontrado.';

  @override
  String get discoverRateLimitError =>
      'Limite de requisições atingido. Aguarde um momento e tente novamente.';

  @override
  String get discoverOfflineNotice =>
      'Modo offline: exibindo resultados em cache quando disponíveis.';

  @override
  String get seriesDetailTitle => 'Detalhes da série';

  @override
  String get addToLibrary => 'Adicionar à biblioteca';

  @override
  String get inLibrary => 'Na biblioteca';

  @override
  String get changeStatus => 'Alterar status';

  @override
  String get synopsisTitle => 'Sinopse';

  @override
  String get noSynopsis => 'Nenhuma sinopse disponível.';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'Ep. $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'Ep. $episode estreia em ${days}d ${hours}h';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'Próxima exibição: $date';
  }

  @override
  String get animeBadgeLabel => 'Anime';

  @override
  String get studioLabel => 'Estúdio';

  @override
  String get scoreLabel => 'Nota';

  @override
  String get statusLabel => 'Status';

  @override
  String get networkLabel => 'Emissora';

  @override
  String get genresLabel => 'Gêneros';

  @override
  String get firstAirDateLabel => 'Primeira exibição';

  @override
  String get watchProvidersTitle => 'Onde assistir';

  @override
  String get watchProvidersStream => 'Streaming';

  @override
  String get watchProvidersBuy => 'Comprar';

  @override
  String get watchProvidersRent => 'Alugar';

  @override
  String noWatchProviders(String region) {
    return 'Nenhum serviço de streaming encontrado em $region.';
  }

  @override
  String get watchTrailerAction => 'Assistir ao trailer';

  @override
  String get trailerUnavailable => 'Nenhum trailer disponível.';

  @override
  String get justWatchAttribution =>
      'Dados de streaming fornecidos por JustWatch';

  @override
  String get seasonsAndEpisodesTitle => 'Temporadas e episódios';

  @override
  String seasonLabel(String number) {
    return 'Temporada $number';
  }

  @override
  String get specialsLabel => 'Especiais / OVAs';

  @override
  String episodeLabel(String number) {
    return 'Ep. $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'Marcar episódio como assistido';

  @override
  String get markEpisodeUnwatchedTooltip =>
      'Marcar episódio como não assistido';

  @override
  String get markSeasonWatchedTooltip => 'Marcar temporada como assistida';

  @override
  String get markPreviousWatchedTooltip =>
      'Marcar episódios anteriores como assistidos';

  @override
  String get bulkWatchSheetTitle =>
      'Marcar episódios anteriores como assistidos?';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return 'Marcar $episodeKey e todos os $count episódios anteriores não assistidos como assistidos na sua biblioteca?';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return 'Marcar $count episódios';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return 'Todos os episódios anteriores até $episodeKey já foram assistidos.';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'Exibido em $date';
  }

  @override
  String get episodeOverviewEmpty =>
      'Nenhuma descrição disponível para este episódio.';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '$watched/$total assistidos';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return 'Continuar $episodeKey';
  }

  @override
  String get profilesTitle => 'Perfis';

  @override
  String get switchProfileTitle => 'Quem está assistindo?';

  @override
  String get addProfileButton => 'Adicionar perfil';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get newProfileTitle => 'Criar perfil';

  @override
  String get profileNameLabel => 'Nome do perfil';

  @override
  String get profileNameRequired => 'Por favor, insira um nome para o perfil.';

  @override
  String get avatarColorLabel => 'Cor do avatar';

  @override
  String get avatarIconLabel => 'Ícone do avatar';

  @override
  String get kidsProfileToggle => 'Perfil infantil';

  @override
  String get kidsProfileDescription =>
      'Restringe o conteúdo a títulos adequados para a idade.';

  @override
  String get deleteProfileButton => 'Excluir perfil';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'Excluir o perfil $name?';
  }

  @override
  String get deleteProfileConfirmBody =>
      'Isso excluirá permanentemente este perfil, sua biblioteca e progresso. Esta ação não pode ser desfeita.';

  @override
  String get cannotDeleteLastProfile =>
      'Você não pode excluir o único perfil existente.';

  @override
  String get activeProfileIndicator => 'Perfil ativo';

  @override
  String get manageProfilesButton => 'Gerenciar perfis';

  @override
  String get historyTitle => 'Histórico de exibição';

  @override
  String get historyEmptyTitle => 'Nenhum histórico de exibição ainda';

  @override
  String get historyEmptyDescription =>
      'Assista a um episódio ou temporada para começar a acompanhar sua linha do tempo.';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return 'Assistiu a $episodeKey de $seriesTitle';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return 'Concluiu a temporada $season de $seriesTitle ($count ep.)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return 'Marcou $count episódios como assistidos de $seriesTitle';
  }

  @override
  String get historyClearButton => 'Limpar histórico';

  @override
  String get historyClearConfirmTitle => 'Limpar o histórico de exibição?';

  @override
  String get historyClearConfirmBody =>
      'Isso removerá todas as entradas do histórico. O progresso da biblioteca permanecerá inalterado.';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsAccountSection => 'Conta';

  @override
  String settingsSignedInAs(String email) {
    return 'Conectado como $email';
  }

  @override
  String get settingsProfilesSection => 'Perfis domésticos';

  @override
  String get settingsAppearanceSection => 'Aparência';

  @override
  String get settingsThemeMode => 'Tema';

  @override
  String get settingsThemeLight =>
      'Creme bilhete diurno (Daylight Ticket Cream)';

  @override
  String get settingsThemeDark => 'Cinema OLED (Theater OLED)';

  @override
  String get settingsThemeSystem => 'Padrão do sistema';

  @override
  String get settingsUiLanguage => 'Idioma do aplicativo';

  @override
  String get settingsContentLocale => 'Idioma de conteúdo preferido';

  @override
  String get settingsWatchRegion => 'Região de streaming';

  @override
  String get settingsNotificationsSection => 'Notificações';

  @override
  String get settingsNotificationsToggle => 'Alertas de novos episódios';

  @override
  String get settingsNotificationsSubtitle =>
      'Receba alertas quando séries ou animes rastreados lançarem novos episódios.';

  @override
  String get settingsSyncTokenButton => 'Sincronizar token de notificações';

  @override
  String get settingsTokenSyncedMessage =>
      'Token de notificações sincronizado com sucesso.';

  @override
  String get settingsStorageSection => 'Dados e armazenamento';

  @override
  String get settingsClearCacheButton => 'Limpar cache local';

  @override
  String get settingsCacheClearedMessage => 'Cache local limpo.';

  @override
  String get settingsSavedMessage => 'Configurações salvas.';

  @override
  String get settingsSignOutButton => 'Sair';

  @override
  String get settingsSignOutConfirmTitle => 'Sair do Frame?';

  @override
  String get settingsSignOutConfirmBody =>
      'Sua biblioteca e histórico permanecem salvos com segurança na nuvem.';

  @override
  String get settingsAboutSection => 'Sobre';

  @override
  String settingsAppVersion(String version) {
    return 'Versão $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title, $status, $watched de $total episódios assistidos';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title, Anime, $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count episódios não assistidos';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '$percent% concluído';
  }

  @override
  String statusChipSemantics(String label) {
    return 'Filtro de status $label';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return 'Marcar $episodeKey como assistido';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return 'Marcar $episodeKey como não assistido';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return 'Marcar episódios anteriores como assistidos até $episodeKey';
  }

  @override
  String get episodeRowTapHint => 'Toque para alternar estado de assistido';

  @override
  String get episodeRowLongPressHint =>
      'Pressione e segure para marcar episódios anteriores como assistidos';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: Temporada $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$watched de $total episódios';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '$percent% concluído, $watched de $total episódios assistidos';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return 'Banner de fundo para $title';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return 'Pôster para $title';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return 'Assistir a $episodeKey';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return 'Assistir a $episodeKey, marcar $title $episodeKey como assistido';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return 'Marcou $title $episodeKey como assistido';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return 'Marcar $episodeKey como assistido';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return 'Marcar $episodeKey como assistido, último episódio não assistido de $title';
  }

  @override
  String get showPasswordTooltip => 'Mostrar senha';

  @override
  String get hidePasswordTooltip => 'Ocultar senha';

  @override
  String get clearSearchTooltip => 'Limpar busca';

  @override
  String profileAvatarSemantics(String name) {
    return 'Avatar do perfil $name';
  }

  @override
  String switchProfileSemantics(String name) {
    return 'Mudar para o perfil $name';
  }

  @override
  String get externalLinkError =>
      'Não foi possível abrir o link no navegador externo.';

  @override
  String get episodeUnavailableNotice =>
      'Este episódio está indisponível no momento.';

  @override
  String get airStatusOngoing => 'Em exibição';

  @override
  String get airStatusConcluded => 'Finalizada';

  @override
  String get homeSectionCompleted => 'Concluídas';

  @override
  String get homeSectionOnHoldDropped => 'Em pausa / Abandonadas';

  @override
  String get episodeUpcomingBadge => 'Não exibido';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '$watched/$aired exibidos • $upcoming não exibidos';
  }

  @override
  String get noAiredEpisodesNotice =>
      'Nenhum episódio desta temporada foi exibido ainda.';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'Disponível apenas quando a série for concluída; assista a todos os episódios exibidos para aparecer Em dia.';

  @override
  String get statusWatchingAutoCompletedHint =>
      'Todos os episódios exibidos foram assistidos — esta série finalizada está Concluída.';

  @override
  String get homeSectionCountdown => 'Contagem regressiva';

  @override
  String get countdownToday => 'Estreia hoje';

  @override
  String get countdownTomorrow => 'Amanhã';

  @override
  String countdownInDays(int days) {
    return 'Em $days d';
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
    return 'Temporada $season';
  }

  @override
  String get airStatusUnclear => 'Indefinido';
}

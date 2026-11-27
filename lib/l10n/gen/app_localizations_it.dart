// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'Il tuo tracker di episodi per serie TV e anime';

  @override
  String get loginTitle => 'Accedi a Frame';

  @override
  String get signUpTitle => 'Crea un account Frame';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get displayNameLabel => 'Nome visualizzato (opzionale)';

  @override
  String get signInButton => 'Accedi';

  @override
  String get signUpButton => 'Crea account';

  @override
  String get switchToSignUp => 'Nuovo utente? Crea un account';

  @override
  String get switchToSignIn => 'Hai già un account? Accedi';

  @override
  String get continueWithGoogle => 'Continua con Google';

  @override
  String get devQuickLoginButton => 'Accesso account di test QA';

  @override
  String get authInvalidCredentialsError => 'Email o password non validi.';

  @override
  String get authEmailAlreadyInUseError =>
      'Esiste già un account con questa email.';

  @override
  String get authWeakPasswordError =>
      'La password deve contenere almeno 6 caratteri.';

  @override
  String get authNetworkError =>
      'Errore di rete. Controlla la connessione e riprova.';

  @override
  String get authGoogleCancelledError =>
      'L\'accesso con Google è stato annullato.';

  @override
  String get authUnknownError => 'Autenticazione non riuscita. Riprova.';

  @override
  String get authEmailRequiredError => 'Inserisci il tuo indirizzo email.';

  @override
  String get authPasswordRequiredError => 'Inserisci la tua password.';

  @override
  String get navLibrary => 'Libreria';

  @override
  String get navDiscover => 'Scopri';

  @override
  String get navHistory => 'Cronologia';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get statusAll => 'Tutti';

  @override
  String get statusWatching => 'In corso';

  @override
  String get statusPlanToWatch => 'Da guardare';

  @override
  String get statusCompleted => 'Completato';

  @override
  String get statusOnHold => 'In pausa';

  @override
  String get statusDropped => 'Abbandonato';

  @override
  String get libraryTitle => 'Libreria';

  @override
  String get homeSectionWatching => 'In visione';

  @override
  String get homeSectionCaughtUp => 'Al passo';

  @override
  String get homeSectionOnHoldFinished => 'In pausa / Conclusi';

  @override
  String get homeUpToDateTitle => 'Sei in pari con tutte le uscite!';

  @override
  String get homeUpToDateDescription => 'Nessun episodio arretrato in attesa.';

  @override
  String get homeUpToDateAction => 'Scopri nuove serie';

  @override
  String get markAllCaughtUpAction =>
      'Segna tutti gli episodi usciti come visti';

  @override
  String sectionCollapseSemantics(String section) {
    return 'Espandi o comprimi la sezione $section';
  }

  @override
  String get librarySearchHint => 'Filtra libreria...';

  @override
  String get libraryEmptyTitle => 'La tua libreria è vuota';

  @override
  String get libraryEmptyDescription =>
      'Cerca su TMDB e AniList per monitorare serie TV, anime, stagioni ed episodi.';

  @override
  String get libraryEmptyAction => 'Scopri serie';

  @override
  String get libraryFilterEmptyTitle =>
      'Nessun titolo corrisponde a questo filtro';

  @override
  String get libraryFilterEmptyDescription =>
      'Prova a cancellare la ricerca o a selezionare un altro stato.';

  @override
  String get libraryClearFilters => 'Cancella filtri';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count da vedere';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'Ep. $episode';
  }

  @override
  String get removeFromLibrary => 'Rimuovi dalla libreria';

  @override
  String get removeFromLibraryConfirmTitle => 'Rimuovere dalla libreria?';

  @override
  String get removeFromLibraryConfirmBody =>
      'Questa azione rimuove la serie e il progresso dal tuo profilo. La cronologia delle visualizzazioni rimarrà intatta.';

  @override
  String get cancelAction => 'Annulla';

  @override
  String get confirmAction => 'Conferma';

  @override
  String get removeAction => 'Rimuovi';

  @override
  String get retryAction => 'Riprova';

  @override
  String get refreshTooltip => 'Aggiorna';

  @override
  String get saveAction => 'Salva';

  @override
  String get deleteAction => 'Elimina';

  @override
  String get editAction => 'Modifica';

  @override
  String get closeAction => 'Chiudi';

  @override
  String get loadingLabel => 'Caricamento...';

  @override
  String get genericErrorTitle => 'Si è verificato un errore';

  @override
  String get discoverTitle => 'Scopri';

  @override
  String get discoverSearchHint => 'Cerca serie TV e anime...';

  @override
  String get discoverPopularHeader => 'Di tendenza e popolari';

  @override
  String get discoverResultsHeader => 'Risultati di ricerca';

  @override
  String get discoverEmptyTitle => 'Nessuna serie trovata';

  @override
  String get discoverEmptyDescription =>
      'Nessuna serie TV o anime corrisponde alla tua ricerca.';

  @override
  String get discoverRateLimitError =>
      'Limite di richieste API raggiunto. Attendi qualche istante e riprova.';

  @override
  String get discoverOfflineNotice =>
      'Modalità offline: visualizzazione dei risultati salvati in cache.';

  @override
  String get seriesDetailTitle => 'Dettagli serie';

  @override
  String get addToLibrary => 'Aggiungi alla libreria';

  @override
  String get inLibrary => 'Nella libreria';

  @override
  String get changeStatus => 'Modifica stato';

  @override
  String get synopsisTitle => 'Trama';

  @override
  String get noSynopsis => 'Nessuna trama disponibile.';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'Ep. $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'Ep. $episode in uscita tra ${days}g ${hours}h';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'Prossima uscita: $date';
  }

  @override
  String get animeBadgeLabel => 'Anime';

  @override
  String get studioLabel => 'Studio';

  @override
  String get scoreLabel => 'Punteggio';

  @override
  String get statusLabel => 'Stato';

  @override
  String get networkLabel => 'Emittente';

  @override
  String get genresLabel => 'Generi';

  @override
  String get firstAirDateLabel => 'Prima TV';

  @override
  String get watchProvidersTitle => 'Dove guardarlo';

  @override
  String get watchProvidersStream => 'Streaming';

  @override
  String get watchProvidersBuy => 'Acquista';

  @override
  String get watchProvidersRent => 'Noleggia';

  @override
  String noWatchProviders(String region) {
    return 'Nessuna piattaforma di streaming trovata in $region.';
  }

  @override
  String get watchTrailerAction => 'Guarda il trailer';

  @override
  String get trailerUnavailable => 'Nessun trailer disponibile.';

  @override
  String get justWatchAttribution => 'Dati di streaming forniti da JustWatch';

  @override
  String get seasonsAndEpisodesTitle => 'Stagioni ed episodi';

  @override
  String seasonLabel(String number) {
    return 'Stagione $number';
  }

  @override
  String get specialsLabel => 'Speciali / OVA';

  @override
  String episodeLabel(String number) {
    return 'Ep. $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'Segna episodio come visto';

  @override
  String get markEpisodeUnwatchedTooltip => 'Segna episodio come non visto';

  @override
  String get markSeasonWatchedTooltip => 'Segna stagione come vista';

  @override
  String get markPreviousWatchedTooltip =>
      'Segna episodi precedenti come visti';

  @override
  String get bulkWatchSheetTitle =>
      'Segnare gli episodi precedenti come visti?';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return 'Segnare $episodeKey e tutti i $count episodi precedenti non visti come visti nella tua libreria?';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return 'Segna $count episodi';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return 'Tutti gli episodi precedenti fino a $episodeKey sono già stati visti.';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'Trasmesso il $date';
  }

  @override
  String get episodeOverviewEmpty =>
      'Nessuna descrizione disponibile per questo episodio.';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '$watched/$total visti';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return 'Continua $episodeKey';
  }

  @override
  String get profilesTitle => 'Profili';

  @override
  String get switchProfileTitle => 'Chi sta guardando?';

  @override
  String get addProfileButton => 'Aggiungi profilo';

  @override
  String get editProfileTitle => 'Modifica profilo';

  @override
  String get newProfileTitle => 'Crea profilo';

  @override
  String get profileNameLabel => 'Nome del profilo';

  @override
  String get profileNameRequired => 'Inserisci un nome per il profilo.';

  @override
  String get avatarColorLabel => 'Colore avatar';

  @override
  String get avatarIconLabel => 'Icona avatar';

  @override
  String get kidsProfileToggle => 'Profilo bambini';

  @override
  String get kidsProfileDescription =>
      'Limita i contenuti ai titoli adatti ai minori.';

  @override
  String get deleteProfileButton => 'Elimina profilo';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'Eliminare il profilo $name?';
  }

  @override
  String get deleteProfileConfirmBody =>
      'Questa azione eliminerà definitivamente questo profilo, la sua libreria e i progressi. L\'azione non può essere annullata.';

  @override
  String get cannotDeleteLastProfile =>
      'Non puoi eliminare l\'unico profilo rimasto.';

  @override
  String get activeProfileIndicator => 'Profilo attivo';

  @override
  String get manageProfilesButton => 'Gestisci profili';

  @override
  String get historyTitle => 'Cronologia visualizzazioni';

  @override
  String get historyEmptyTitle => 'Nessuna visualizzazione recente';

  @override
  String get historyEmptyDescription =>
      'Guarda un episodio o una stagione per iniziare a creare la tua timeline.';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return 'Visto $episodeKey di $seriesTitle';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return 'Completata la stagione $season di $seriesTitle ($count ep.)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return 'Segnati $count episodi visti di $seriesTitle';
  }

  @override
  String get historyClearButton => 'Cancella cronologia';

  @override
  String get historyClearConfirmTitle => 'Cancellare la cronologia?';

  @override
  String get historyClearConfirmBody =>
      'Questa azione rimuoverà tutti gli eventi registrati. I progressi della tua libreria rimarranno invariati.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsAccountSection => 'Account';

  @override
  String settingsSignedInAs(String email) {
    return 'Accesso effettuato come $email';
  }

  @override
  String get settingsProfilesSection => 'Profili della casa';

  @override
  String get settingsAppearanceSection => 'Aspetto';

  @override
  String get settingsThemeMode => 'Tema';

  @override
  String get settingsThemeLight => 'Daylight Ticket Cream';

  @override
  String get settingsThemeDark => 'Theater OLED';

  @override
  String get settingsThemeSystem => 'Predefinito di sistema';

  @override
  String get settingsUiLanguage => 'Lingua dell\'app';

  @override
  String get settingsContentLocale => 'Lingua preferita dei contenuti';

  @override
  String get settingsWatchRegion => 'Regione di streaming';

  @override
  String get settingsNotificationsSection => 'Notifiche';

  @override
  String get settingsNotificationsToggle =>
      'Notifiche di rilascio nuovi episodi';

  @override
  String get settingsNotificationsSubtitle =>
      'Ricevi avvisi quando le serie TV o gli anime tracciati pubblicano nuovi episodi.';

  @override
  String get settingsSyncTokenButton => 'Sincronizza token notifiche push';

  @override
  String get settingsTokenSyncedMessage =>
      'Token delle notifiche push sincronizzato con successo.';

  @override
  String get settingsStorageSection => 'Dati e archiviazione';

  @override
  String get settingsClearCacheButton => 'Cancella cache locale';

  @override
  String get settingsCacheClearedMessage => 'Cache locale svuotata.';

  @override
  String get settingsSavedMessage => 'Impostazioni salvate.';

  @override
  String get settingsSignOutButton => 'Disconnettiti';

  @override
  String get settingsSignOutConfirmTitle => 'Disconnettersi da Frame?';

  @override
  String get settingsSignOutConfirmBody =>
      'La tua libreria e la cronologia rimarranno al sicuro sul cloud.';

  @override
  String get settingsAboutSection => 'Informazioni';

  @override
  String settingsAppVersion(String version) {
    return 'Versione $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title, $status, $watched di $total episodi visti';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title, Anime, $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count episodi da vedere';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '$percent% completato';
  }

  @override
  String statusChipSemantics(String label) {
    return 'Stato filtro: $label';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return 'Segna $episodeKey come visto';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return 'Segna $episodeKey come non visto';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return 'Segna episodi precedenti fino a $episodeKey come visti';
  }

  @override
  String get episodeRowTapHint =>
      'Tocca per modificare lo stato di visualizzazione';

  @override
  String get episodeRowLongPressHint =>
      'Tieni premuto per segnare gli episodi precedenti come visti';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: Stagione $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$watched di $total episodi';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '$percent% completato, $watched di $total episodi visti';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return 'Immagine di sfondo per $title';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return 'Locandina di $title';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return 'Guarda $episodeKey';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return 'Guarda $episodeKey, segna $title $episodeKey come visto';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return 'Segnato $title $episodeKey come visto';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return 'Segna $episodeKey come visto';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return 'Segna $episodeKey come visto, l\'ultimo episodio non visto di $title';
  }

  @override
  String get showPasswordTooltip => 'Mostra password';

  @override
  String get hidePasswordTooltip => 'Nascondi password';

  @override
  String get clearSearchTooltip => 'Cancella testo di ricerca';

  @override
  String profileAvatarSemantics(String name) {
    return 'Avatar del profilo $name';
  }

  @override
  String switchProfileSemantics(String name) {
    return 'Passa al profilo $name';
  }

  @override
  String get externalLinkError =>
      'Impossibile aprire il link nel browser esterno.';

  @override
  String get episodeUnavailableNotice =>
      'Questo episodio non è attualmente disponibile.';

  @override
  String get airStatusOngoing => 'In corso';

  @override
  String get airStatusConcluded => 'Conclusa';

  @override
  String get homeSectionCompleted => 'Completate';

  @override
  String get homeSectionOnHoldDropped => 'In pausa / Abbandonate';

  @override
  String get episodeUpcomingBadge => 'Non trasmesso';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '$watched/$aired usciti • $upcoming non ancora usciti';
  }

  @override
  String get noAiredEpisodesNotice =>
      'Nessun episodio ancora trasmesso in questa stagione.';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'Disponibile solo quando la serie è conclusa; guarda tutti gli episodi trasmessi per apparire in Al passo.';

  @override
  String get statusWatchingAutoCompletedHint =>
      'Tutti gli episodi trasmessi sono stati visti: questa serie conclusa è Completata.';

  @override
  String get homeSectionCountdown => 'Conto alla rovescia';

  @override
  String get countdownToday => 'In onda oggi';

  @override
  String get countdownTomorrow => 'Domani';

  @override
  String countdownInDays(int days) {
    return 'Tra $days g';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '${days}g ${hours}h';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String countdownSeasonLabel(String season) {
    return 'Stagione $season';
  }

  @override
  String get airStatusUnclear => 'Incerto';
}

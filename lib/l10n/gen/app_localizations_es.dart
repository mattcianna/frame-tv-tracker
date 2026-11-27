// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'Tu rastreador de episodios de series y anime';

  @override
  String get loginTitle => 'Iniciar sesión en Frame';

  @override
  String get signUpTitle => 'Crear cuenta de Frame';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get passwordLabel => 'Contraseña';

  @override
  String get displayNameLabel => 'Nombre visible (opcional)';

  @override
  String get signInButton => 'Iniciar sesión';

  @override
  String get signUpButton => 'Crear cuenta';

  @override
  String get switchToSignUp => '¿Nuevo por aquí? Crea una cuenta';

  @override
  String get switchToSignIn => '¿Ya tienes una cuenta? Inicia sesión';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get devQuickLoginButton => 'Inicio de sesión de prueba QA';

  @override
  String get authInvalidCredentialsError =>
      'Correo electrónico o contraseña no válidos.';

  @override
  String get authEmailAlreadyInUseError =>
      'Ya existe una cuenta con este correo electrónico.';

  @override
  String get authWeakPasswordError =>
      'La contraseña debe tener al menos 6 caracteres.';

  @override
  String get authNetworkError =>
      'Error de red. Revisa tu conexión e inténtalo de nuevo.';

  @override
  String get authGoogleCancelledError =>
      'Se canceló el inicio de sesión con Google.';

  @override
  String get authUnknownError =>
      'Error de autenticación. Por favor inténtalo de nuevo.';

  @override
  String get authEmailRequiredError =>
      'Introduce tu dirección de correo electrónico.';

  @override
  String get authPasswordRequiredError => 'Introduce tu contraseña.';

  @override
  String get navLibrary => 'Biblioteca';

  @override
  String get navDiscover => 'Descubrir';

  @override
  String get navHistory => 'Historial';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get statusAll => 'Todos';

  @override
  String get statusWatching => 'Viendo';

  @override
  String get statusPlanToWatch => 'Por ver';

  @override
  String get statusCompleted => 'Completado';

  @override
  String get statusOnHold => 'En pausa';

  @override
  String get statusDropped => 'Abandonado';

  @override
  String get libraryTitle => 'Biblioteca';

  @override
  String get homeSectionWatching => 'Viendo';

  @override
  String get homeSectionCaughtUp => 'Al día';

  @override
  String get homeSectionOnHoldFinished => 'En pausa / Finalizados';

  @override
  String get homeUpToDateTitle => '¡Estás al día con todo!';

  @override
  String get homeUpToDateDescription =>
      'No tienes episodios pendientes de ver.';

  @override
  String get homeUpToDateAction => 'Descubrir series';

  @override
  String get markAllCaughtUpAction => 'Marcar todos los emitidos como vistos';

  @override
  String sectionCollapseSemantics(String section) {
    return 'Alternar sección $section';
  }

  @override
  String get librarySearchHint => 'Filtrar biblioteca...';

  @override
  String get libraryEmptyTitle => 'Tu biblioteca está vacía';

  @override
  String get libraryEmptyDescription =>
      'Busca en TMDB y AniList para seguir series de TV, anime, temporadas y episodios.';

  @override
  String get libraryEmptyAction => 'Descubrir series';

  @override
  String get libraryFilterEmptyTitle =>
      'Ningún título coincide con este filtro';

  @override
  String get libraryFilterEmptyDescription =>
      'Prueba a borrar la búsqueda o a seleccionar otro estado.';

  @override
  String get libraryClearFilters => 'Borrar filtros';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count pendientes';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'Ep. $episode';
  }

  @override
  String get removeFromLibrary => 'Eliminar de la biblioteca';

  @override
  String get removeFromLibraryConfirmTitle => '¿Eliminar de la biblioteca?';

  @override
  String get removeFromLibraryConfirmBody =>
      'Esto eliminará la serie y tu progreso de este perfil. El historial de reproducción permanecerá intacto.';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get confirmAction => 'Confirmar';

  @override
  String get removeAction => 'Eliminar';

  @override
  String get retryAction => 'Reintentar';

  @override
  String get refreshTooltip => 'Actualizar';

  @override
  String get saveAction => 'Guardar';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String get editAction => 'Editar';

  @override
  String get closeAction => 'Cerrar';

  @override
  String get loadingLabel => 'Cargando...';

  @override
  String get genericErrorTitle => 'Algo salió mal';

  @override
  String get discoverTitle => 'Descubrir';

  @override
  String get discoverSearchHint => 'Buscar series y anime...';

  @override
  String get discoverPopularHeader => 'Tendencias y populares';

  @override
  String get discoverResultsHeader => 'Resultados de búsqueda';

  @override
  String get discoverEmptyTitle => 'No se encontraron series';

  @override
  String get discoverEmptyDescription =>
      'No se encontró ninguna serie o anime que coincida con tu búsqueda.';

  @override
  String get discoverRateLimitError =>
      'Límite de solicitudes alcanzado. Espera un momento y vuelve a intentarlo.';

  @override
  String get discoverOfflineNotice =>
      'Modo sin conexión: mostrando resultados en caché si están disponibles.';

  @override
  String get seriesDetailTitle => 'Detalles de la serie';

  @override
  String get addToLibrary => 'Añadir a la biblioteca';

  @override
  String get inLibrary => 'En biblioteca';

  @override
  String get changeStatus => 'Cambiar estado';

  @override
  String get synopsisTitle => 'Sinopsis';

  @override
  String get noSynopsis => 'No hay sinopsis disponible.';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'Ep. $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'Ep. $episode se emite en ${days}d ${hours}h';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'Próxima emisión: $date';
  }

  @override
  String get animeBadgeLabel => 'Anime';

  @override
  String get studioLabel => 'Estudio';

  @override
  String get scoreLabel => 'Puntuación';

  @override
  String get statusLabel => 'Estado';

  @override
  String get networkLabel => 'Cadena';

  @override
  String get genresLabel => 'Géneros';

  @override
  String get firstAirDateLabel => 'Primera emisión';

  @override
  String get watchProvidersTitle => 'Dónde ver';

  @override
  String get watchProvidersStream => 'Streaming';

  @override
  String get watchProvidersBuy => 'Comprar';

  @override
  String get watchProvidersRent => 'Alquilar';

  @override
  String noWatchProviders(String region) {
    return 'No se encontraron plataformas de streaming en $region.';
  }

  @override
  String get watchTrailerAction => 'Ver tráiler';

  @override
  String get trailerUnavailable => 'No hay tráiler disponible.';

  @override
  String get justWatchAttribution =>
      'Datos de streaming proporcionados por JustWatch';

  @override
  String get seasonsAndEpisodesTitle => 'Temporadas y episodios';

  @override
  String seasonLabel(String number) {
    return 'Temporada $number';
  }

  @override
  String get specialsLabel => 'Especiales / OVA';

  @override
  String episodeLabel(String number) {
    return 'Ep. $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'Marcar episodio como visto';

  @override
  String get markEpisodeUnwatchedTooltip => 'Marcar episodio como no visto';

  @override
  String get markSeasonWatchedTooltip => 'Marcar temporada como vista';

  @override
  String get markPreviousWatchedTooltip =>
      'Marcar episodios anteriores como vistos';

  @override
  String get bulkWatchSheetTitle => '¿Marcar episodios anteriores como vistos?';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return '¿Marcar $episodeKey y los $count episodios anteriores no vistos como vistos en tu biblioteca?';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return 'Marcar $count episodios';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return 'Todos los episodios anteriores hasta $episodeKey ya están vistos.';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'Emitido el $date';
  }

  @override
  String get episodeOverviewEmpty =>
      'No hay descripción disponible para este episodio.';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '$watched/$total vistos';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return 'Continuar $episodeKey';
  }

  @override
  String get profilesTitle => 'Perfiles';

  @override
  String get switchProfileTitle => '¿Quién está viendo?';

  @override
  String get addProfileButton => 'Añadir perfil';

  @override
  String get editProfileTitle => 'Editar perfil';

  @override
  String get newProfileTitle => 'Crear perfil';

  @override
  String get profileNameLabel => 'Nombre del perfil';

  @override
  String get profileNameRequired => 'Por favor introduce un nombre de perfil.';

  @override
  String get avatarColorLabel => 'Color del avatar';

  @override
  String get avatarIconLabel => 'Icono del avatar';

  @override
  String get kidsProfileToggle => 'Perfil infantil';

  @override
  String get kidsProfileDescription =>
      'Restringe el contenido a títulos aptos para todas las edades.';

  @override
  String get deleteProfileButton => 'Eliminar perfil';

  @override
  String deleteProfileConfirmTitle(String name) {
    return '¿Eliminar el perfil $name?';
  }

  @override
  String get deleteProfileConfirmBody =>
      'Esto eliminará permanentemente este perfil, su biblioteca y el progreso de visualización. Esta acción no se puede deshacer.';

  @override
  String get cannotDeleteLastProfile =>
      'No puedes eliminar el único perfil existente.';

  @override
  String get activeProfileIndicator => 'Perfil activo';

  @override
  String get manageProfilesButton => 'Gestionar perfiles';

  @override
  String get historyTitle => 'Historial de visualización';

  @override
  String get historyEmptyTitle => 'Aún no hay historial de visualización';

  @override
  String get historyEmptyDescription =>
      'Marca un episodio o temporada como visto para crear tu cronología.';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return 'Visto $episodeKey de $seriesTitle';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return 'Completada temporada $season de $seriesTitle ($count ep.)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return 'Marcados $count episodios vistos de $seriesTitle';
  }

  @override
  String get historyClearButton => 'Borrar historial';

  @override
  String get historyClearConfirmTitle =>
      '¿Borrar el historial de visualización?';

  @override
  String get historyClearConfirmBody =>
      'Esto eliminará todas las entradas del historial. El progreso de tu biblioteca no cambiará.';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsAccountSection => 'Cuenta';

  @override
  String settingsSignedInAs(String email) {
    return 'Conectado como $email';
  }

  @override
  String get settingsProfilesSection => 'Perfiles del hogar';

  @override
  String get settingsAppearanceSection => 'Apariencia';

  @override
  String get settingsThemeMode => 'Tema';

  @override
  String get settingsThemeLight =>
      'Crema billete diurno (Daylight Ticket Cream)';

  @override
  String get settingsThemeDark => 'Cine OLED (Theater OLED)';

  @override
  String get settingsThemeSystem => 'Predeterminado del sistema';

  @override
  String get settingsUiLanguage => 'Idioma de la aplicación';

  @override
  String get settingsContentLocale => 'Idioma de contenido preferido';

  @override
  String get settingsWatchRegion => 'Región de streaming';

  @override
  String get settingsNotificationsSection => 'Notificaciones';

  @override
  String get settingsNotificationsToggle => 'Alertas de nuevos episodios';

  @override
  String get settingsNotificationsSubtitle =>
      'Recibe notificaciones cuando las series o animes que sigues estrenen episodios.';

  @override
  String get settingsSyncTokenButton => 'Sincronizar token de notificaciones';

  @override
  String get settingsTokenSyncedMessage =>
      'Token de notificaciones sincronizado con éxito.';

  @override
  String get settingsStorageSection => 'Datos y almacenamiento';

  @override
  String get settingsClearCacheButton => 'Borrar caché local';

  @override
  String get settingsCacheClearedMessage => 'Caché local borrada.';

  @override
  String get settingsSavedMessage => 'Ajustes guardados.';

  @override
  String get settingsSignOutButton => 'Cerrar sesión';

  @override
  String get settingsSignOutConfirmTitle => '¿Cerrar sesión en Frame?';

  @override
  String get settingsSignOutConfirmBody =>
      'Tu biblioteca e historial de visualización permanecerán a salvo en la nube.';

  @override
  String get settingsAboutSection => 'Acerca de';

  @override
  String settingsAppVersion(String version) {
    return 'Versión $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title, $status, $watched de $total episodios vistos';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title, Anime, $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count episodios pendientes';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '$percent% completado';
  }

  @override
  String statusChipSemantics(String label) {
    return 'Filtro de estado $label';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return 'Marcar $episodeKey como visto';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return 'Marcar $episodeKey como no visto';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return 'Marcar episodios anteriores como vistos hasta $episodeKey';
  }

  @override
  String get episodeRowTapHint => 'Toca para cambiar estado de visto';

  @override
  String get episodeRowLongPressHint =>
      'Mantén presionado para marcar episodios anteriores como vistos';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action: Temporada $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$watched de $total episodios';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '$percent% completado, $watched de $total episodios vistos';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return 'Fondo de portada de $title';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return 'Póster de $title';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return 'Ver $episodeKey';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return 'Ver $episodeKey, marcar $title $episodeKey como visto';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return 'Marcado $title $episodeKey como visto';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return 'Marcar $episodeKey como visto';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return 'Marcar $episodeKey como visto, último episodio pendiente de $title';
  }

  @override
  String get showPasswordTooltip => 'Mostrar contraseña';

  @override
  String get hidePasswordTooltip => 'Ocultar contraseña';

  @override
  String get clearSearchTooltip => 'Borrar consulta de búsqueda';

  @override
  String profileAvatarSemantics(String name) {
    return 'Avatar del perfil de $name';
  }

  @override
  String switchProfileSemantics(String name) {
    return 'Cambiar al perfil $name';
  }

  @override
  String get externalLinkError =>
      'No se puede abrir el enlace en el navegador externo.';

  @override
  String get episodeUnavailableNotice =>
      'Este episodio no está disponible actualmente.';

  @override
  String get airStatusOngoing => 'En emisión';

  @override
  String get airStatusConcluded => 'Finalizada';

  @override
  String get homeSectionCompleted => 'Completadas';

  @override
  String get homeSectionOnHoldDropped => 'En pausa / Abandonadas';

  @override
  String get episodeUpcomingBadge => 'No emitido';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '$watched/$aired emitidos • $upcoming no emitidos';
  }

  @override
  String get noAiredEpisodesNotice =>
      'Aún no se ha emitido ningún episodio de esta temporada.';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'Solo disponible una vez que la serie concluye; mira todos los emitidos para aparecer en Al día.';

  @override
  String get statusWatchingAutoCompletedHint =>
      'Todos los episodios emitidos están vistos: esta serie finalizada está Completada.';

  @override
  String get homeSectionCountdown => 'Próximos estrenos';

  @override
  String get countdownToday => 'Se emite hoy';

  @override
  String get countdownTomorrow => 'Mañana';

  @override
  String countdownInDays(int days) {
    return 'En $days d';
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
  String get airStatusUnclear => 'Incierto';
}

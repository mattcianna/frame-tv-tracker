// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Frame';

  @override
  String get appTagline => 'Votre suivi d\'épisodes de séries et d\'animés';

  @override
  String get loginTitle => 'Connexion à Frame';

  @override
  String get signUpTitle => 'Créer un compte Frame';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get displayNameLabel => 'Nom d\'affichage (facultatif)';

  @override
  String get signInButton => 'Se connecter';

  @override
  String get signUpButton => 'Créer un compte';

  @override
  String get switchToSignUp => 'Nouveau ? Créer un compte';

  @override
  String get switchToSignIn => 'Vous avez déjà un compte ? Se connecter';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get devQuickLoginButton => 'Connexion compte test QA';

  @override
  String get authInvalidCredentialsError => 'E-mail ou mot de passe invalide.';

  @override
  String get authEmailAlreadyInUseError =>
      'Un compte existe déjà avec cette adresse e-mail.';

  @override
  String get authWeakPasswordError =>
      'Le mot de passe doit comporter au moins 6 caractères.';

  @override
  String get authNetworkError =>
      'Erreur réseau. Vérifiez votre connexion et réessayez.';

  @override
  String get authGoogleCancelledError =>
      'La connexion avec Google a été annulée.';

  @override
  String get authUnknownError =>
      'Échec de l\'authentification. Veuillez réessayer.';

  @override
  String get authEmailRequiredError => 'Entrez votre adresse e-mail.';

  @override
  String get authPasswordRequiredError => 'Entrez votre mot de passe.';

  @override
  String get navLibrary => 'Bibliothèque';

  @override
  String get navDiscover => 'Découvrir';

  @override
  String get navHistory => 'Historique';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get statusAll => 'Tous';

  @override
  String get statusWatching => 'En cours';

  @override
  String get statusPlanToWatch => 'À voir';

  @override
  String get statusCompleted => 'Terminé';

  @override
  String get statusOnHold => 'En pause';

  @override
  String get statusDropped => 'Abandonné';

  @override
  String get libraryTitle => 'Bibliothèque';

  @override
  String get homeSectionWatching => 'En cours de visionnage';

  @override
  String get homeSectionCaughtUp => 'À jour';

  @override
  String get homeSectionOnHoldFinished => 'En pause / Terminés';

  @override
  String get homeUpToDateTitle => 'Vous êtes complètement à jour !';

  @override
  String get homeUpToDateDescription =>
      'Aucun épisode en attente pour le moment.';

  @override
  String get homeUpToDateAction => 'Découvrir des séries';

  @override
  String get markAllCaughtUpAction =>
      'Marquer tous les épisodes diffusés comme vus';

  @override
  String sectionCollapseSemantics(String section) {
    return 'Basculer la section $section';
  }

  @override
  String get librarySearchHint => 'Filtrer la bibliothèque...';

  @override
  String get libraryEmptyTitle => 'Votre bibliothèque est vide';

  @override
  String get libraryEmptyDescription =>
      'Recherchez sur TMDB et AniList pour suivre vos séries, animés, saisons et épisodes.';

  @override
  String get libraryEmptyAction => 'Découvrir des séries';

  @override
  String get libraryFilterEmptyTitle => 'Aucun titre ne correspond à ce filtre';

  @override
  String get libraryFilterEmptyDescription =>
      'Essayez d\'effacer la recherche ou de sélectionner un autre statut.';

  @override
  String get libraryClearFilters => 'Effacer les filtres';

  @override
  String libraryUnwatchedEpisodes(int count) {
    return '$count non vus';
  }

  @override
  String episodesWatchedProgress(String episode) {
    return 'Ép. $episode';
  }

  @override
  String get removeFromLibrary => 'Retirer de la bibliothèque';

  @override
  String get removeFromLibraryConfirmTitle => 'Retirer de la bibliothèque ?';

  @override
  String get removeFromLibraryConfirmBody =>
      'Cela supprimera la série et votre progression de ce profil. L\'historique reste conservé.';

  @override
  String get cancelAction => 'Annuler';

  @override
  String get confirmAction => 'Confirmer';

  @override
  String get removeAction => 'Supprimer';

  @override
  String get retryAction => 'Réessayer';

  @override
  String get refreshTooltip => 'Actualiser';

  @override
  String get saveAction => 'Enregistrer';

  @override
  String get deleteAction => 'Supprimer';

  @override
  String get editAction => 'Modifier';

  @override
  String get closeAction => 'Fermer';

  @override
  String get loadingLabel => 'Chargement...';

  @override
  String get genericErrorTitle => 'Une erreur est survenue';

  @override
  String get discoverTitle => 'Découvrir';

  @override
  String get discoverSearchHint => 'Rechercher des séries et animés...';

  @override
  String get discoverPopularHeader => 'Tendances et populaires';

  @override
  String get discoverResultsHeader => 'Résultats de recherche';

  @override
  String get discoverEmptyTitle => 'Aucune série trouvée';

  @override
  String get discoverEmptyDescription =>
      'Aucune série ou animé ne correspond à votre recherche.';

  @override
  String get discoverRateLimitError =>
      'Limite de requêtes atteinte. Veuillez patienter un instant et réessayer.';

  @override
  String get discoverOfflineNotice =>
      'Mode hors ligne : affichage des résultats en cache si disponibles.';

  @override
  String get seriesDetailTitle => 'Détails de la série';

  @override
  String get addToLibrary => 'Ajouter à la bibliothèque';

  @override
  String get inLibrary => 'Dans la bibliothèque';

  @override
  String get changeStatus => 'Changer le statut';

  @override
  String get synopsisTitle => 'Synopsis';

  @override
  String get noSynopsis => 'Aucun synopsis disponible.';

  @override
  String episodesProgressFraction(int watched, int total) {
    return 'Ép. $watched / $total';
  }

  @override
  String nextEpisodeCountdown(String episode, int days, int hours) {
    return 'Ép. $episode diffusé dans ${days}j ${hours}h';
  }

  @override
  String nextAirDateLabel(String date) {
    return 'Prochaine diffusion : $date';
  }

  @override
  String get animeBadgeLabel => 'Animé';

  @override
  String get studioLabel => 'Studio';

  @override
  String get scoreLabel => 'Note';

  @override
  String get statusLabel => 'Statut';

  @override
  String get networkLabel => 'Réseau';

  @override
  String get genresLabel => 'Genres';

  @override
  String get firstAirDateLabel => 'Première diffusion';

  @override
  String get watchProvidersTitle => 'Où regarder';

  @override
  String get watchProvidersStream => 'Streaming';

  @override
  String get watchProvidersBuy => 'Acheter';

  @override
  String get watchProvidersRent => 'Louer';

  @override
  String noWatchProviders(String region) {
    return 'Aucune plateforme de streaming trouvée en $region.';
  }

  @override
  String get watchTrailerAction => 'Bande-annonce';

  @override
  String get trailerUnavailable => 'Aucune bande-annonce disponible.';

  @override
  String get justWatchAttribution =>
      'Données de streaming fournies par JustWatch';

  @override
  String get seasonsAndEpisodesTitle => 'Saisons et épisodes';

  @override
  String seasonLabel(String number) {
    return 'Saison $number';
  }

  @override
  String get specialsLabel => 'Épisodes spéciaux / OVA';

  @override
  String episodeLabel(String number) {
    return 'Ép. $number';
  }

  @override
  String episodeKeyFormat(String season, String episode) {
    return 'S${season}E$episode';
  }

  @override
  String get markEpisodeWatchedTooltip => 'Marquer l\'épisode comme vu';

  @override
  String get markEpisodeUnwatchedTooltip => 'Marquer l\'épisode comme non vu';

  @override
  String get markSeasonWatchedTooltip => 'Marquer la saison comme vue';

  @override
  String get markPreviousWatchedTooltip =>
      'Marquer les épisodes précédents comme vus';

  @override
  String get bulkWatchSheetTitle =>
      'Marquer les épisodes précédents comme vus ?';

  @override
  String bulkWatchSheetMessage(String episodeKey, int count) {
    return 'Marquer $episodeKey et les $count épisodes précédents non vus comme vus dans votre bibliothèque ?';
  }

  @override
  String bulkWatchSheetConfirm(int count) {
    return 'Marquer $count épisodes';
  }

  @override
  String bulkWatchAllAlreadyWatched(String episodeKey) {
    return 'Tous les épisodes précédents jusqu\'à $episodeKey sont déjà vus.';
  }

  @override
  String episodeAirDateLabel(String date) {
    return 'Diffusé le $date';
  }

  @override
  String get episodeOverviewEmpty =>
      'Aucune description disponible pour cet épisode.';

  @override
  String seasonProgressSummary(int watched, int total) {
    return '$watched/$total vus';
  }

  @override
  String continueEpisodeLabel(String episodeKey) {
    return 'Continuer $episodeKey';
  }

  @override
  String get profilesTitle => 'Profils';

  @override
  String get switchProfileTitle => 'Qui regarde ?';

  @override
  String get addProfileButton => 'Ajouter un profil';

  @override
  String get editProfileTitle => 'Modifier le profil';

  @override
  String get newProfileTitle => 'Créer un profil';

  @override
  String get profileNameLabel => 'Nom du profil';

  @override
  String get profileNameRequired => 'Veuillez entrer un nom de profil.';

  @override
  String get avatarColorLabel => 'Couleur de l\'avatar';

  @override
  String get avatarIconLabel => 'Icône de l\'avatar';

  @override
  String get kidsProfileToggle => 'Profil enfants';

  @override
  String get kidsProfileDescription =>
      'Limite le contenu aux programmes adaptés aux enfants.';

  @override
  String get deleteProfileButton => 'Supprimer le profil';

  @override
  String deleteProfileConfirmTitle(String name) {
    return 'Supprimer le profil $name ?';
  }

  @override
  String get deleteProfileConfirmBody =>
      'Cette action supprimera définitivement ce profil, sa bibliothèque et sa progression. Cette action est irréversible.';

  @override
  String get cannotDeleteLastProfile =>
      'Vous ne pouvez pas supprimer le seul profil existant.';

  @override
  String get activeProfileIndicator => 'Profil actif';

  @override
  String get manageProfilesButton => 'Gérer les profils';

  @override
  String get historyTitle => 'Historique de visionnage';

  @override
  String get historyEmptyTitle =>
      'Aucun historique de visionnage pour le moment';

  @override
  String get historyEmptyDescription =>
      'Regardez un épisode ou une saison pour commencer à enrichir votre chronologie.';

  @override
  String historyActionEpisodeWatched(String episodeKey, String seriesTitle) {
    return 'Vu $episodeKey de $seriesTitle';
  }

  @override
  String historyActionSeasonWatched(
    String season,
    String seriesTitle,
    int count,
  ) {
    return 'Saison $season terminée de $seriesTitle ($count ép.)';
  }

  @override
  String historyActionBulkWatched(int count, String seriesTitle) {
    return '$count épisodes marqués comme vus pour $seriesTitle';
  }

  @override
  String get historyClearButton => 'Effacer l\'historique';

  @override
  String get historyClearConfirmTitle =>
      'Effacer l\'historique de visionnage ?';

  @override
  String get historyClearConfirmBody =>
      'Cela supprimera toutes les entrées de l\'historique. Votre progression dans la bibliothèque reste inchangée.';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsAccountSection => 'Compte';

  @override
  String settingsSignedInAs(String email) {
    return 'Connecté en tant que $email';
  }

  @override
  String get settingsProfilesSection => 'Profils du foyer';

  @override
  String get settingsAppearanceSection => 'Apparence';

  @override
  String get settingsThemeMode => 'Thème';

  @override
  String get settingsThemeLight =>
      'Crème ticket cinéma (Daylight Ticket Cream)';

  @override
  String get settingsThemeDark => 'Cinéma OLED (Theater OLED)';

  @override
  String get settingsThemeSystem => 'Système par défaut';

  @override
  String get settingsUiLanguage => 'Langue de l\'application';

  @override
  String get settingsContentLocale => 'Langue de contenu préférée';

  @override
  String get settingsWatchRegion => 'Région de streaming';

  @override
  String get settingsNotificationsSection => 'Notifications';

  @override
  String get settingsNotificationsToggle => 'Alertes de nouveaux épisodes';

  @override
  String get settingsNotificationsSubtitle =>
      'Recevez des alertes lorsque les séries ou animés suivis diffusent un nouvel épisode.';

  @override
  String get settingsSyncTokenButton => 'Synchroniser le jeton de notification';

  @override
  String get settingsTokenSyncedMessage =>
      'Jeton de notification synchronisé avec succès.';

  @override
  String get settingsStorageSection => 'Données et stockage';

  @override
  String get settingsClearCacheButton => 'Vider le cache local';

  @override
  String get settingsCacheClearedMessage => 'Cache local vidé.';

  @override
  String get settingsSavedMessage => 'Paramètres enregistrés.';

  @override
  String get settingsSignOutButton => 'Se déconnecter';

  @override
  String get settingsSignOutConfirmTitle => 'Se déconnecter de Frame ?';

  @override
  String get settingsSignOutConfirmBody =>
      'Votre bibliothèque et votre historique restent sauvegardés en toute sécurité dans le cloud.';

  @override
  String get settingsAboutSection => 'À propos';

  @override
  String settingsAppVersion(String version) {
    return 'Version $version';
  }

  @override
  String seriesCardSemantics(
    String title,
    String status,
    int watched,
    int total,
  ) {
    return '$title, $status, $watched sur $total épisodes vus';
  }

  @override
  String seriesCardAnimeSemantics(String title, String status) {
    return '$title, Animé, $status';
  }

  @override
  String seriesCardUnwatchedSemantics(int count) {
    return '$count épisodes non vus';
  }

  @override
  String seriesCardProgressSemantics(int percent) {
    return '$percent % terminé';
  }

  @override
  String statusChipSemantics(String label) {
    return 'Filtre d\'état $label';
  }

  @override
  String episodeRowMarkWatchedSemantics(String episodeKey) {
    return 'Marquer $episodeKey comme vu';
  }

  @override
  String episodeRowMarkUnwatchedSemantics(String episodeKey) {
    return 'Marquer $episodeKey comme non vu';
  }

  @override
  String episodeRowMarkPreviousSemantics(String episodeKey) {
    return 'Marquer les épisodes précédents comme vus jusqu\'à $episodeKey';
  }

  @override
  String get episodeRowTapHint => 'Appuyer pour basculer l\'état vu';

  @override
  String get episodeRowLongPressHint =>
      'Appui long pour marquer les épisodes précédents comme vus';

  @override
  String seasonTileMarkSemantics(String action, String seasonNumber) {
    return '$action : Saison $seasonNumber';
  }

  @override
  String progressHeaderSummary(int watched, int total) {
    return '$watched sur $total épisodes';
  }

  @override
  String progressHeaderSemantics(int percent, int watched, int total) {
    return '$percent % terminé, $watched sur $total épisodes vus';
  }

  @override
  String progressHeaderBackdropSemantics(String title) {
    return 'Bannière d\'arrière-plan pour $title';
  }

  @override
  String progressHeaderPosterSemantics(String title) {
    return 'Affiche pour $title';
  }

  @override
  String homeQuickMarkWatchedLabel(String episodeKey) {
    return 'Voir $episodeKey';
  }

  @override
  String homeQuickMarkWatchedSemantics(String title, String episodeKey) {
    return 'Regarder $episodeKey, marquer $title $episodeKey comme vu';
  }

  @override
  String homeQuickMarkWatchedSuccess(String title, String episodeKey) {
    return '$title $episodeKey marqué comme vu';
  }

  @override
  String detailQuickMarkLatestLabel(String episodeKey) {
    return 'Marquer $episodeKey comme vu';
  }

  @override
  String detailQuickMarkLatestSemantics(String episodeKey, String title) {
    return 'Marquer $episodeKey comme vu, dernier épisode non vu de $title';
  }

  @override
  String get showPasswordTooltip => 'Afficher le mot de passe';

  @override
  String get hidePasswordTooltip => 'Masquer le mot de passe';

  @override
  String get clearSearchTooltip => 'Effacer la recherche';

  @override
  String profileAvatarSemantics(String name) {
    return 'Avatar du profil $name';
  }

  @override
  String switchProfileSemantics(String name) {
    return 'Passer au profil $name';
  }

  @override
  String get externalLinkError =>
      'Impossible d\'ouvrir le lien dans le navigateur externe.';

  @override
  String get episodeUnavailableNotice =>
      'Cet épisode est actuellement indisponible.';

  @override
  String get airStatusOngoing => 'En cours';

  @override
  String get airStatusConcluded => 'Terminée';

  @override
  String get homeSectionCompleted => 'Terminées';

  @override
  String get homeSectionOnHoldDropped => 'En pause / Abandonnées';

  @override
  String get episodeUpcomingBadge => 'Non diffusé';

  @override
  String seasonProgressAiredSummary(int watched, int aired, int upcoming) {
    return '$watched/$aired diffusés • $upcoming à venir';
  }

  @override
  String get noAiredEpisodesNotice =>
      'Aucun épisode n\'a encore été diffusé pour cette saison.';

  @override
  String get statusCompletedConcludedOnlyHint =>
      'Disponible uniquement lorsque la série est terminée ; regardez tous les épisodes diffusés pour être À jour.';

  @override
  String get statusWatchingAutoCompletedHint =>
      'Tous les épisodes diffusés sont vus : cette série terminée est considérée comme Terminée.';

  @override
  String get homeSectionCountdown => 'Compte à rebours';

  @override
  String get countdownToday => 'Diffusé aujourd\'hui';

  @override
  String get countdownTomorrow => 'Demain';

  @override
  String countdownInDays(int days) {
    return 'Dans $days j';
  }

  @override
  String countdownInDaysHours(int days, int hours) {
    return '${days}j ${hours}h';
  }

  @override
  String countdownInHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}min';
  }

  @override
  String countdownSeasonLabel(String season) {
    return 'Saison $season';
  }

  @override
  String get airStatusUnclear => 'Incertain';
}

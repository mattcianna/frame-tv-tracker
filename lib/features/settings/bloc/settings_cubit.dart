import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:frame/features/settings/bloc/settings_state.dart';
import 'package:library_repository/library_repository.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:shows_repository/shows_repository.dart';

/// Cubit managing user profile preferences, household profiles, FCM push
/// notification tokens, local cache, and authentication sign-out.
class SettingsCubit extends Cubit<SettingsState> {
  /// Creates a [SettingsCubit] and starts watching user settings.
  new({
    required this.libraryRepository,
    required this.authRepository,
    required this.notificationsRepository,
    required this.uid,
    this.showsRepository,
    this.email,
    this.displayName,
    this.photoUrl,
    this.isEmulatorMode = false,
    this.deviceId = 'device-1',
    this.platform = 'android',
  }) : super(const SettingsState(status: SettingsStatus.loading)) {
    _init();
  }

  /// Repository providing access to user profile settings and household
  /// profiles in Firestore.
  final LibraryRepository libraryRepository;

  /// Repository managing authentication session, saved accounts, and logout.
  final AuthRepository authRepository;

  /// Repository managing device push tokens and FCM synchronization.
  final NotificationsRepository notificationsRepository;

  /// Optional repository managing TV/anime show catalog and SQLite cache.
  final ShowsRepository? showsRepository;

  /// The user ID whose settings are managed.
  final String uid;

  /// The user's primary email address for profile creation fallback.
  final String? email;

  /// Optional display name.
  final String? displayName;

  /// Optional photo URL.
  final String? photoUrl;

  /// Whether running against the Firebase emulator suite.
  final bool isEmulatorMode;

  /// Unique client device identifier for push tokens.
  final String deviceId;

  /// Client host platform identifier (`'android'` or `'ios'`).
  final String platform;

  StreamSubscription<UserSettingsProfile?>? _userSettingsSubscription;
  StreamSubscription<List<HouseholdProfile>>? _profilesSubscription;
  StreamSubscription<List<SavedAccount>>? _savedAccountsSubscription;

  void _init() {
    unawaited(_userSettingsSubscription?.cancel());
    unawaited(_profilesSubscription?.cancel());
    unawaited(_savedAccountsSubscription?.cancel());

    _userSettingsSubscription = libraryRepository.watchUserSettings(uid).listen(
      (profile) {
        if (profile == null) {
          unawaited(_ensureProfile());
        } else {
          emit(state.copyWith(status: SettingsStatus.loaded, profile: profile));
        }
      },
      onError: (Object error, StackTrace stackTrace) => emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );

    _profilesSubscription = libraryRepository
        .watchHouseholdProfiles(uid)
        .listen(
          (profiles) => emit(state.copyWith(householdProfiles: profiles)),
          onError: (Object error, StackTrace stackTrace) => emit(
            state.copyWith(
              status: SettingsStatus.failure,
              errorMessage: error.toString(),
            ),
          ),
        );

    _savedAccountsSubscription = authRepository.watchSavedAccounts().listen(
      (accounts) => emit(state.copyWith(savedAccounts: accounts)),
      onError: (Object error, StackTrace stackTrace) => emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: error.toString(),
        ),
      ),
    );
  }

  Future<void> _ensureProfile() async {
    try {
      final candidateEmail = email ?? authRepository.currentUser.email;
      final effectiveEmail =
          (candidateEmail != null && candidateEmail.isNotEmpty)
          ? candidateEmail
          : 'user@frame.local';
      final profile = await libraryRepository.ensureUserAndDefaultProfile(
        uid: uid,
        email: effectiveEmail,
        displayName: displayName ?? authRepository.currentUser.displayName,
        photoUrl: photoUrl ?? authRepository.currentUser.photoUrl,
      );
      emit(state.copyWith(status: SettingsStatus.loaded, profile: profile));
    } on Exception catch (error) {
      emit(
        state.copyWith(
          status: SettingsStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Updates the application display language locale (out of 11 locales).
  Future<void> setUiLocale(String locale) async {
    try {
      await libraryRepository.updateUserSettings(uid: uid, uiLocale: locale);
      emit(state.copyWith(infoMessage: 'settingsSavedMessage'));
    } on Exception catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  /// Updates the preferred metadata/synopsis content locale.
  Future<void> setPreferredContentLocale(String contentLocale) async {
    try {
      await libraryRepository.updateUserSettings(
        uid: uid,
        preferredContentLocale: contentLocale,
      );
      emit(state.copyWith(infoMessage: 'settingsSavedMessage'));
    } on Exception catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  /// Updates the streaming region for TMDB Watch Providers.
  Future<void> setWatchRegion(String region) async {
    try {
      await libraryRepository.updateUserSettings(uid: uid, watchRegion: region);
      emit(state.copyWith(infoMessage: 'settingsSavedMessage'));
    } on Exception catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  /// Toggles push notifications on/off and synchronizes or unregisters the FCM
  /// token.
  Future<void> setNotificationsEnabled({required bool enabled}) async {
    try {
      await libraryRepository.updateUserSettings(
        uid: uid,
        notificationsEnabled: enabled,
      );
      if (enabled) {
        await notificationsRepository.syncDeviceToken(
          uid,
          deviceId,
          platform,
          uiLocale: state.profile?.uiLocale ?? 'en',
          isEmulatorMode: isEmulatorMode,
        );
      } else {
        await notificationsRepository.unregisterDeviceToken(
          uid: uid,
          deviceId: deviceId,
        );
      }
      emit(state.copyWith(infoMessage: 'settingsSavedMessage'));
    } on Exception catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  /// Explicitly synchronizes the FCM device push token with Firestore.
  Future<String?> syncPushTokenNow() async {
    emit(state.copyWith(isSyncingToken: true));
    try {
      final token = await notificationsRepository.syncDeviceToken(
        uid,
        deviceId,
        platform,
        uiLocale: state.profile?.uiLocale ?? 'en',
        isEmulatorMode: isEmulatorMode,
      );
      emit(
        state.copyWith(
          isSyncingToken: false,
          infoMessage: 'settingsTokenSyncedMessage',
        ),
      );
      return token;
    } on Exception catch (error) {
      emit(
        state.copyWith(isSyncingToken: false, errorMessage: error.toString()),
      );
      return null;
    }
  }

  /// Clears local SQLite cache of TV shows and anime.
  Future<void> clearLocalCache() async {
    emit(state.copyWith(isClearingCache: true));
    try {
      await showsRepository?.clearCache();
      emit(
        state.copyWith(
          isClearingCache: false,
          infoMessage: 'settingsCacheClearedMessage',
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(isClearingCache: false, errorMessage: error.toString()),
      );
    }
  }

  /// Sets the active household profile ID.
  Future<void> setActiveProfile(String profileId) async {
    try {
      await libraryRepository.setActiveProfile(uid: uid, profileId: profileId);
      emit(state.copyWith(infoMessage: 'settingsSavedMessage'));
    } on Exception catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  /// Creates a new household profile.
  Future<void> createHouseholdProfile({
    required String name,
    required String avatarColor,
    required String avatarIcon,
    bool isKids = false,
  }) async {
    emit(state.copyWith(isManagingProfile: true));
    try {
      await libraryRepository.createHouseholdProfile(
        uid: uid,
        name: name,
        avatarColor: avatarColor,
        avatarIcon: avatarIcon,
        isKids: isKids,
      );
      emit(
        state.copyWith(
          isManagingProfile: false,
          infoMessage: 'settingsSavedMessage',
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          isManagingProfile: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Updates an existing household profile.
  Future<void> updateHouseholdProfile({
    required String profileId,
    String? name,
    String? avatarColor,
    String? avatarIcon,
    bool? isKids,
  }) async {
    emit(state.copyWith(isManagingProfile: true));
    try {
      await libraryRepository.updateHouseholdProfile(
        uid: uid,
        profileId: profileId,
        name: name,
        avatarColor: avatarColor,
        avatarIcon: avatarIcon,
        isKids: isKids,
      );
      emit(
        state.copyWith(
          isManagingProfile: false,
          infoMessage: 'settingsSavedMessage',
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          isManagingProfile: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Deletes a household profile, ensuring the last profile cannot be deleted.
  Future<void> deleteHouseholdProfile(String profileId) async {
    if (state.householdProfiles.length <= 1) {
      emit(state.copyWith(errorMessage: 'cannotDeleteLastProfile'));
      return;
    }

    emit(state.copyWith(isManagingProfile: true));
    try {
      // If deleting the currently active profile, switch to another first.
      if (state.profile?.activeProfileId == profileId) {
        final other = state.householdProfiles.firstWhere(
          (p) => p.profileId != profileId,
        );
        await libraryRepository.setActiveProfile(
          uid: uid,
          profileId: other.profileId,
        );
      }
      await libraryRepository.deleteHouseholdProfile(
        uid: uid,
        profileId: profileId,
      );
      emit(
        state.copyWith(
          isManagingProfile: false,
          infoMessage: 'settingsSavedMessage',
        ),
      );
    } on Exception catch (error) {
      emit(
        state.copyWith(
          isManagingProfile: false,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  /// Removes a saved account from the local device cache.
  Future<void> removeSavedAccount(String targetUid) async {
    try {
      await authRepository.removeSavedAccount(targetUid);
    } on Exception catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
    }
  }

  /// Signs out of the current Firebase Authentication session.
  Future<void> signOut() async {
    emit(state.copyWith(isSigningOut: true));
    try {
      await authRepository.signOut();
      emit(state.copyWith(isSigningOut: false));
    } on Exception catch (error) {
      emit(state.copyWith(isSigningOut: false, errorMessage: error.toString()));
    }
  }

  /// Clears transient info messages.
  void clearInfoMessage() => emit(state.copyWith(clearInfoMessage: true));

  /// Clears transient error messages.
  void clearErrorMessage() => emit(state.copyWith(clearErrorMessage: true));

  @override
  Future<void> close() async {
    await _userSettingsSubscription?.cancel();
    await _profilesSubscription?.cancel();
    await _savedAccountsSubscription?.cancel();
    await super.close();
  }
}

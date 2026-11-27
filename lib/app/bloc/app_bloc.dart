import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:frame/app/bloc/app_event.dart';
import 'package:frame/app/bloc/app_state.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:library_repository/library_repository.dart';
import 'package:notifications_repository/notifications_repository.dart';

/// {@template app_bloc}
/// Global application BLoC managing authentication session lifecycle,
/// user settings & household profiles synchronization, active household
/// profile selection, and push notification device token registration.
/// {@endtemplate}
class AppBloc extends Bloc<AppEvent, AppState> {
  /// {@macro app_bloc}
  new({
    required this.authRepository,
    required this.libraryRepository,
    required this.notificationsRepository,
    this.isEmulatorMode = false,
    this.deviceId = 'pixel9-dev',
    this.platform = 'android',
  }) : super(AppState(user: authRepository.currentUser)) {
    on<AppUserSubscriptionRequested>(_onUserSubscriptionRequested);
    on<AppUserChanged>(_onUserChanged);
    on<AppSettingsChanged>(_onSettingsChanged);
    on<AppHouseholdProfilesChanged>(_onHouseholdProfilesChanged);
    on<AppProfileSelected>(_onProfileSelected);
    on<AppLogoutRequested>(_onLogoutRequested);

    _userSubscription = authRepository.user.listen((user) {
      add(AppUserChanged(user));
    });
  }

  /// The repository managing user authentication state.
  final AuthRepository authRepository;

  /// The repository managing Cloud Firestore user library, profiles, and
  /// watch history.
  final LibraryRepository libraryRepository;

  /// The repository managing push notification device tokens.
  final NotificationsRepository notificationsRepository;

  /// Whether operating against Firebase emulators.
  final bool isEmulatorMode;

  /// The device ID for push token sync.
  final String deviceId;

  /// The client platform identifier (`'android'` or `'ios'`).
  final String platform;

  StreamSubscription<AppUser>? _userSubscription;
  StreamSubscription<UserSettingsProfile?>? _settingsSubscription;
  StreamSubscription<List<HouseholdProfile>>? _profilesSubscription;

  static final Set<String> _supportedLocaleCodes = {
    for (final locale in kFrameSupportedLocales) locale.languageCode,
  };

  static String _normalizeUiLocale(String rawLocale) {
    final trimmed = rawLocale.trim();
    if (trimmed.isEmpty) return 'en';
    if (_supportedLocaleCodes.contains(trimmed)) return trimmed;
    final primaryCode = trimmed.split(RegExp('[-_]')).first.toLowerCase();
    return _supportedLocaleCodes.contains(primaryCode) ? primaryCode : 'en';
  }

  static String _resolveActiveProfileId({
    required String preferredId,
    required List<HouseholdProfile> profiles,
  }) {
    final candidate = preferredId.isNotEmpty ? preferredId : 'default';
    if (profiles.isEmpty) {
      return candidate;
    }
    for (final profile in profiles) {
      if (profile.profileId == candidate) {
        return candidate;
      }
    }
    return profiles.first.profileId;
  }

  Future<void> _onUserSubscriptionRequested(
    AppUserSubscriptionRequested event,
    Emitter<AppState> emit,
  ) async {
    final currentUser = authRepository.currentUser;
    if (currentUser.isNotEmpty) {
      add(AppUserChanged(currentUser));
    }
  }

  Future<void> _onUserChanged(
    AppUserChanged event,
    Emitter<AppState> emit,
  ) async {
    final user = event.user;
    if (user.isEmpty) {
      await _settingsSubscription?.cancel();
      _settingsSubscription = null;
      await _profilesSubscription?.cancel();
      _profilesSubscription = null;
      emit(const AppState());
      return;
    }

    // Emit authenticated user immediately.
    emit(state.copyWith(user: user));

    // Best-effort user profile and default household profile initialization.
    try {
      final profile = await libraryRepository.ensureUserAndDefaultProfile(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        photoUrl: user.photoUrl,
      );
      final normalizedLocale = _normalizeUiLocale(profile.uiLocale);
      final resolvedProfileId = _resolveActiveProfileId(
        preferredId: profile.activeProfileId,
        profiles: state.householdProfiles,
      );
      emit(
        state.copyWith(
          uiLocale: normalizedLocale,
          preferredContentLocale: profile.preferredContentLocale,
          watchRegion: profile.watchRegion,
          notificationsEnabled: profile.notificationsEnabled,
          activeProfileId: resolvedProfileId,
          settings: profile,
        ),
      );
    } on Object catch (_) {
      // Graceful fallback if Firestore is momentarily unavailable.
    }

    // Subscribe to live Firestore user settings changes.
    await _settingsSubscription?.cancel();
    _settingsSubscription = libraryRepository
        .watchUserSettings(user.uid)
        .listen(
          (settings) => add(AppSettingsChanged(settings)),
          onError: (Object _) {},
        );

    // Subscribe to live Firestore household profiles changes.
    await _profilesSubscription?.cancel();
    _profilesSubscription = libraryRepository
        .watchHouseholdProfiles(user.uid)
        .listen(
          (profiles) => add(AppHouseholdProfilesChanged(profiles)),
          onError: (Object _) {},
        );

    // Best-effort push notification device token sync (non-blocking).
    unawaited(_syncDeviceTokenSafely(user.uid, uiLocale: state.uiLocale));
  }

  Future<void> _syncDeviceTokenSafely(
    String uid, {
    required String uiLocale,
  }) async {
    try {
      await notificationsRepository.syncDeviceToken(
        uid,
        deviceId,
        platform,
        uiLocale: uiLocale,
        isEmulatorMode: isEmulatorMode,
      );
    } on Object catch (_) {
      // Graceful fallback for missing Play Services / FIS in emulator.
    }
  }

  void _onSettingsChanged(AppSettingsChanged event, Emitter<AppState> emit) {
    final settings = event.settings;
    if (settings != null) {
      final normalizedLocale = _normalizeUiLocale(settings.uiLocale);
      final resolvedProfileId = _resolveActiveProfileId(
        preferredId: settings.activeProfileId,
        profiles: state.householdProfiles,
      );
      emit(
        state.copyWith(
          uiLocale: normalizedLocale,
          preferredContentLocale: settings.preferredContentLocale,
          watchRegion: settings.watchRegion,
          notificationsEnabled: settings.notificationsEnabled,
          activeProfileId: resolvedProfileId,
          settings: settings,
        ),
      );
    }
  }

  void _onHouseholdProfilesChanged(
    AppHouseholdProfilesChanged event,
    Emitter<AppState> emit,
  ) {
    final profiles = event.profiles;
    final preferredId =
        state.settings?.activeProfileId ?? state.activeProfileId;
    final resolvedProfileId = _resolveActiveProfileId(
      preferredId: preferredId,
      profiles: profiles,
    );
    emit(
      state.copyWith(
        householdProfiles: profiles,
        activeProfileId: resolvedProfileId,
      ),
    );
  }

  Future<void> _onProfileSelected(
    AppProfileSelected event,
    Emitter<AppState> emit,
  ) async {
    final targetId = event.profileId.trim();
    if (targetId.isEmpty) return;

    emit(
      state.copyWith(
        activeProfileId: targetId,
        settings: state.settings?.copyWith(activeProfileId: targetId),
      ),
    );

    if (state.user.isNotEmpty) {
      try {
        await libraryRepository.setActiveProfile(
          uid: state.user.uid,
          profileId: targetId,
        );
      } on Object catch (_) {
        // Best-effort persistence when offline.
      }
    }
  }

  Future<void> _onLogoutRequested(
    AppLogoutRequested event,
    Emitter<AppState> emit,
  ) async {
    try {
      await authRepository.logOut();
    } on Object catch (_) {
      // Best-effort logout.
    }
  }

  @override
  Future<void> close() {
    unawaited(_userSubscription?.cancel());
    unawaited(_settingsSubscription?.cancel());
    unawaited(_profilesSubscription?.cancel());
    return super.close();
  }
}

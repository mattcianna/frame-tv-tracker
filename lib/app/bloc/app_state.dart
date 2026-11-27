import 'package:auth_repository/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

/// {@template app_state}
/// Represents the global application state for authentication, active household
/// profile, and localization preferences.
/// {@endtemplate}
class AppState extends Equatable {
  /// {@macro app_state}
  const new({
    this.user = AppUser.empty,
    this.uiLocale = 'en',
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
    this.notificationsEnabled = true,
    this.activeProfileId = 'default',
    this.householdProfiles = const [],
    this.settings,
  });

  /// The currently authenticated [AppUser], or [AppUser.empty] if none.
  final AppUser user;

  /// Active UI localization code (one of the 11 canonical locales).
  final String uiLocale;

  /// Preferred metadata/synopsis content locale (e.g. `'en-US'`, `'it-IT'`).
  final String preferredContentLocale;

  /// 2-letter ISO region code for watch providers (e.g. `'US'`, `'IT'`).
  final String watchRegion;

  /// Whether push notifications are enabled for the current user.
  final bool notificationsEnabled;

  /// Currently selected household profile ID (defaults to `'default'`).
  final String activeProfileId;

  /// Household profiles belonging to the authenticated user.
  final List<HouseholdProfile> householdProfiles;

  /// The current user settings profile from Firestore, if available.
  final UserSettingsProfile? settings;

  /// Whether a user is currently authenticated.
  bool get isAuthenticated => user.isNotEmpty;

  /// Resolves the active [HouseholdProfile] matching [activeProfileId],
  /// falling back to the first profile in [householdProfiles] if available.
  HouseholdProfile? get activeProfile {
    for (final profile in householdProfiles) {
      if (profile.profileId == activeProfileId) {
        return profile;
      }
    }
    if (householdProfiles.isNotEmpty) {
      return householdProfiles.first;
    }
    return null;
  }

  /// Creates a copy of this [AppState] with the specified fields replaced.
  AppState copyWith({
    AppUser? user,
    String? uiLocale,
    String? preferredContentLocale,
    String? watchRegion,
    bool? notificationsEnabled,
    String? activeProfileId,
    List<HouseholdProfile>? householdProfiles,
    UserSettingsProfile? settings,
  }) {
    return AppState(
      user: user ?? this.user,
      uiLocale: uiLocale ?? this.uiLocale,
      preferredContentLocale:
          preferredContentLocale ?? this.preferredContentLocale,
      watchRegion: watchRegion ?? this.watchRegion,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      activeProfileId: activeProfileId ?? this.activeProfileId,
      householdProfiles: householdProfiles ?? this.householdProfiles,
      settings: settings ?? this.settings,
    );
  }

  @override
  List<Object?> get props => [
    user,
    uiLocale,
    preferredContentLocale,
    watchRegion,
    notificationsEnabled,
    activeProfileId,
    householdProfiles,
    settings,
  ];
}

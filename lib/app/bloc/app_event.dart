import 'package:auth_repository/auth_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:library_repository/library_repository.dart';

/// {@template app_event}
/// Base class for all global application events.
/// {@endtemplate}
sealed class AppEvent extends Equatable {
  /// {@macro app_event}
  const new();

  @override
  List<Object?> get props => [];
}

/// {@template app_user_subscription_requested}
/// Event triggered to initialize subscription to authentication changes.
/// {@endtemplate}
final class AppUserSubscriptionRequested extends AppEvent {
  /// {@macro app_user_subscription_requested}
  const new();
}

/// {@template app_user_changed}
/// Event triggered when the authenticated [AppUser] changes.
/// {@endtemplate}
final class AppUserChanged extends AppEvent {
  /// {@macro app_user_changed}
  const new(this.user);

  /// The updated user entity.
  final AppUser user;

  @override
  List<Object?> get props => [user];
}

/// {@template app_settings_changed}
/// Event triggered when the user's Firestore [UserSettingsProfile] updates.
/// {@endtemplate}
final class AppSettingsChanged extends AppEvent {
  /// {@macro app_settings_changed}
  const new(this.settings);

  /// The updated user settings profile, or `null` if not found.
  final UserSettingsProfile? settings;

  @override
  List<Object?> get props => [settings];
}

/// {@template app_household_profiles_changed}
/// Event triggered when the user's household profiles list updates in
/// Firestore.
/// {@endtemplate}
final class AppHouseholdProfilesChanged extends AppEvent {
  /// {@macro app_household_profiles_changed}
  const new(this.profiles);

  /// The updated list of household profiles for the authenticated user.
  final List<HouseholdProfile> profiles;

  @override
  List<Object?> get props => [profiles];
}

/// {@template app_profile_selected}
/// Event triggered when the user switches the active household profile.
/// {@endtemplate}
final class AppProfileSelected extends AppEvent {
  /// {@macro app_profile_selected}
  const new(this.profileId);

  /// The newly selected household profile ID.
  final String profileId;

  @override
  List<Object?> get props => [profileId];
}

/// {@template app_logout_requested}
/// Event triggered when the user requests to sign out.
/// {@endtemplate}
final class AppLogoutRequested extends AppEvent {
  /// {@macro app_logout_requested}
  const new();
}

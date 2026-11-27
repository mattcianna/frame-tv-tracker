import 'package:equatable/equatable.dart';
import 'package:firestore_library_client/firestore_library_client.dart';

/// {@template user_settings_profile}
/// Domain representation of a user's account settings and preferences.
/// {@endtemplate}
class UserSettingsProfile extends Equatable {
  /// {@macro user_settings_profile}
  const new({
    required this.uid,
    required this.email,
    required this.createdAt,
    required this.updatedAt,
    this.displayName,
    this.photoUrl,
    this.uiLocale = 'en',
    this.preferredContentLocale = 'en-US',
    this.watchRegion = 'US',
    this.notificationsEnabled = true,
    this.activeProfileId = 'default',
  });

  /// Factory constructor to map from a data layer [UserProfileRecord].
  factory fromRecord(UserProfileRecord record) {
    return UserSettingsProfile(
      uid: record.uid,
      email: record.email,
      displayName: record.displayName,
      photoUrl: record.photoUrl,
      uiLocale: record.uiLocale,
      preferredContentLocale: record.preferredContentLocale,
      watchRegion: record.watchRegion,
      notificationsEnabled: record.notificationsEnabled,
      activeProfileId: record.activeProfileId,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
    );
  }

  /// Immutable Firebase Auth UID matching the document ID.
  final String uid;

  /// User account primary email address.
  final String email;

  /// Optional human-readable display name.
  final String? displayName;

  /// Optional profile avatar URL.
  final String? photoUrl;

  /// UI localization code (one of 11 supported locales).
  final String uiLocale;

  /// Preferred content localization code (e.g. `'en-US'`).
  final String preferredContentLocale;

  /// 2-letter ISO country code for watch providers (e.g. `'US'`, `'IT'`).
  final String watchRegion;

  /// Whether push notifications are enabled for episode releases.
  final bool notificationsEnabled;

  /// ID of the currently selected household profile.
  final String activeProfileId;

  /// Creation timestamp (immutable).
  final DateTime createdAt;

  /// Last modification timestamp.
  final DateTime updatedAt;

  /// Converts this domain model into a [UserProfileRecord].
  UserProfileRecord toRecord() {
    return UserProfileRecord(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      uiLocale: uiLocale,
      preferredContentLocale: preferredContentLocale,
      watchRegion: watchRegion,
      notificationsEnabled: notificationsEnabled,
      activeProfileId: activeProfileId,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Copies this [UserSettingsProfile] with optional updated fields.
  UserSettingsProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    String? uiLocale,
    String? preferredContentLocale,
    String? watchRegion,
    bool? notificationsEnabled,
    String? activeProfileId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserSettingsProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      uiLocale: uiLocale ?? this.uiLocale,
      preferredContentLocale:
          preferredContentLocale ?? this.preferredContentLocale,
      watchRegion: watchRegion ?? this.watchRegion,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      activeProfileId: activeProfileId ?? this.activeProfileId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    uid,
    email,
    displayName,
    photoUrl,
    uiLocale,
    preferredContentLocale,
    watchRegion,
    notificationsEnabled,
    activeProfileId,
    createdAt,
    updatedAt,
  ];
}

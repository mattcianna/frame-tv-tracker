import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// {@template user_profile_record}
/// User account document representing `users/{uid}` in Cloud Firestore.
/// {@endtemplate}
class UserProfileRecord extends Equatable {
  /// {@macro user_profile_record}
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

  /// Creates a [UserProfileRecord] from a Firestore [DocumentSnapshot].
  factory fromDocument(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return UserProfileRecord.fromMap(data, uid: snapshot.id);
  }

  /// Deserializes a [UserProfileRecord] from a raw map.
  factory fromMap(Map<String, dynamic> map, {String? uid}) {
    DateTime parseDateTime(dynamic value) {
      if (value is Timestamp) return value.toDate();
      if (value is DateTime) return value;
      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }
      if (value is int) {
        return DateTime.fromMillisecondsSinceEpoch(value);
      }
      return DateTime.now();
    }

    return UserProfileRecord(
      uid: (map['uid'] as String?) ?? uid ?? '',
      email: (map['email'] as String?) ?? '',
      displayName: map['displayName'] as String?,
      photoUrl: map['photoUrl'] as String?,
      uiLocale: (map['uiLocale'] as String?) ?? 'en',
      preferredContentLocale:
          (map['preferredContentLocale'] as String?) ?? 'en-US',
      watchRegion: (map['watchRegion'] as String?) ?? 'US',
      notificationsEnabled: (map['notificationsEnabled'] as bool?) ?? true,
      activeProfileId: (map['activeProfileId'] as String?) ?? 'default',
      createdAt: parseDateTime(map['createdAt']),
      updatedAt: parseDateTime(map['updatedAt']),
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

  /// Serializes this record into a Firestore document map.
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'uiLocale': uiLocale,
      'preferredContentLocale': preferredContentLocale,
      'watchRegion': watchRegion,
      'notificationsEnabled': notificationsEnabled,
      'activeProfileId': activeProfileId,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Copies this record with modified fields.
  UserProfileRecord copyWith({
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
    return UserProfileRecord(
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

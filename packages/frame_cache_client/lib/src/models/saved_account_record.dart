import 'package:meta/meta.dart';

/// Represents a locally saved account for the Multi-Account Switcher.
@immutable
class SavedAccountRecord {
  /// Creates a [SavedAccountRecord].
  const new({
    required this.uid,
    required this.email,
    required this.providerId,
    required this.lastSignedInAt,
    this.displayName,
    this.photoUrl,
  });

  /// Creates a [SavedAccountRecord] from a JSON-compatible map.
  factory fromJson(Map<String, dynamic> json) {
    return SavedAccountRecord(
      uid: json['uid'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      providerId: json['providerId'] as String,
      lastSignedInAt: DateTime.parse(json['lastSignedInAt'] as String),
    );
  }

  /// The unique Firebase Auth user identifier.
  final String uid;

  /// The user's email address.
  final String email;

  /// The user's display name, if available.
  final String? displayName;

  /// The URL to the user's avatar image, if available.
  final String? photoUrl;

  /// The authentication provider ID (e.g. `'password'`, `'google.com'`).
  final String providerId;

  /// The timestamp when the user last signed into this account on this device.
  final DateTime lastSignedInAt;

  /// Converts this record to a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'providerId': providerId,
      'lastSignedInAt': lastSignedInAt.toIso8601String(),
    };
  }

  /// Creates a copy of this record with optional updated fields.
  SavedAccountRecord copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    String? providerId,
    DateTime? lastSignedInAt,
  }) {
    return SavedAccountRecord(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      providerId: providerId ?? this.providerId,
      lastSignedInAt: lastSignedInAt ?? this.lastSignedInAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SavedAccountRecord &&
        other.uid == uid &&
        other.email == email &&
        other.displayName == displayName &&
        other.photoUrl == photoUrl &&
        other.providerId == providerId &&
        other.lastSignedInAt == lastSignedInAt;
  }

  @override
  int get hashCode => Object.hash(
    uid,
    email,
    displayName,
    photoUrl,
    providerId,
    lastSignedInAt,
  );

  @override
  String toString() =>
      'SavedAccountRecord(uid: $uid, email: $email, displayName: $displayName, '
      'photoUrl: $photoUrl, providerId: $providerId, '
      'lastSignedInAt: $lastSignedInAt)';
}

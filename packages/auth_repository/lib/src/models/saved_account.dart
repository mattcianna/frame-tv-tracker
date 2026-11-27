import 'package:equatable/equatable.dart';
import 'package:frame_cache_client/frame_cache_client.dart';

/// {@template saved_account}
/// Domain representation of a locally saved account for multi-account
/// switching.
/// {@endtemplate}
class SavedAccount extends Equatable {
  /// {@macro saved_account}
  const new({
    required this.uid,
    required this.email,
    required this.providerId,
    required this.lastSignedInAt,
    this.displayName,
    this.photoUrl,
  });

  /// Factory constructor to map from a data layer [SavedAccountRecord].
  factory fromRecord(SavedAccountRecord record) {
    return SavedAccount(
      uid: record.uid,
      email: record.email,
      displayName: record.displayName,
      photoUrl: record.photoUrl,
      providerId: record.providerId,
      lastSignedInAt: record.lastSignedInAt,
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

  /// Converts this domain account into a [SavedAccountRecord].
  SavedAccountRecord toRecord() {
    return SavedAccountRecord(
      uid: uid,
      email: email,
      displayName: displayName,
      photoUrl: photoUrl,
      providerId: providerId,
      lastSignedInAt: lastSignedInAt,
    );
  }

  /// Creates a copy of this [SavedAccount] with optional updated fields.
  SavedAccount copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    String? providerId,
    DateTime? lastSignedInAt,
  }) {
    return SavedAccount(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      providerId: providerId ?? this.providerId,
      lastSignedInAt: lastSignedInAt ?? this.lastSignedInAt,
    );
  }

  @override
  List<Object?> get props => [
    uid,
    email,
    displayName,
    photoUrl,
    providerId,
    lastSignedInAt,
  ];
}

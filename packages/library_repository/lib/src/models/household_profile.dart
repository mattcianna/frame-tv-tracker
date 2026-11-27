import 'package:equatable/equatable.dart';
import 'package:firestore_library_client/firestore_library_client.dart';

/// {@template household_profile}
/// Domain representation of a household member profile.
/// {@endtemplate}
class HouseholdProfile extends Equatable {
  /// {@macro household_profile}
  const new({
    required this.profileId,
    required this.uid,
    required this.name,
    required this.avatarColor,
    required this.avatarIcon,
    required this.createdAt,
    required this.updatedAt,
    this.isKids = false,
  });

  /// Factory constructor to map from a data layer [HouseholdProfileRecord].
  factory fromRecord(HouseholdProfileRecord record) {
    return HouseholdProfile(
      profileId: record.profileId,
      uid: record.uid,
      name: record.name,
      avatarColor: record.avatarColor,
      avatarIcon: record.avatarIcon,
      isKids: record.isKids,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
    );
  }

  /// Profile identifier matching the Firestore document ID.
  final String profileId;

  /// Parent user's Firebase Auth UID.
  final String uid;

  /// Profile display name.
  final String name;

  /// Hex color code for profile avatar (e.g. `'#B45309'`).
  final String avatarColor;

  /// Icon identifier for profile avatar (e.g. `'movie'`, `'tv'`, `'anime'`).
  final String avatarIcon;

  /// Whether this is a restricted kids profile.
  final bool isKids;

  /// Profile creation timestamp (immutable).
  final DateTime createdAt;

  /// Last modification timestamp.
  final DateTime updatedAt;

  /// Converts this domain profile into a [HouseholdProfileRecord].
  HouseholdProfileRecord toRecord() {
    return HouseholdProfileRecord(
      profileId: profileId,
      uid: uid,
      name: name,
      avatarColor: avatarColor,
      avatarIcon: avatarIcon,
      isKids: isKids,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Copies this [HouseholdProfile] with optional updated fields.
  HouseholdProfile copyWith({
    String? profileId,
    String? uid,
    String? name,
    String? avatarColor,
    String? avatarIcon,
    bool? isKids,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HouseholdProfile(
      profileId: profileId ?? this.profileId,
      uid: uid ?? this.uid,
      name: name ?? this.name,
      avatarColor: avatarColor ?? this.avatarColor,
      avatarIcon: avatarIcon ?? this.avatarIcon,
      isKids: isKids ?? this.isKids,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
    profileId,
    uid,
    name,
    avatarColor,
    avatarIcon,
    isKids,
    createdAt,
    updatedAt,
  ];
}

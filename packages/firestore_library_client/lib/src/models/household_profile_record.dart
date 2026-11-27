import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

/// {@template household_profile_record}
/// Household member profile document representing
/// `users/{uid}/profiles/{profileId}`.
/// {@endtemplate}
class HouseholdProfileRecord extends Equatable {
  /// {@macro household_profile_record}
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

  /// Creates a [HouseholdProfileRecord] from a Firestore [DocumentSnapshot].
  factory fromDocument(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    final data = snapshot.data() ?? <String, dynamic>{};
    return HouseholdProfileRecord.fromMap(data, profileId: snapshot.id);
  }

  /// Deserializes a [HouseholdProfileRecord] from a raw map.
  factory fromMap(Map<String, dynamic> map, {String? profileId, String? uid}) {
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

    return HouseholdProfileRecord(
      profileId: (map['profileId'] as String?) ?? profileId ?? '',
      uid: (map['uid'] as String?) ?? uid ?? '',
      name: (map['name'] as String?) ?? '',
      avatarColor: (map['avatarColor'] as String?) ?? '#B45309',
      avatarIcon: (map['avatarIcon'] as String?) ?? 'movie',
      isKids: (map['isKids'] as bool?) ?? false,
      createdAt: parseDateTime(map['createdAt']),
      updatedAt: parseDateTime(map['updatedAt']),
    );
  }

  /// Profile identifier matching the document ID.
  final String profileId;

  /// Parent user's Firebase Auth UID.
  final String uid;

  /// Profile display name (1..40 chars).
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

  /// Serializes this record into a Firestore document map.
  Map<String, dynamic> toMap() {
    return {
      'profileId': profileId,
      'uid': uid,
      'name': name,
      'avatarColor': avatarColor,
      'avatarIcon': avatarIcon,
      'isKids': isKids,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Copies this record with modified fields.
  HouseholdProfileRecord copyWith({
    String? profileId,
    String? uid,
    String? name,
    String? avatarColor,
    String? avatarIcon,
    bool? isKids,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HouseholdProfileRecord(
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

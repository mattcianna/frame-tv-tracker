import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';

void main() {
  group('HouseholdProfile', () {
    final now = DateTime.utc(2026, 11, 25, 12);
    final profile = HouseholdProfile(
      profileId: 'prof-1',
      uid: 'uid-1',
      name: 'Matteo',
      avatarColor: '#B45309',
      avatarIcon: 'movie',
      isKids: true,
      createdAt: now,
      updatedAt: now,
    );

    test('supports value equality', () {
      final profile2 = HouseholdProfile(
        profileId: 'prof-1',
        uid: 'uid-1',
        name: 'Matteo',
        avatarColor: '#B45309',
        avatarIcon: 'movie',
        isKids: true,
        createdAt: now,
        updatedAt: now,
      );
      expect(profile, equals(profile2));
    });

    test('fromRecord and toRecord round-trip', () {
      final record = profile.toRecord();
      expect(record.profileId, equals('prof-1'));
      expect(record.uid, equals('uid-1'));
      expect(record.name, equals('Matteo'));
      expect(record.isKids, isTrue);

      final converted = HouseholdProfile.fromRecord(record);
      expect(converted, equals(profile));
    });

    test('copyWith updates properly', () {
      final updated = profile.copyWith(name: 'Partner', isKids: false);
      expect(updated.name, equals('Partner'));
      expect(updated.isKids, isFalse);
      expect(updated.profileId, equals(profile.profileId));
    });
  });
}

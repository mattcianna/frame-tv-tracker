import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('HouseholdProfileRecord', () {
    final now = DateTime(2026, 11, 25, 12);

    test('supports value equality', () {
      final record = HouseholdProfileRecord(
        profileId: 'default',
        uid: 'user-001',
        name: 'Matteo',
        avatarColor: '#B45309',
        avatarIcon: 'movie',
        createdAt: now,
        updatedAt: now,
      );
      final copy = record.copyWith();
      expect(record, equals(copy));
    });

    test('props contains all fields', () {
      final record = HouseholdProfileRecord(
        profileId: 'default',
        uid: 'user-001',
        name: 'Matteo',
        avatarColor: '#B45309',
        avatarIcon: 'movie',
        isKids: true,
        createdAt: now,
        updatedAt: now,
      );
      expect(
        record.props,
        equals([
          'default',
          'user-001',
          'Matteo',
          '#B45309',
          'movie',
          true,
          now,
          now,
        ]),
      );
    });

    test('toMap and fromMap serialize and deserialize accurately', () {
      final record = HouseholdProfileRecord(
        profileId: 'kids-01',
        uid: 'user-001',
        name: 'Junior',
        avatarColor: '#0F766E',
        avatarIcon: 'star',
        isKids: true,
        createdAt: now,
        updatedAt: now,
      );

      final map = record.toMap();
      expect(map['profileId'], equals('kids-01'));
      expect(map['uid'], equals('user-001'));
      expect(map['name'], equals('Junior'));
      expect(map['avatarColor'], equals('#0F766E'));
      expect(map['avatarIcon'], equals('star'));
      expect(map['isKids'], isTrue);
      expect(map['createdAt'], isA<Timestamp>());
      expect(map['updatedAt'], isA<Timestamp>());

      final restored = HouseholdProfileRecord.fromMap(
        map,
        profileId: 'kids-01',
      );
      expect(restored.profileId, equals('kids-01'));
      expect(restored.uid, equals('user-001'));
      expect(restored.name, equals('Junior'));
      expect(restored.avatarColor, equals('#0F766E'));
      expect(restored.avatarIcon, equals('star'));
      expect(restored.isKids, isTrue);
    });

    test('copyWith updates specified fields', () {
      final record = HouseholdProfileRecord(
        profileId: 'default',
        uid: 'user-001',
        name: 'Matteo',
        avatarColor: '#B45309',
        avatarIcon: 'movie',
        createdAt: now,
        updatedAt: now,
      );

      final updated = record.copyWith(
        name: 'Matteo C.',
        avatarColor: '#FBBF24',
      );

      expect(updated.name, equals('Matteo C.'));
      expect(updated.avatarColor, equals('#FBBF24'));
      expect(updated.profileId, equals(record.profileId));
    });
  });
}

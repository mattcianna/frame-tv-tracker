import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserProfileRecord', () {
    final now = DateTime(2026, 11, 25, 12);
    final record = UserProfileRecord(
      uid: 'user-001',
      email: 'user@example.com',
      displayName: 'Matteo',
      photoUrl: 'https://example.com/avatar.png',
      uiLocale: 'it',
      preferredContentLocale: 'it-IT',
      watchRegion: 'IT',
      activeProfileId: 'profile-main',
      createdAt: now,
      updatedAt: now,
    );

    test('supports value equality', () {
      final copy = record.copyWith();
      expect(record, equals(copy));
    });

    test('props contains all fields', () {
      expect(
        record.props,
        equals([
          'user-001',
          'user@example.com',
          'Matteo',
          'https://example.com/avatar.png',
          'it',
          'it-IT',
          'IT',
          true,
          'profile-main',
          now,
          now,
        ]),
      );
    });

    test('toMap and fromMap serialize and deserialize accurately', () {
      final map = record.toMap();
      expect(map['uid'], equals('user-001'));
      expect(map['email'], equals('user@example.com'));
      expect(map['displayName'], equals('Matteo'));
      expect(map['photoUrl'], equals('https://example.com/avatar.png'));
      expect(map['uiLocale'], equals('it'));
      expect(map['preferredContentLocale'], equals('it-IT'));
      expect(map['watchRegion'], equals('IT'));
      expect(map['notificationsEnabled'], isTrue);
      expect(map['activeProfileId'], equals('profile-main'));
      expect(map['createdAt'], isA<Timestamp>());
      expect(map['updatedAt'], isA<Timestamp>());

      final restored = UserProfileRecord.fromMap(map, uid: 'user-001');
      expect(restored.uid, equals('user-001'));
      expect(restored.email, equals('user@example.com'));
      expect(restored.uiLocale, equals('it'));
      expect(restored.preferredContentLocale, equals('it-IT'));
      expect(restored.watchRegion, equals('IT'));
      expect(restored.notificationsEnabled, isTrue);
      expect(restored.activeProfileId, equals('profile-main'));
    });

    test('fromMap handles null and missing optional fields gracefully', () {
      final partial = UserProfileRecord.fromMap(const {
        'email': 'fallback@test.com',
      }, uid: 'fallback-uid');

      expect(partial.uid, equals('fallback-uid'));
      expect(partial.email, equals('fallback@test.com'));
      expect(partial.displayName, isNull);
      expect(partial.photoUrl, isNull);
      expect(partial.uiLocale, equals('en'));
      expect(partial.preferredContentLocale, equals('en-US'));
      expect(partial.watchRegion, equals('US'));
      expect(partial.notificationsEnabled, isTrue);
      expect(partial.activeProfileId, equals('default'));
      expect(partial.createdAt, isA<DateTime>());
      expect(partial.updatedAt, isA<DateTime>());
    });

    test('copyWith updates specified fields', () {
      final updated = record.copyWith(
        displayName: 'Updated Name',
        notificationsEnabled: false,
        activeProfileId: 'profile-2',
      );

      expect(updated.displayName, equals('Updated Name'));
      expect(updated.notificationsEnabled, isFalse);
      expect(updated.activeProfileId, equals('profile-2'));
      expect(updated.uid, equals(record.uid));
    });
  });
}

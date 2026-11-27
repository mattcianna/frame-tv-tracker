import 'package:auth_repository/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_cache_client/frame_cache_client.dart';

void main() {
  group('SavedAccount', () {
    final now = DateTime.utc(2026, 11, 25, 12);
    final account = SavedAccount(
      uid: 'uid-1',
      email: 'test@tvtracker.local',
      displayName: 'Test User',
      photoUrl: 'https://example.com/avatar.png',
      providerId: 'password',
      lastSignedInAt: now,
    );

    test('supports value equality', () {
      final account2 = SavedAccount(
        uid: 'uid-1',
        email: 'test@tvtracker.local',
        displayName: 'Test User',
        photoUrl: 'https://example.com/avatar.png',
        providerId: 'password',
        lastSignedInAt: now,
      );
      expect(account, equals(account2));
    });

    test('fromRecord and toRecord convert round-trip', () {
      final record = account.toRecord();
      expect(record, isA<SavedAccountRecord>());
      expect(record.uid, equals('uid-1'));
      expect(record.email, equals('test@tvtracker.local'));
      expect(record.displayName, equals('Test User'));
      expect(record.photoUrl, equals('https://example.com/avatar.png'));
      expect(record.providerId, equals('password'));
      expect(record.lastSignedInAt, equals(now));

      final converted = SavedAccount.fromRecord(record);
      expect(converted, equals(account));
    });

    test('copyWith copies properly', () {
      final updated = account.copyWith(displayName: 'New Name');
      expect(updated.displayName, equals('New Name'));
      expect(updated.email, equals(account.email));
    });
  });
}

import 'package:auth_repository/auth_repository.dart';
import 'package:firebase_auth_client/firebase_auth_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppUser', () {
    const user1 = AppUser(
      uid: 'uid-1',
      email: 'test@tvtracker.local',
      displayName: 'Test User',
      photoUrl: 'https://example.com/avatar.png',
    );

    test('supports value equality', () {
      const user2 = AppUser(
        uid: 'uid-1',
        email: 'test@tvtracker.local',
        displayName: 'Test User',
        photoUrl: 'https://example.com/avatar.png',
      );
      expect(user1, equals(user2));
    });

    test('empty user has expected properties', () {
      expect(AppUser.empty.uid, isEmpty);
      expect(AppUser.empty.isEmpty, isTrue);
      expect(AppUser.empty.isNotEmpty, isFalse);
    });

    test('non-empty user has expected flags', () {
      expect(user1.isEmpty, isFalse);
      expect(user1.isNotEmpty, isTrue);
    });

    test('fromAuthClientUser creates empty when clientUser is empty', () {
      expect(
        AppUser.fromAuthClientUser(AuthClientUser.empty),
        equals(AppUser.empty),
      );
    });

    test('fromAuthClientUser creates populated AppUser', () {
      const clientUser = AuthClientUser(
        uid: 'uid-1',
        email: 'test@tvtracker.local',
        displayName: 'Test User',
        photoUrl: 'https://example.com/avatar.png',
        providerId: 'google.com',
      );

      final user = AppUser.fromAuthClientUser(clientUser);
      expect(user.uid, equals('uid-1'));
      expect(user.email, equals('test@tvtracker.local'));
      expect(user.displayName, equals('Test User'));
      expect(user.photoUrl, equals('https://example.com/avatar.png'));
      expect(user.providerId, equals('google.com'));
    });

    test('copyWith updates properties properly', () {
      final updated = user1.copyWith(
        displayName: 'Updated Name',
        providerId: 'google.com',
      );
      expect(updated.displayName, equals('Updated Name'));
      expect(updated.providerId, equals('google.com'));
      expect(updated.email, equals(user1.email));
      expect(updated.uid, equals(user1.uid));
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';

void main() {
  group('UserSettingsProfile', () {
    final now = DateTime.utc(2026, 11, 25, 12);
    final profile = UserSettingsProfile(
      uid: 'uid-1',
      email: 'user@example.com',
      displayName: 'User One',
      photoUrl: 'https://example.com/avatar.jpg',
      uiLocale: 'it',
      preferredContentLocale: 'it-IT',
      watchRegion: 'IT',
      notificationsEnabled: false,
      activeProfileId: 'profile-1',
      createdAt: now,
      updatedAt: now,
    );

    test('supports value equality', () {
      final profile2 = UserSettingsProfile(
        uid: 'uid-1',
        email: 'user@example.com',
        displayName: 'User One',
        photoUrl: 'https://example.com/avatar.jpg',
        uiLocale: 'it',
        preferredContentLocale: 'it-IT',
        watchRegion: 'IT',
        notificationsEnabled: false,
        activeProfileId: 'profile-1',
        createdAt: now,
        updatedAt: now,
      );
      expect(profile, equals(profile2));
    });

    test('fromRecord and toRecord round-trip', () {
      final record = profile.toRecord();
      expect(record.uid, equals('uid-1'));
      expect(record.email, equals('user@example.com'));
      expect(record.displayName, equals('User One'));
      expect(record.uiLocale, equals('it'));

      final converted = UserSettingsProfile.fromRecord(record);
      expect(converted, equals(profile));
    });

    test('copyWith updates properties properly', () {
      final updated = profile.copyWith(
        displayName: 'User Two',
        notificationsEnabled: true,
      );
      expect(updated.displayName, equals('User Two'));
      expect(updated.notificationsEnabled, isTrue);
      expect(updated.email, equals(profile.email));
    });
  });
}

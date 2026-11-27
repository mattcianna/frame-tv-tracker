import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DeviceTokenRecord', () {
    final now = DateTime(2026, 11, 25, 12);
    final record = DeviceTokenRecord(
      deviceId: 'device-001',
      token: 'fcm-token-1234567890abcdef',
      platform: 'ios',
      uiLocale: 'it',
      updatedAt: now,
    );

    test('supports value equality', () {
      final copy = record.copyWith();
      expect(record, equals(copy));
    });

    test('props contains all fields', () {
      expect(
        record.props,
        equals(['device-001', 'fcm-token-1234567890abcdef', 'ios', 'it', now]),
      );
    });

    test('toMap and fromMap serialize and deserialize accurately', () {
      final map = record.toMap();
      expect(map['deviceId'], equals('device-001'));
      expect(map['token'], equals('fcm-token-1234567890abcdef'));
      expect(map['platform'], equals('ios'));
      expect(map['uiLocale'], equals('it'));
      expect(map['updatedAt'], isA<Timestamp>());

      final restored = DeviceTokenRecord.fromMap(map, deviceId: 'device-001');
      expect(restored.deviceId, equals('device-001'));
      expect(restored.token, equals('fcm-token-1234567890abcdef'));
      expect(restored.platform, equals('ios'));
      expect(restored.uiLocale, equals('it'));
    });

    test('copyWith updates specified fields', () {
      final updated = record.copyWith(token: 'new-token', platform: 'android');

      expect(updated.token, equals('new-token'));
      expect(updated.platform, equals('android'));
      expect(updated.deviceId, equals(record.deviceId));
    });
  });
}

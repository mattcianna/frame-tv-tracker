import 'package:flutter_test/flutter_test.dart';
import 'package:notifications_repository/notifications_repository.dart';

void main() {
  group('NotificationsFailure', () {
    test('supports value equality', () {
      const f1 = NotificationsFailure('msg', 'cause');
      const f2 = NotificationsFailure('msg', 'cause');
      expect(f1, equals(f2));
    });

    test('factory from creates expected instance', () {
      final failure = NotificationsFailure.from(
        message: 'custom message',
        cause: 'permission denied',
      );
      expect(failure.message, equals('custom message'));
      expect(failure.cause, equals('permission denied'));
      expect(failure.toString(), contains('custom message'));
    });
  });
}

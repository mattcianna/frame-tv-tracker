import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';

void main() {
  group('LibraryFailure', () {
    test('supports value equality', () {
      const f1 = LibraryFailure('error', 'cause');
      const f2 = LibraryFailure('error', 'cause');
      expect(f1, equals(f2));
    });

    test('factory from creates expected instance', () {
      final failure = LibraryFailure.from(
        message: 'custom message',
        cause: 'network down',
      );
      expect(failure.message, equals('custom message'));
      expect(failure.cause, equals('network down'));
      expect(failure.toString(), contains('custom message'));
    });
  });
}

import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('WatchStatus', () {
    test('values have expected Firestore string mappings', () {
      expect(WatchStatus.watching.firestoreValue, equals('Watching'));
      expect(WatchStatus.planToWatch.firestoreValue, equals('Plan to Watch'));
      expect(WatchStatus.completed.firestoreValue, equals('Completed'));
      expect(WatchStatus.onHold.firestoreValue, equals('On Hold'));
      expect(WatchStatus.dropped.firestoreValue, equals('Dropped'));
    });

    test('fromFirestore parses valid status strings', () {
      expect(
        WatchStatus.fromFirestore('Watching'),
        equals(WatchStatus.watching),
      );
      expect(
        WatchStatus.fromFirestore('Plan to Watch'),
        equals(WatchStatus.planToWatch),
      );
      expect(
        WatchStatus.fromFirestore('Completed'),
        equals(WatchStatus.completed),
      );
      expect(WatchStatus.fromFirestore('On Hold'), equals(WatchStatus.onHold));
      expect(WatchStatus.fromFirestore('Dropped'), equals(WatchStatus.dropped));
    });

    test(
      'fromFirestore defaults to planToWatch for null or unknown strings',
      () {
        expect(
          WatchStatus.fromFirestore(null),
          equals(WatchStatus.planToWatch),
        );
        expect(
          WatchStatus.fromFirestore('Unknown'),
          equals(WatchStatus.planToWatch),
        );
      },
    );
  });
}

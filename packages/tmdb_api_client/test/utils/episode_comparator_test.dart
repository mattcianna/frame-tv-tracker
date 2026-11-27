import 'package:test/test.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

void main() {
  group('EpisodeComparator', () {
    test('compares episodes within the same season naturally', () {
      expect(EpisodeComparator.compare('S1E2', 'S1E10'), equals(-1));
      expect(EpisodeComparator.compare('S1E10', 'S1E2'), equals(1));
      expect(EpisodeComparator.compare('S1E5', 'S1E5'), equals(0));
    });

    test('compares across different seasons correctly', () {
      expect(EpisodeComparator.compare('S1E10', 'S2E1'), equals(-1));
      expect(EpisodeComparator.compare('S2E1', 'S1E10'), equals(1));
    });

    test('orders specials (S0) before regular seasons', () {
      expect(EpisodeComparator.compare('S0E1', 'S1E1'), equals(-1));
      expect(EpisodeComparator.compare('S0E2', 'S0E10'), equals(-1));
    });

    test('sorts a mixed list of episode keys', () {
      final keys = ['S2E3', 'S1E10', 'S0E1', 'S1E1', 'S1E2', 'S2E1', 'S0E2']
        ..sort(EpisodeComparator.compare);

      expect(
        keys,
        equals(['S0E1', 'S0E2', 'S1E1', 'S1E2', 'S1E10', 'S2E1', 'S2E3']),
      );
    });

    test('parses and formats episode keys', () {
      final parsed = EpisodeComparator.parse('S3E14');
      expect(parsed?.season, equals(3));
      expect(parsed?.episode, equals(14));

      expect(EpisodeComparator.parse('invalid'), isNull);
      expect(EpisodeComparator.format(3, 14), equals('S3E14'));
    });
  });
}

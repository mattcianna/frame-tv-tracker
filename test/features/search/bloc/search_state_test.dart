import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/search/bloc/search_event.dart';
import 'package:frame/features/search/bloc/search_state.dart';
import 'package:shows_repository/shows_repository.dart';

void main() {
  group('SearchState', () {
    const show = ShowSummary(id: 1396, title: 'Breaking Bad');

    test('supports value equality', () {
      expect(const SearchState(), equals(const SearchState()));
    });

    test('has expected default values', () {
      const state = SearchState();
      expect(state.status, equals(SearchStatus.initial));
      expect(state.query, isEmpty);
      expect(state.category, equals(DiscoverCategory.trending));
      expect(state.animeOnly, isFalse);
      expect(state.results, isEmpty);
      expect(state.page, equals(1));
      expect(state.totalPages, equals(1));
      expect(state.hasMore, isFalse);
      expect(state.isLoadingMore, isFalse);
      expect(state.errorKind, isNull);
      expect(state.preferredContentLocale, equals('en-US'));
      expect(state.watchRegion, equals('US'));
      expect(state.isKidsProfile, isFalse);
      expect(state.isSearching, isFalse);
      expect(state.isLoading, isFalse);
      expect(state.isSuccess, isFalse);
      expect(state.isFailure, isFalse);
    });

    test('computed getters evaluate correctly', () {
      expect(const SearchState(query: 'Naruto').isSearching, isTrue);
      expect(const SearchState(query: '   ').isSearching, isFalse);
      expect(const SearchState(status: SearchStatus.loading).isLoading, isTrue);
      expect(const SearchState(status: SearchStatus.success).isSuccess, isTrue);
      expect(const SearchState(status: SearchStatus.failure).isFailure, isTrue);
    });

    test('copyWith copies all properties correctly', () {
      const state = SearchState();
      final updated = state.copyWith(
        status: SearchStatus.success,
        query: 'Attack on Titan',
        category: DiscoverCategory.anime,
        animeOnly: true,
        results: [show],
        page: 2,
        totalPages: 5,
        hasMore: true,
        isLoadingMore: false,
        errorKind: () => SearchErrorKind.rateLimit,
        preferredContentLocale: 'ja-JP',
        watchRegion: 'JP',
        isKidsProfile: true,
      );

      expect(updated.status, equals(SearchStatus.success));
      expect(updated.query, equals('Attack on Titan'));
      expect(updated.category, equals(DiscoverCategory.anime));
      expect(updated.animeOnly, isTrue);
      expect(updated.results, equals([show]));
      expect(updated.page, equals(2));
      expect(updated.totalPages, equals(5));
      expect(updated.hasMore, isTrue);
      expect(updated.isLoadingMore, isFalse);
      expect(updated.errorKind, equals(SearchErrorKind.rateLimit));
      expect(updated.preferredContentLocale, equals('ja-JP'));
      expect(updated.watchRegion, equals('JP'));
      expect(updated.isKidsProfile, isTrue);

      final cleared = updated.copyWith(errorKind: () => null);
      expect(cleared.errorKind, isNull);
    });

    test('props includes all fields', () {
      const state = SearchState(
        status: SearchStatus.failure,
        query: 'test',
        errorKind: SearchErrorKind.network,
      );
      expect(
        state.props,
        equals([
          SearchStatus.failure,
          'test',
          DiscoverCategory.trending,
          false,
          <ShowSummary>[],
          1,
          1,
          false,
          false,
          SearchErrorKind.network,
          'en-US',
          'US',
          false,
        ]),
      );
    });
  });
}

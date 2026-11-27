import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/search/bloc/search_bloc.dart';
import 'package:frame/features/search/bloc/search_event.dart';
import 'package:frame/features/search/bloc/search_state.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shows_repository/shows_repository.dart';

class _MockShowsRepository extends Mock implements ShowsRepository;

void main() {
  group('SearchBloc', () {
    late ShowsRepository showsRepository;

    const testShow1 = ShowSummary(
      id: 1396,
      title: 'Breaking Bad',
      posterPath: '/breaking_bad.jpg',
    );
    const testShow2 = ShowSummary(
      id: 1429,
      title: 'Attack on Titan',
      posterPath: '/aot.jpg',
      isAnime: true,
    );

    setUp(() {
      showsRepository = _MockShowsRepository();
    });

    test('initial state has default parameters', () {
      final bloc = SearchBloc(
        showsRepository: showsRepository,
        debounceDuration: Duration.zero,
      );
      expect(bloc.state, equals(const SearchState()));
      expect(bloc.showsRepository, equals(showsRepository));
    });

    group('SearchStarted', () {
      blocTest<SearchBloc, SearchState>(
        'emits [loading, success] when trending fetch succeeds',
        setUp: () {
          when(
            () => showsRepository.getTrendingShows(
              page: any(named: 'page'),
              language: any(named: 'language'),
            ),
          ).thenAnswer(
            (_) async => const ShowsPage(
              page: 1,
              shows: [testShow1, testShow2],
              totalPages: 2,
              totalResults: 2,
            ),
          );
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        act: (bloc) => bloc.add(const SearchStarted()),
        expect: () => [
          const SearchState(status: SearchStatus.loading),
          const SearchState(
            status: SearchStatus.success,
            results: [testShow1, testShow2],
            totalPages: 2,
            hasMore: true,
          ),
        ],
      );

      blocTest<SearchBloc, SearchState>(
        'enriches shows with resolved broadcast statuses',
        setUp: () {
          when(
            () => showsRepository.getTrendingShows(
              page: any(named: 'page'),
              language: any(named: 'language'),
            ),
          ).thenAnswer(
            (_) async => const ShowsPage(
              page: 1,
              shows: [testShow1],
              totalPages: 1,
              totalResults: 1,
            ),
          );
          when(
            () => showsRepository.resolveShowStatuses([
              '1396',
            ], language: any(named: 'language')),
          ).thenAnswer((_) async => {'1396': 'Ended'});
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        act: (bloc) => bloc.add(const SearchStarted()),
        expect: () => [
          const SearchState(status: SearchStatus.loading),
          SearchState(
            status: SearchStatus.success,
            results: [testShow1.copyWith(status: 'Ended')],
          ),
        ],
      );

      blocTest<SearchBloc, SearchState>(
        'enriches shows with Unclear broadcast status',
        setUp: () {
          when(
            () => showsRepository.getTrendingShows(
              page: any(named: 'page'),
              language: any(named: 'language'),
            ),
          ).thenAnswer(
            (_) async => const ShowsPage(
              page: 1,
              shows: [testShow2],
              totalPages: 1,
              totalResults: 1,
            ),
          );
          when(
            () => showsRepository.resolveShowStatuses([
              '1429',
            ], language: any(named: 'language')),
          ).thenAnswer((_) async => {'1429': 'Unclear'});
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        act: (bloc) => bloc.add(const SearchStarted()),
        expect: () => [
          const SearchState(status: SearchStatus.loading),
          SearchState(
            status: SearchStatus.success,
            results: [testShow2.copyWith(status: 'Unclear')],
          ),
        ],
      );

      blocTest<SearchBloc, SearchState>(
        'emits [loading, failure] with rateLimit on ShowsRateLimitException',
        setUp: () {
          when(
            () => showsRepository.getTrendingShows(
              page: any(named: 'page'),
              language: any(named: 'language'),
            ),
          ).thenThrow(const ShowsRateLimitException('Rate limit exceeded'));
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        act: (bloc) => bloc.add(const SearchStarted()),
        expect: () => const [
          SearchState(status: SearchStatus.loading),
          SearchState(
            status: SearchStatus.failure,
            errorKind: SearchErrorKind.rateLimit,
          ),
        ],
      );

      blocTest<SearchBloc, SearchState>(
        'emits [loading, failure] with network on ShowsNetworkException',
        setUp: () {
          when(
            () => showsRepository.getTrendingShows(
              page: any(named: 'page'),
              language: any(named: 'language'),
            ),
          ).thenThrow(const ShowsNetworkException('Offline'));
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        act: (bloc) => bloc.add(const SearchStarted()),
        expect: () => const [
          SearchState(status: SearchStatus.loading),
          SearchState(
            status: SearchStatus.failure,
            errorKind: SearchErrorKind.network,
          ),
        ],
      );
    });

    group('SearchQueryChanged', () {
      blocTest<SearchBloc, SearchState>(
        'emits [loading, success] on searchShows',
        setUp: () {
          when(() => showsRepository.searchShows('breaking', language: 'en-US'))
              .thenAnswer(
                (_) async => const ShowsPage(
                  page: 1,
                  shows: [testShow1],
                  totalPages: 1,
                  totalResults: 1,
                ),
              );
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        act: (bloc) => bloc.add(const SearchQueryChanged('breaking')),
        expect: () => [
          const SearchState(status: SearchStatus.loading, query: 'breaking'),
          const SearchState(
            status: SearchStatus.success,
            query: 'breaking',
            results: [testShow1],
          ),
        ],
      );

      blocTest<SearchBloc, SearchState>(
        'returns to category feed when query is cleared',
        setUp: () {
          when(() => showsRepository.getTrendingShows(language: 'en-US'))
              .thenAnswer(
                (_) async => const ShowsPage(
                  page: 1,
                  shows: [testShow1],
                  totalPages: 1,
                  totalResults: 1,
                ),
              );
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        seed: () => const SearchState(
          status: SearchStatus.success,
          query: 'breaking',
          results: [testShow1],
        ),
        act: (bloc) => bloc.add(const SearchQueryChanged('')),
        expect: () => [
          const SearchState(status: SearchStatus.loading),
          const SearchState(status: SearchStatus.success, results: [testShow1]),
        ],
      );
    });

    group('SearchCategoryChanged', () {
      blocTest<SearchBloc, SearchState>(
        'fetches popular shows when popular category is selected',
        setUp: () {
          when(() => showsRepository.getPopularShows(language: 'en-US'))
              .thenAnswer(
                (_) async => const ShowsPage(
                  page: 1,
                  shows: [testShow1],
                  totalPages: 1,
                  totalResults: 1,
                ),
              );
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        act: (bloc) =>
            bloc.add(const SearchCategoryChanged(DiscoverCategory.popular)),
        expect: () => [
          const SearchState(
            status: SearchStatus.loading,
            category: DiscoverCategory.popular,
          ),
          const SearchState(
            status: SearchStatus.success,
            category: DiscoverCategory.popular,
            results: [testShow1],
          ),
        ],
      );

      blocTest<SearchBloc, SearchState>(
        'fetches anime shows when anime category is selected',
        setUp: () {
          when(() => showsRepository.discoverAnime(language: 'en-US'))
              .thenAnswer(
                (_) async => const ShowsPage(
                  page: 1,
                  shows: [testShow2],
                  totalPages: 1,
                  totalResults: 1,
                ),
              );
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        act: (bloc) =>
            bloc.add(const SearchCategoryChanged(DiscoverCategory.anime)),
        expect: () => [
          const SearchState(
            status: SearchStatus.loading,
            category: DiscoverCategory.anime,
          ),
          const SearchState(
            status: SearchStatus.success,
            category: DiscoverCategory.anime,
            results: [testShow2],
          ),
        ],
      );
    });

    group('SearchAnimeOnlyChanged & Toggled', () {
      blocTest<SearchBloc, SearchState>(
        'toggles animeOnly filter and fetches search with anime filter',
        setUp: () {
          when(
            () => showsRepository.searchShows(
              'titan',
              language: 'en-US',
              animeOnly: true,
            ),
          ).thenAnswer(
            (_) async => const ShowsPage(
              page: 1,
              shows: [testShow2],
              totalPages: 1,
              totalResults: 1,
            ),
          );
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        seed: () =>
            const SearchState(status: SearchStatus.success, query: 'titan'),
        act: (bloc) => bloc.add(const SearchAnimeOnlyToggled()),
        expect: () => [
          const SearchState(
            status: SearchStatus.loading,
            query: 'titan',
            animeOnly: true,
          ),
          const SearchState(
            status: SearchStatus.success,
            query: 'titan',
            animeOnly: true,
            results: [testShow2],
          ),
        ],
      );
    });

    group('SearchLoadMore', () {
      blocTest<SearchBloc, SearchState>(
        'appends page 2 results when hasMore is true',
        setUp: () {
          when(
            () => showsRepository.getTrendingShows(page: 2, language: 'en-US'),
          ).thenAnswer(
            (_) async => const ShowsPage(
              page: 2,
              shows: [testShow2],
              totalPages: 2,
              totalResults: 2,
            ),
          );
        },
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        seed: () => const SearchState(
          status: SearchStatus.success,
          results: [testShow1],
          totalPages: 2,
          hasMore: true,
        ),
        act: (bloc) => bloc.add(const SearchLoadMore()),
        expect: () => [
          const SearchState(
            status: SearchStatus.success,
            results: [testShow1],
            totalPages: 2,
            hasMore: true,
            isLoadingMore: true,
          ),
          const SearchState(
            status: SearchStatus.success,
            results: [testShow1, testShow2],
            page: 2,
            totalPages: 2,
          ),
        ],
      );

      blocTest<SearchBloc, SearchState>(
        'does not emit when hasMore is false',
        build: () => SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        ),
        seed: () => const SearchState(status: SearchStatus.success),
        act: (bloc) => bloc.add(const SearchLoadMore()),
        expect: () => <SearchState>[],
      );
    });
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/search/search.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shows_repository/shows_repository.dart';

class _MockShowsRepository extends Mock implements ShowsRepository;

void main() {
  group('SearchPage & SearchView', () {
    late ShowsRepository showsRepository;

    const testShow1 = ShowSummary(
      id: 1396,
      title: 'Breaking Bad',
      posterPath: '/breaking_bad.jpg',
      firstAirDate: '2008-01-20',
      status: 'Ended',
    );
    const testShow2 = ShowSummary(
      id: 1429,
      title: 'Attack on Titan',
      posterPath: '/aot.jpg',
      firstAirDate: '2013-04-07',
      isAnime: true,
      status: 'Returning Series',
    );
    const testShow3 = ShowSummary(
      id: 1500,
      title: 'My Dress-Up Darling',
      posterPath: '/mdud.jpg',
      firstAirDate: '2022-01-09',
      isAnime: true,
      status: 'Unclear',
    );

    setUp(() {
      showsRepository = _MockShowsRepository();
      when(
        () => showsRepository.getTrendingShows(
          page: any(named: 'page'),
          language: any(named: 'language'),
        ),
      ).thenAnswer(
        (_) async => const ShowsPage(
          page: 1,
          shows: [testShow1, testShow2, testShow3],
          totalPages: 1,
          totalResults: 3,
        ),
      );
      when(
        () => showsRepository.getPopularShows(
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
        () => showsRepository.discoverAnime(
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
        () => showsRepository.searchShows(
          any(),
          page: any(named: 'page'),
          language: any(named: 'language'),
          animeOnly: any(named: 'animeOnly'),
        ),
      ).thenAnswer(
        (_) async => const ShowsPage(
          page: 1,
          shows: [testShow1],
          totalPages: 1,
          totalResults: 1,
        ),
      );
    });

    Widget buildSubject({
      ValueChanged<String>? onShowTap,
      SearchBloc? bloc,
      TextScaler? textScaler,
      Size size = const Size(800, 1200),
    }) {
      return RepositoryProvider<ShowsRepository>.value(
        value: showsRepository,
        child: MaterialApp(
          theme: FrameTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: textScaler ?? TextScaler.noScaling,
            ),
            child: bloc != null
                ? BlocProvider<SearchBloc>.value(
                    value: bloc,
                    child: SearchPage(
                      onShowTap: onShowTap,
                      cardImageBuilder: (context) =>
                          const SizedBox(width: 100, height: 150),
                    ),
                  )
                : SearchPage(
                    onShowTap: onShowTap,
                    cardImageBuilder: (context) =>
                        const SizedBox(width: 100, height: 150),
                  ),
          ),
        ),
      );
    }

    testWidgets('renders search bar, category chips, and show cards', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('discover_search_bar')), findsOneWidget);
      expect(
        find.byKey(const Key('discover_category_trending')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('discover_category_popular')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('discover_category_anime')), findsOneWidget);
      expect(find.byKey(const Key('discover_anime_only_chip')), findsOneWidget);
      expect(find.byKey(const Key('show_card_1396')), findsOneWidget);
      expect(find.byKey(const Key('show_card_1429')), findsOneWidget);
    });

    testWidgets('tapping show card invokes onShowTap callback with series ID', (
      tester,
    ) async {
      String? tappedId;
      await tester.pumpWidget(buildSubject(onShowTap: (id) => tappedId = id));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('show_card_1396')));
      await tester.pump();

      expect(tappedId, equals('1396'));
    });

    testWidgets(
      'switching category chip dispatches category change and loads feed',
      (tester) async {
        await tester.pumpWidget(buildSubject());
        await tester.pumpAndSettle();

        final animeChip = find.byKey(const Key('discover_category_anime'));
        await tester.ensureVisible(animeChip);
        await tester.tap(animeChip);
        await tester.pumpAndSettle();

        verify(() => showsRepository.discoverAnime(language: 'en-US'))
            .called(1);
      },
    );

    testWidgets('toggling anime only filter chip triggers animeOnly filter', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      final animeFilter = find.byKey(const Key('discover_anime_only_chip'));
      await tester.ensureVisible(animeFilter);
      await tester.tap(animeFilter);
      await tester.pumpAndSettle();

      verify(() => showsRepository.getTrendingShows(language: 'en-US'))
          .called(2);
    });

    testWidgets(
      'typing in search bar triggers searchShows and shows clear button',
      (tester) async {
        final bloc = SearchBloc(
          showsRepository: showsRepository,
          debounceDuration: Duration.zero,
        );

        await tester.pumpWidget(buildSubject(bloc: bloc));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const Key('discover_search_bar')),
          'breaking',
        );
        await tester.pump();
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('discover_search_clear_button')),
          findsOneWidget,
        );
        verify(() => showsRepository.searchShows('breaking', language: 'en-US'))
            .called(1);

        // Tap clear button
        await tester.tap(find.byKey(const Key('discover_search_clear_button')));
        await tester.pumpAndSettle();

        expect(find.text('breaking'), findsNothing);
      },
    );

    testWidgets('renders empty state when search returns no results', (
      tester,
    ) async {
      when(
        () => showsRepository.getTrendingShows(
          page: any(named: 'page'),
          language: any(named: 'language'),
        ),
      ).thenAnswer(
        (_) async =>
            const ShowsPage(page: 1, shows: [], totalPages: 0, totalResults: 0),
      );

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('discover_empty_state')), findsOneWidget);
    });

    testWidgets('renders error state and retry button on failure', (
      tester,
    ) async {
      when(
        () => showsRepository.getTrendingShows(
          page: any(named: 'page'),
          language: any(named: 'language'),
        ),
      ).thenThrow(const ShowsNetworkException('No connection'));

      await tester.pumpWidget(buildSubject());
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('discover_error_state')), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      // Now stub success and tap retry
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

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('show_card_1396')), findsOneWidget);
    });

    testWidgets('renders cleanly without overflow at 200% font scale', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSubject(textScaler: const TextScaler.linear(2)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('discover_search_bar')), findsOneWidget);
      expect(find.byKey(const Key('show_card_1396')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'renders air status pills for ongoing, unclear, and concluded shows '
      'without overflow at 200% font scale',
      (tester) async {
        tester.view.physicalSize = const Size(800, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          buildSubject(
            textScaler: const TextScaler.linear(2),
            size: const Size(800, 2400),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Concluded'), findsOneWidget);
        expect(find.text('Ongoing'), findsOneWidget);
        expect(find.text('Unclear'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  });
}

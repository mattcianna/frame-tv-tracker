import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/history/history.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group('HistoryPage & HistoryView', () {
    late LibraryRepository libraryRepository;
    late StreamController<List<WatchHistoryEvent>> historyController;

    setUp(() {
      libraryRepository = _MockLibraryRepository();
      historyController = StreamController<List<WatchHistoryEvent>>.broadcast();
      when(
        () => libraryRepository.watchHistory(
          any(),
          any(),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) => historyController.stream);
    });

    tearDown(() async {
      await historyController.close();
    });

    Widget buildSubject({
      ValueChanged<String>? onShowTap,
      double textScaleFactor = 1,
      Size surfaceSize = const Size(800, 1200),
      ThemeData? theme,
    }) {
      return RepositoryProvider<LibraryRepository>.value(
        value: libraryRepository,
        child: MaterialApp(
          theme: theme ?? FrameTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: surfaceSize,
              textScaler: TextScaler.linear(textScaleFactor),
            ),
            child: HistoryPage(
              uid: 'user-123',
              profileId: 'profile-1',
              onShowTap: onShowTap,
            ),
          ),
        ),
      );
    }

    testWidgets('renders loading indicator initially', (tester) async {
      await tester.pumpWidget(buildSubject());
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders empty state when history list is empty', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      historyController.add([]);
      await tester.pumpAndSettle();

      expect(find.byType(FrameEmptyState), findsOneWidget);
      expect(find.text('No watch history yet'), findsOneWidget);
    });

    testWidgets('renders error state when stream emits error', (tester) async {
      await tester.pumpWidget(buildSubject());
      historyController.addError(Exception('Failed to load history'));
      await tester.pumpAndSettle();

      expect(find.byType(FrameEmptyState), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders timeline cards with poster, anime badge, and tap', (
      tester,
    ) async {
      String? tappedSeriesId;
      final now = DateTime.now();
      final events = [
        WatchHistoryEvent(
          eventId: 'evt-1',
          uid: 'user-123',
          profileId: 'profile-1',
          seriesId: '1396',
          seriesTitle: 'Breaking Bad',
          posterPath: '/breaking_bad.jpg',
          actionType: WatchHistoryActionType.episodeWatched,
          episodeKeys: const ['S1E5'],
          episodesCount: 1,
          timestamp: now,
        ),
        WatchHistoryEvent(
          eventId: 'evt-2',
          uid: 'user-123',
          profileId: 'profile-1',
          seriesId: '37854',
          seriesTitle: 'One Piece',
          posterPath: '/one_piece.jpg',
          isAnime: true,
          actionType: WatchHistoryActionType.seasonWatched,
          seasonNumber: '1',
          episodeKeys: const [
            'S1E1',
            'S1E2',
            'S1E3',
            'S1E4',
            'S1E5',
            'S1E6',
            'S1E7',
            'S1E8',
          ],
          episodesCount: 8,
          timestamp: now.subtract(const Duration(hours: 3)),
        ),
        WatchHistoryEvent(
          eventId: 'evt-3',
          uid: 'user-123',
          profileId: 'profile-1',
          seriesId: '60059',
          seriesTitle: 'Better Call Saul',
          posterPath: '/bcs.jpg',
          actionType: WatchHistoryActionType.bulkPreviousWatched,
          episodeKeys: List.generate(12, (i) => 'S1E${i + 1}'),
          episodesCount: 12,
          timestamp: now.subtract(const Duration(days: 2)),
        ),
      ];

      await tester.pumpWidget(
        buildSubject(onShowTap: (id) => tappedSeriesId = id),
      );
      historyController.add(events);
      await tester.pumpAndSettle();

      expect(find.text('Breaking Bad'), findsOneWidget);
      expect(find.text('One Piece'), findsOneWidget);
      expect(find.text('Better Call Saul'), findsOneWidget);

      // Verify anime badge rendered for One Piece
      expect(find.text('Anime'), findsOneWidget);

      // Verify localized actions
      expect(find.text('Watched S1E5 of Breaking Bad'), findsOneWidget);
      expect(
        find.text('Completed Season 1 of One Piece (8 ep.)'),
        findsOneWidget,
      );
      expect(
        find.text('Marked 12 episodes watched of Better Call Saul'),
        findsOneWidget,
      );

      // Tap on Breaking Bad card
      await tester.tap(find.text('Breaking Bad'));
      await tester.pumpAndSettle();

      expect(tappedSeriesId, equals('1396'));
    });

    testWidgets('renders cleanly at 200% font scale without overflow', (
      tester,
    ) async {
      final now = DateTime.now();
      final events = [
        WatchHistoryEvent(
          eventId: 'evt-1',
          uid: 'user-123',
          profileId: 'profile-1',
          seriesId: '1396',
          seriesTitle: 'Breaking Bad',
          posterPath: '/breaking_bad.jpg',
          actionType: WatchHistoryActionType.episodeWatched,
          episodeKeys: const ['S1E5'],
          episodesCount: 1,
          timestamp: now,
        ),
      ];

      await tester.pumpWidget(buildSubject(textScaleFactor: 2));
      historyController.add(events);
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}

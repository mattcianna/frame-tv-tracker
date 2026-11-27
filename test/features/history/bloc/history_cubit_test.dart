import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/history/history.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group('HistoryState', () {
    test('supports value equality', () {
      expect(const HistoryState(), equals(const HistoryState()));
    });

    test('copyWith updates properties correctly', () {
      const state = HistoryState();
      final now = DateTime.now();
      final event = WatchHistoryEvent(
        eventId: 'evt-1',
        uid: 'user-1',
        profileId: 'profile-1',
        seriesId: '1396',
        seriesTitle: 'Breaking Bad',
        actionType: WatchHistoryActionType.episodeWatched,
        episodeKeys: const ['S1E1'],
        episodesCount: 1,
        timestamp: now,
      );

      final updated = state.copyWith(
        status: HistoryStatus.loaded,
        events: [event],
        errorMessage: 'none',
      );

      expect(updated.status, equals(HistoryStatus.loaded));
      expect(updated.events, equals([event]));
      expect(updated.errorMessage, equals('none'));
    });
  });

  group('HistoryCubit', () {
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

    test('initial state has loading status', () {
      final cubit = HistoryCubit(
        libraryRepository: libraryRepository,
        uid: 'user-123',
        profileId: 'profile-1',
      );

      expect(cubit.state.status, equals(HistoryStatus.loading));
      expect(cubit.state.events, isEmpty);
      unawaited(cubit.close());
    });

    blocTest<HistoryCubit, HistoryState>(
      'emits [loaded] when history stream emits events',
      build: () => HistoryCubit(
        libraryRepository: libraryRepository,
        uid: 'user-123',
        profileId: 'profile-1',
      ),
      act: (_) {
        final now = DateTime.now();
        historyController.add([
          WatchHistoryEvent(
            eventId: 'evt-1',
            uid: 'user-123',
            profileId: 'profile-1',
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            actionType: WatchHistoryActionType.episodeWatched,
            episodeKeys: const ['S1E1'],
            episodesCount: 1,
            timestamp: now,
          ),
        ]);
      },
      expect: () => [
        isA<HistoryState>()
            .having((s) => s.status, 'status', HistoryStatus.loaded)
            .having((s) => s.events.length, 'events.length', 1),
      ],
    );

    blocTest<HistoryCubit, HistoryState>(
      'emits [failure] when history stream throws error',
      build: () => HistoryCubit(
        libraryRepository: libraryRepository,
        uid: 'user-123',
        profileId: 'profile-1',
      ),
      act: (_) {
        historyController.addError(Exception('Firestore network failure'));
      },
      expect: () => [
        isA<HistoryState>()
            .having((s) => s.status, 'status', HistoryStatus.failure)
            .having(
              (s) => s.errorMessage,
              'errorMessage',
              contains('Firestore network failure'),
            ),
      ],
    );

    blocTest<HistoryCubit, HistoryState>(
      'refresh re-subscribes and emits loading before next events',
      build: () => HistoryCubit(
        libraryRepository: libraryRepository,
        uid: 'user-123',
        profileId: 'profile-1',
      ),
      seed: () => const HistoryState(status: HistoryStatus.loaded),
      act: (cubit) {
        cubit.refresh();
        historyController.add([]);
      },
      expect: () => [
        isA<HistoryState>().having(
          (s) => s.status,
          'status',
          HistoryStatus.loading,
        ),
        isA<HistoryState>().having(
          (s) => s.status,
          'status',
          HistoryStatus.loaded,
        ),
      ],
    );
  });
}

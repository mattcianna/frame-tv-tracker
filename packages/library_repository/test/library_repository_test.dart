import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirestoreLibraryClient extends Mock
    implements FirestoreLibraryClient;

void main() {
  setUpAll(() {
    registerFallbackValue(
      LibrarySeriesRecord(
        seriesId: 'fallback',
        uid: 'fallback',
        profileId: 'fallback',
        title: 'fallback',
        status: WatchStatus.planToWatch.firestoreValue,
        preferredContentLocale: 'en-US',
        addedAt: DateTime.utc(2026),
        updatedAt: DateTime.utc(2026),
      ),
    );
    registerFallbackValue(WatchStatus.watching);
  });

  group('LibraryRepository', () {
    late FirestoreLibraryClient mockClient;
    late LibraryRepository repository;

    final testNow = DateTime.utc(2026, 11, 25, 12);

    final testUserRecord = UserProfileRecord(
      uid: 'uid-1',
      email: 'user@example.com',
      displayName: 'User',
      photoUrl: 'https://example.com/p.jpg',
      createdAt: testNow,
      updatedAt: testNow,
    );

    final testProfileRecord = HouseholdProfileRecord(
      profileId: 'default',
      uid: 'uid-1',
      name: 'Default',
      avatarColor: '#B45309',
      avatarIcon: 'movie',
      createdAt: testNow,
      updatedAt: testNow,
    );

    final testLibraryRecord = LibrarySeriesRecord(
      seriesId: '1396',
      uid: 'uid-1',
      profileId: 'default',
      title: 'Breaking Bad',
      status: WatchStatus.watching.firestoreValue,
      preferredContentLocale: 'en-US',
      watchedEpisodes: const ['S1E1'],
      addedAt: testNow,
      updatedAt: testNow,
    );

    final testHistoryRecord = WatchHistoryRecord(
      eventId: 'evt-1',
      uid: 'uid-1',
      profileId: 'default',
      seriesId: '1396',
      seriesTitle: 'Breaking Bad',
      actionType: 'episode_watched',
      episodeKeys: const ['S1E1'],
      episodesCount: 1,
      timestamp: testNow,
    );

    setUp(() {
      mockClient = _MockFirestoreLibraryClient();
      repository = LibraryRepository(firestoreLibraryClient: mockClient);
    });

    test('can be instantiated with client', () {
      expect(repository, isNotNull);
    });

    test('attempts to instantiate default client when none provided', () {
      expect(LibraryRepository.new, returnsNormally);
    });

    group('ensureUserAndDefaultProfile', () {
      test(
        'delegates to client and returns domain UserSettingsProfile',
        () async {
          when(
            () => mockClient.ensureUserAndDefaultProfile(
              uid: 'uid-1',
              email: 'user@example.com',
              displayName: 'User',
              photoUrl: 'https://example.com/p.jpg',
            ),
          ).thenAnswer((_) async => testUserRecord);

          final result = await repository.ensureUserAndDefaultProfile(
            uid: 'uid-1',
            email: 'user@example.com',
            displayName: 'User',
            photoUrl: 'https://example.com/p.jpg',
          );

          expect(result.uid, equals('uid-1'));
          expect(result.email, equals('user@example.com'));
        },
      );

      test('throws LibraryFailure on exception', () async {
        when(
          () => mockClient.ensureUserAndDefaultProfile(
            uid: any(named: 'uid'),
            email: any(named: 'email'),
          ),
        ).thenThrow(Exception('firestore down'));

        expect(
          () => repository.ensureUserAndDefaultProfile(
            uid: 'uid-1',
            email: 'user@example.com',
          ),
          throwsA(isA<LibraryFailure>()),
        );
      });
    });

    group('watchUserSettings & getUserSettings', () {
      test('watchUserSettings maps records properly', () async {
        when(() => mockClient.watchUserSettings('uid-1'))
            .thenAnswer((_) => Stream.value(testUserRecord));

        final result = await repository.watchUserSettings('uid-1').first;
        expect(result?.uid, equals('uid-1'));
      });

      test('getUserSettings returns mapped record or null', () async {
        when(() => mockClient.getUserProfile('uid-1'))
            .thenAnswer((_) async => testUserRecord);

        final result = await repository.getUserSettings('uid-1');
        expect(result?.uid, equals('uid-1'));
      });
    });

    group('updateUserSettings & setActiveProfile', () {
      test('updateUserSettings delegates to client', () async {
        when(
          () => mockClient.updateUserSettings(
            uid: 'uid-1',
            displayName: 'New Name',
          ),
        ).thenAnswer((_) async {});

        await repository.updateUserSettings(
          uid: 'uid-1',
          displayName: 'New Name',
        );

        verify(
          () => mockClient.updateUserSettings(
            uid: 'uid-1',
            displayName: 'New Name',
          ),
        ).called(1);
      });

      test('setActiveProfile delegates to client', () async {
        when(
          () => mockClient.setActiveProfile(uid: 'uid-1', profileId: 'prof-2'),
        ).thenAnswer((_) async {});

        await repository.setActiveProfile(uid: 'uid-1', profileId: 'prof-2');

        verify(
          () => mockClient.setActiveProfile(uid: 'uid-1', profileId: 'prof-2'),
        ).called(1);
      });
    });

    group('Household Profiles CRUD', () {
      test('watchHouseholdProfiles maps list of records', () async {
        when(() => mockClient.watchHouseholdProfiles('uid-1'))
            .thenAnswer((_) => Stream.value([testProfileRecord]));

        final list = await repository.watchHouseholdProfiles('uid-1').first;
        expect(list.length, equals(1));
        expect(list.first.profileId, equals('default'));
      });

      test('getHouseholdProfiles delegates to client', () async {
        when(() => mockClient.getHouseholdProfiles('uid-1'))
            .thenAnswer((_) async => [testProfileRecord]);

        final list = await repository.getHouseholdProfiles('uid-1');
        expect(list.length, equals(1));
      });

      test('getHouseholdProfile returns single profile', () async {
        when(
          () => mockClient.getHouseholdProfile(
            uid: 'uid-1',
            profileId: 'default',
          ),
        ).thenAnswer((_) async => testProfileRecord);

        final profile = await repository.getHouseholdProfile(
          uid: 'uid-1',
          profileId: 'default',
        );
        expect(profile?.profileId, equals('default'));
      });

      test('createHouseholdProfile delegates to client', () async {
        when(
          () => mockClient.createHouseholdProfile(
            uid: 'uid-1',
            name: 'Matteo',
            avatarColor: '#B45309',
            avatarIcon: 'movie',
          ),
        ).thenAnswer((_) async => testProfileRecord);

        final result = await repository.createHouseholdProfile(
          uid: 'uid-1',
          name: 'Matteo',
          avatarColor: '#B45309',
          avatarIcon: 'movie',
        );
        expect(result.name, equals('Default'));
      });

      test('updateHouseholdProfile delegates to client', () async {
        when(
          () => mockClient.updateHouseholdProfile(
            uid: 'uid-1',
            profileId: 'default',
            name: 'Matteo 2',
          ),
        ).thenAnswer((_) async {});

        await repository.updateHouseholdProfile(
          uid: 'uid-1',
          profileId: 'default',
          name: 'Matteo 2',
        );
        verify(
          () => mockClient.updateHouseholdProfile(
            uid: 'uid-1',
            profileId: 'default',
            name: 'Matteo 2',
          ),
        ).called(1);
      });

      test('deleteHouseholdProfile delegates to client', () async {
        when(
          () => mockClient.deleteHouseholdProfile(
            uid: 'uid-1',
            profileId: 'default',
          ),
        ).thenAnswer((_) async {});

        await repository.deleteHouseholdProfile(
          uid: 'uid-1',
          profileId: 'default',
        );
        verify(
          () => mockClient.deleteHouseholdProfile(
            uid: 'uid-1',
            profileId: 'default',
          ),
        ).called(1);
      });
    });

    group('Library Tracking', () {
      test('watchLibrary maps list of entries with status filter', () async {
        when(
          () => mockClient.watchLibrary(
            uid: 'uid-1',
            profileId: 'default',
            watchStatus: WatchStatus.watching,
          ),
        ).thenAnswer((_) => Stream.value([testLibraryRecord]));

        final list = await repository
            .watchLibrary('uid-1', 'default', status: WatchStatus.watching)
            .first;
        expect(list.length, equals(1));
        expect(list.first.seriesId, equals('1396'));
        expect(list.first.status, equals(WatchStatus.watching));
      });

      test('watchLibraryEntry maps single entry', () async {
        when(
          () => mockClient.watchLibraryEntry(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
          ),
        ).thenAnswer((_) => Stream.value(testLibraryRecord));

        final entry = await repository
            .watchLibraryEntry('uid-1', 'default', '1396')
            .first;
        expect(entry?.seriesId, equals('1396'));
      });

      test('getLibraryEntry delegates to client', () async {
        when(
          () => mockClient.getLibraryEntry(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
          ),
        ).thenAnswer((_) async => testLibraryRecord);

        final entry = await repository.getLibraryEntry(
          uid: 'uid-1',
          profileId: 'default',
          seriesId: '1396',
        );
        expect(entry?.seriesId, equals('1396'));
      });

      test('upsertLibraryEntry delegates to client', () async {
        when(
          () => mockClient.upsertLibraryEntry(
            uid: 'uid-1',
            profileId: 'default',
            entry: any(named: 'entry'),
          ),
        ).thenAnswer((_) async {});

        final domainEntry = LibraryEntry.fromRecord(testLibraryRecord);
        await repository.upsertLibraryEntry(
          uid: 'uid-1',
          profileId: 'default',
          entry: domainEntry,
        );

        verify(
          () => mockClient.upsertLibraryEntry(
            uid: 'uid-1',
            profileId: 'default',
            entry: any(named: 'entry'),
          ),
        ).called(1);
      });

      test('updateWatchStatus delegates to client', () async {
        when(
          () => mockClient.updateWatchStatus(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            status: WatchStatus.completed,
          ),
        ).thenAnswer((_) async {});

        await repository.updateWatchStatus(
          uid: 'uid-1',
          profileId: 'default',
          seriesId: '1396',
          status: WatchStatus.completed,
        );

        verify(
          () => mockClient.updateWatchStatus(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            status: WatchStatus.completed,
          ),
        ).called(1);
      });

      test('removeLibraryEntry delegates to client', () async {
        when(
          () => mockClient.removeLibraryEntry(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
          ),
        ).thenAnswer((_) async {});

        await repository.removeLibraryEntry(
          uid: 'uid-1',
          profileId: 'default',
          seriesId: '1396',
        );

        verify(
          () => mockClient.removeLibraryEntry(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
          ),
        ).called(1);
      });
    });

    group('Episode Tracking & Watch History', () {
      test('watchHistory maps list of events', () async {
        when(
          () => mockClient.watchHistory(
            uid: 'uid-1',
            profileId: 'default',
            limit: 20,
          ),
        ).thenAnswer((_) => Stream.value([testHistoryRecord]));

        final list = await repository
            .watchHistory('uid-1', 'default', limit: 20)
            .first;
        expect(list.length, equals(1));
        expect(list.first.eventId, equals('evt-1'));
      });

      test('getWatchHistory delegates to client', () async {
        when(
          () => mockClient.getWatchHistory(
            uid: 'uid-1',
            profileId: 'default',
            limit: 20,
          ),
        ).thenAnswer((_) async => [testHistoryRecord]);

        final list = await repository.getWatchHistory(
          uid: 'uid-1',
          profileId: 'default',
          limit: 20,
        );
        expect(list.length, equals(1));
      });

      test('markEpisodeWatched delegates to client', () async {
        when(
          () => mockClient.markEpisodeWatchedBatch(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            episodeKey: 'S1E2',
            seasonNumber: 1,
            episodeNumber: 2,
          ),
        ).thenAnswer((_) async {});

        await repository.markEpisodeWatched(
          uid: 'uid-1',
          profileId: 'default',
          seriesId: '1396',
          seriesTitle: 'Breaking Bad',
          episodeKey: 'S1E2',
          seasonNumber: 1,
          episodeNumber: 2,
        );

        verify(
          () => mockClient.markEpisodeWatchedBatch(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            episodeKey: 'S1E2',
            seasonNumber: 1,
            episodeNumber: 2,
          ),
        ).called(1);
      });

      test('unmarkEpisodeWatched delegates to client', () async {
        when(
          () => mockClient.unmarkEpisodeWatched(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            episodeKey: 'S1E2',
          ),
        ).thenAnswer((_) async {});

        await repository.unmarkEpisodeWatched(
          uid: 'uid-1',
          profileId: 'default',
          seriesId: '1396',
          episodeKey: 'S1E2',
        );

        verify(
          () => mockClient.unmarkEpisodeWatched(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            episodeKey: 'S1E2',
          ),
        ).called(1);
      });

      test('markSeasonWatched delegates to client', () async {
        when(
          () => mockClient.markSeasonWatchedBatch(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            seasonNumber: '1',
            episodeKeys: ['S1E1', 'S1E2'],
          ),
        ).thenAnswer((_) async {});

        await repository.markSeasonWatched(
          uid: 'uid-1',
          profileId: 'default',
          seriesId: '1396',
          seriesTitle: 'Breaking Bad',
          seasonNumber: '1',
          episodeKeys: ['S1E1', 'S1E2'],
        );

        verify(
          () => mockClient.markSeasonWatchedBatch(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            seasonNumber: '1',
            episodeKeys: ['S1E1', 'S1E2'],
          ),
        ).called(1);
      });

      test('markPreviousEpisodesWatched delegates to client', () async {
        when(
          () => mockClient.markPreviousEpisodesWatchedBatch(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            targetEpisodeKey: 'S1E3',
            previousEpisodeKeysToMark: ['S1E1', 'S1E2'],
          ),
        ).thenAnswer((_) async {});

        await repository.markPreviousEpisodesWatched(
          uid: 'uid-1',
          profileId: 'default',
          seriesId: '1396',
          seriesTitle: 'Breaking Bad',
          targetEpisodeKey: 'S1E3',
          previousEpisodeKeysToMark: ['S1E1', 'S1E2'],
        );

        verify(
          () => mockClient.markPreviousEpisodesWatchedBatch(
            uid: 'uid-1',
            profileId: 'default',
            seriesId: '1396',
            seriesTitle: 'Breaking Bad',
            targetEpisodeKey: 'S1E3',
            previousEpisodeKeysToMark: ['S1E1', 'S1E2'],
          ),
        ).called(1);
      });
    });
  });
}

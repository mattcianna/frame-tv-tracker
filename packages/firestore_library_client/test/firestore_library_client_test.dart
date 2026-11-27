import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseFirestore extends Mock implements FirebaseFirestore;

class _MockWriteBatch extends Mock implements WriteBatch;

class _MockCollectionReference<T> extends Mock
    implements CollectionReference<T>;

class _MockDocumentReference<T> extends Mock implements DocumentReference<T>;

class _MockDocumentSnapshot<T> extends Mock implements DocumentSnapshot<T>;

class _MockQuery<T> extends Mock implements Query<T>;

class _MockQuerySnapshot<T> extends Mock implements QuerySnapshot<T>;

class _MockQueryDocumentSnapshot<T> extends Mock
    implements QueryDocumentSnapshot<T>;

class _FakeDocumentReference extends Fake
    implements DocumentReference<Map<String, dynamic>>;

class _FakeSetOptions extends Fake implements SetOptions;

void main() {
  setUpAll(() {
    registerFallbackValue(_FakeDocumentReference());
    registerFallbackValue(_FakeSetOptions());
    registerFallbackValue(<String, dynamic>{});
  });

  group('FirestoreLibraryClient', () {
    late _MockFirebaseFirestore firestore;
    late _MockWriteBatch batch;
    late _MockCollectionReference<Map<String, dynamic>> usersCollection;
    late _MockDocumentReference<Map<String, dynamic>> userDoc;
    late _MockCollectionReference<Map<String, dynamic>> profilesCollection;
    late _MockDocumentReference<Map<String, dynamic>> profileDoc;
    late _MockDocumentReference<Map<String, dynamic>> defaultProfileDoc;
    late _MockCollectionReference<Map<String, dynamic>> devicesCollection;
    late _MockDocumentReference<Map<String, dynamic>> deviceDoc;
    late _MockCollectionReference<Map<String, dynamic>> libraryCollection;
    late _MockDocumentReference<Map<String, dynamic>> libraryDoc;
    late _MockCollectionReference<Map<String, dynamic>> historyCollection;
    late _MockDocumentReference<Map<String, dynamic>> historyDoc;

    late FirestoreLibraryClient client;

    const uid = 'test-uid-001';
    const profileId = 'profile-001';
    const seriesId = '1396';
    const deviceId = 'device-001';

    setUp(() {
      firestore = _MockFirebaseFirestore();
      batch = _MockWriteBatch();
      usersCollection = _MockCollectionReference<Map<String, dynamic>>();
      userDoc = _MockDocumentReference<Map<String, dynamic>>();
      profilesCollection = _MockCollectionReference<Map<String, dynamic>>();
      profileDoc = _MockDocumentReference<Map<String, dynamic>>();
      defaultProfileDoc = _MockDocumentReference<Map<String, dynamic>>();
      devicesCollection = _MockCollectionReference<Map<String, dynamic>>();
      deviceDoc = _MockDocumentReference<Map<String, dynamic>>();
      libraryCollection = _MockCollectionReference<Map<String, dynamic>>();
      libraryDoc = _MockDocumentReference<Map<String, dynamic>>();
      historyCollection = _MockCollectionReference<Map<String, dynamic>>();
      historyDoc = _MockDocumentReference<Map<String, dynamic>>();

      when(() => firestore.collection('users')).thenReturn(usersCollection);
      when(firestore.batch).thenReturn(batch);
      when(batch.commit).thenAnswer((_) async {});

      when(() => usersCollection.doc(uid)).thenReturn(userDoc);
      when(() => userDoc.collection('profiles')).thenReturn(profilesCollection);
      when(() => userDoc.collection('devices')).thenReturn(devicesCollection);

      when(() => profilesCollection.doc(profileId)).thenReturn(profileDoc);
      when(() => profilesCollection.doc('default'))
          .thenReturn(defaultProfileDoc);
      when(
        () => profilesCollection.doc(
          any(that: isNot(anyOf([profileId, 'default']))),
        ),
      ).thenReturn(profileDoc);
      when(profilesCollection.doc).thenReturn(profileDoc);

      when(() => profileDoc.id).thenReturn(profileId);
      when(() => defaultProfileDoc.id).thenReturn('default');

      when(() => profileDoc.collection('library'))
          .thenReturn(libraryCollection);
      when(() => profileDoc.collection('watch_history'))
          .thenReturn(historyCollection);
      when(() => defaultProfileDoc.collection('library'))
          .thenReturn(libraryCollection);
      when(() => defaultProfileDoc.collection('watch_history'))
          .thenReturn(historyCollection);

      when(() => devicesCollection.doc(deviceId)).thenReturn(deviceDoc);
      when(() => libraryCollection.doc(seriesId)).thenReturn(libraryDoc);
      when(() => historyCollection.doc(any<String>())).thenReturn(historyDoc);
      when(historyCollection.doc).thenReturn(historyDoc);
      when(() => historyDoc.id).thenReturn('mock-hist-event-id');

      client = FirestoreLibraryClient(firestore: firestore);
    });

    group('ensureUserAndDefaultProfile', () {
      test(
        'returns existing profile without overwriting when doc exists',
        () async {
          final userSnapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
          when(() => userSnapshot.exists).thenReturn(true);
          when(() => userSnapshot.id).thenReturn(uid);
          when(userSnapshot.data).thenReturn(<String, dynamic>{
            'uid': uid,
            'email': 'existing@ciannavei.dev',
            'displayName': 'Existing User',
            'uiLocale': 'it',
            'createdAt': Timestamp.now(),
            'updatedAt': Timestamp.now(),
          });
          when(userDoc.get).thenAnswer((_) async => userSnapshot);

          final defaultProfileSnapshot =
              _MockDocumentSnapshot<Map<String, dynamic>>();
          when(() => defaultProfileSnapshot.exists).thenReturn(true);
          when(defaultProfileSnapshot.data)
              .thenReturn(<String, dynamic>{'name': 'Default'});
          when(defaultProfileDoc.get)
              .thenAnswer((_) async => defaultProfileSnapshot);

          final profile = await client.ensureUserAndDefaultProfile(
            uid: uid,
            email: 'new@ciannavei.dev',
          );

          expect(profile.email, equals('existing@ciannavei.dev'));
          expect(profile.displayName, equals('Existing User'));
          expect(profile.uiLocale, equals('it'));
          verify(userDoc.get).called(1);
          verifyNever(() => userDoc.set(any<Map<String, dynamic>>()));
          verifyNever(() => defaultProfileDoc.set(any<Map<String, dynamic>>()));
        },
      );

      test(
        'creates user doc and default profile doc when neither exists',
        () async {
          final userSnapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
          when(() => userSnapshot.exists).thenReturn(false);
          when(userSnapshot.data).thenReturn(null);
          when(userDoc.get).thenAnswer((_) async => userSnapshot);
          when(() => userDoc.set(any<Map<String, dynamic>>()))
              .thenAnswer((_) async {});

          final defaultProfileSnapshot =
              _MockDocumentSnapshot<Map<String, dynamic>>();
          when(() => defaultProfileSnapshot.exists).thenReturn(false);
          when(defaultProfileSnapshot.data).thenReturn(null);
          when(defaultProfileDoc.get)
              .thenAnswer((_) async => defaultProfileSnapshot);
          when(() => defaultProfileDoc.set(any<Map<String, dynamic>>()))
              .thenAnswer((_) async {});

          final profile = await client.ensureUserAndDefaultProfile(
            uid: uid,
            email: 'new@ciannavei.dev',
            displayName: 'New User',
            photoUrl: 'https://example.com/avatar.jpg',
            defaultProfileName: 'Main',
          );

          expect(profile.uid, equals(uid));
          expect(profile.email, equals('new@ciannavei.dev'));
          expect(profile.displayName, equals('New User'));
          expect(profile.activeProfileId, equals('default'));

          verify(() => userDoc.set(any<Map<String, dynamic>>())).called(1);
          verify(
            () => defaultProfileDoc.set(
              any<Map<String, dynamic>>(
                that: isA<Map<String, dynamic>>()
                    .having((m) => m['name'], 'name', 'Main')
                    .having((m) => m['avatarColor'], 'avatarColor', '#B45309')
                    .having((m) => m['avatarIcon'], 'avatarIcon', 'movie')
                    .having((m) => m['isKids'], 'isKids', false),
              ),
            ),
          ).called(1);
        },
      );
    });

    group('getUserProfile & watchUserSettings', () {
      test('getUserProfile returns null if doc does not exist', () async {
        final snapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
        when(() => snapshot.exists).thenReturn(false);
        when(snapshot.data).thenReturn(null);
        when(userDoc.get).thenAnswer((_) async => snapshot);

        final result = await client.getUserProfile(uid);
        expect(result, isNull);
      });

      test('getUserProfile returns UserProfileRecord if doc exists', () async {
        final snapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
        when(() => snapshot.exists).thenReturn(true);
        when(() => snapshot.id).thenReturn(uid);
        when(snapshot.data).thenReturn(<String, dynamic>{
          'uid': uid,
          'email': 'user@example.com',
          'uiLocale': 'en',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });
        when(userDoc.get).thenAnswer((_) async => snapshot);

        final result = await client.getUserProfile(uid);
        expect(result?.uid, equals(uid));
        expect(result?.email, equals('user@example.com'));
      });

      test('watchUserSettings emits null if doc does not exist', () async {
        final snapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
        when(() => snapshot.exists).thenReturn(false);
        when(snapshot.data).thenReturn(null);
        when(userDoc.snapshots).thenAnswer((_) => Stream.value(snapshot));

        expect(client.watchUserSettings(uid), emits(isNull));
      });

      test('watchUserSettings emits UserProfileRecord if doc exists', () async {
        final snapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
        when(() => snapshot.exists).thenReturn(true);
        when(() => snapshot.id).thenReturn(uid);
        when(snapshot.data).thenReturn(<String, dynamic>{
          'uid': uid,
          'email': 'user@example.com',
          'uiLocale': 'it',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });
        when(userDoc.snapshots).thenAnswer((_) => Stream.value(snapshot));

        expect(
          client.watchUserSettings(uid),
          emits(
            isA<UserProfileRecord>()
                .having((u) => u.uid, 'uid', uid)
                .having((u) => u.uiLocale, 'uiLocale', 'it'),
          ),
        );
      });
    });

    group('updateUserSettings & setActiveProfile', () {
      test('updateUserSettings updates fields and server timestamp', () async {
        when(() => userDoc.update(any<Map<String, dynamic>>()))
            .thenAnswer((_) async {});

        await client.updateUserSettings(
          uid: uid,
          displayName: 'Updated Name',
          uiLocale: 'ja',
          watchRegion: 'JP',
          notificationsEnabled: false,
          activeProfileId: 'profile-2',
        );

        verify(
          () => userDoc.update(
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having(
                    (m) => m['displayName'],
                    'displayName',
                    'Updated Name',
                  )
                  .having((m) => m['uiLocale'], 'uiLocale', 'ja')
                  .having((m) => m['watchRegion'], 'watchRegion', 'JP')
                  .having(
                    (m) => m['notificationsEnabled'],
                    'notificationsEnabled',
                    false,
                  )
                  .having(
                    (m) => m['activeProfileId'],
                    'activeProfileId',
                    'profile-2',
                  )
                  .having((m) => m['updatedAt'], 'updatedAt', isNotNull),
            ),
          ),
        ).called(1);
      });

      test('setActiveProfile delegates to updateUserSettings', () async {
        when(() => userDoc.update(any<Map<String, dynamic>>()))
            .thenAnswer((_) async {});

        await client.setActiveProfile(uid: uid, profileId: 'profile-kids');

        verify(
          () => userDoc.update(
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>().having(
                (m) => m['activeProfileId'],
                'activeProfileId',
                'profile-kids',
              ),
            ),
          ),
        ).called(1);
      });
    });

    group('Household Profiles CRUD', () {
      test('watchHouseholdProfiles emits list of profiles', () async {
        final docSnapshot = _MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(() => docSnapshot.id).thenReturn('prof-1');
        when(docSnapshot.data).thenReturn(<String, dynamic>{
          'profileId': 'prof-1',
          'uid': uid,
          'name': 'Matteo',
          'avatarColor': '#B45309',
          'avatarIcon': 'movie',
          'isKids': false,
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });

        final querySnapshot = _MockQuerySnapshot<Map<String, dynamic>>();
        when(() => querySnapshot.docs).thenReturn([docSnapshot]);
        when(profilesCollection.snapshots)
            .thenAnswer((_) => Stream.value(querySnapshot));

        expect(
          client.watchHouseholdProfiles(uid),
          emits(
            isA<List<HouseholdProfileRecord>>()
                .having((l) => l.length, 'length', 1)
                .having((l) => l.first.name, 'name', 'Matteo'),
          ),
        );
      });

      test('getHouseholdProfiles fetches list of profiles', () async {
        final docSnapshot = _MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(() => docSnapshot.id).thenReturn('prof-1');
        when(docSnapshot.data).thenReturn(<String, dynamic>{
          'profileId': 'prof-1',
          'uid': uid,
          'name': 'Matteo',
          'avatarColor': '#B45309',
          'avatarIcon': 'movie',
          'isKids': false,
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });

        final querySnapshot = _MockQuerySnapshot<Map<String, dynamic>>();
        when(() => querySnapshot.docs).thenReturn([docSnapshot]);
        when(profilesCollection.get).thenAnswer((_) async => querySnapshot);

        final result = await client.getHouseholdProfiles(uid);
        expect(result.length, equals(1));
        expect(result.first.name, equals('Matteo'));
      });

      test('getHouseholdProfile returns record or null', () async {
        final docSnapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
        when(() => docSnapshot.exists).thenReturn(true);
        when(() => docSnapshot.id).thenReturn(profileId);
        when(docSnapshot.data).thenReturn(<String, dynamic>{
          'profileId': profileId,
          'uid': uid,
          'name': 'Matteo',
          'avatarColor': '#B45309',
          'avatarIcon': 'movie',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });
        when(profileDoc.get).thenAnswer((_) async => docSnapshot);

        final result = await client.getHouseholdProfile(
          uid: uid,
          profileId: profileId,
        );
        expect(result?.profileId, equals(profileId));
        expect(result?.name, equals('Matteo'));
      });

      test('createHouseholdProfile sets doc with server timestamp', () async {
        when(() => profileDoc.set(any<Map<String, dynamic>>()))
            .thenAnswer((_) async {});

        final result = await client.createHouseholdProfile(
          uid: uid,
          name: 'Partner',
          avatarColor: '#0F766E',
          avatarIcon: 'tv',
          profileId: profileId,
        );

        expect(result.name, equals('Partner'));
        verify(
          () => profileDoc.set(
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having((m) => m['name'], 'name', 'Partner')
                  .having((m) => m['avatarColor'], 'avatarColor', '#0F766E')
                  .having((m) => m['avatarIcon'], 'avatarIcon', 'tv')
                  .having((m) => m['createdAt'], 'createdAt', isNotNull),
            ),
          ),
        ).called(1);
      });

      test('updateHouseholdProfile updates fields', () async {
        when(() => profileDoc.update(any<Map<String, dynamic>>()))
            .thenAnswer((_) async {});

        await client.updateHouseholdProfile(
          uid: uid,
          profileId: profileId,
          name: 'New Name',
          avatarColor: '#FBBF24',
          isKids: true,
        );

        verify(
          () => profileDoc.update(
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having((m) => m['name'], 'name', 'New Name')
                  .having((m) => m['avatarColor'], 'avatarColor', '#FBBF24')
                  .having((m) => m['isKids'], 'isKids', true),
            ),
          ),
        ).called(1);
      });

      test('deleteHouseholdProfile deletes profile doc', () async {
        when(profileDoc.delete).thenAnswer((_) async {});

        await client.deleteHouseholdProfile(uid: uid, profileId: profileId);

        verify(profileDoc.delete).called(1);
      });
    });

    group('Device Tokens', () {
      test('upsertDeviceToken merges token document', () async {
        when(() => deviceDoc.set(any<Map<String, dynamic>>(), any()))
            .thenAnswer((_) async {});

        await client.upsertDeviceToken(
          uid: uid,
          deviceId: deviceId,
          token: 'token-abc',
          platform: 'ios',
          uiLocale: 'it',
        );

        verify(
          () => deviceDoc.set(
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having((m) => m['token'], 'token', 'token-abc')
                  .having((m) => m['platform'], 'platform', 'ios')
                  .having((m) => m['uiLocale'], 'uiLocale', 'it'),
            ),
            any(that: isA<SetOptions>()),
          ),
        ).called(1);
      });

      test('deleteDeviceToken deletes device document', () async {
        when(deviceDoc.delete).thenAnswer((_) async {});

        await client.deleteDeviceToken(uid: uid, deviceId: deviceId);

        verify(deviceDoc.delete).called(1);
      });
    });

    group('Library Operations', () {
      test('watchLibrary queries with optional status filter', () async {
        final query = _MockQuery<Map<String, dynamic>>();
        when(() => libraryCollection.where('status', isEqualTo: 'Watching'))
            .thenReturn(query);

        final docSnapshot = _MockQueryDocumentSnapshot<Map<String, dynamic>>();
        when(() => docSnapshot.id).thenReturn(seriesId);
        when(docSnapshot.data).thenReturn(<String, dynamic>{
          'seriesId': seriesId,
          'uid': uid,
          'profileId': profileId,
          'title': 'Breaking Bad',
          'status': 'Watching',
          'preferredContentLocale': 'en-US',
          'createdAt': Timestamp.now(),
          'updatedAt': Timestamp.now(),
        });

        final querySnapshot = _MockQuerySnapshot<Map<String, dynamic>>();
        when(() => querySnapshot.docs).thenReturn([docSnapshot]);
        when(query.snapshots).thenAnswer((_) => Stream.value(querySnapshot));

        expect(
          client.watchLibrary(
            uid: uid,
            profileId: profileId,
            watchStatus: WatchStatus.watching,
          ),
          emits(
            isA<List<LibrarySeriesRecord>>().having(
              (l) => l.first.title,
              'title',
              'Breaking Bad',
            ),
          ),
        );
      });

      test(
        'watchLibraryEntry & getLibraryEntry return series record',
        () async {
          final snapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
          when(() => snapshot.exists).thenReturn(true);
          when(() => snapshot.id).thenReturn(seriesId);
          when(snapshot.data).thenReturn(<String, dynamic>{
            'seriesId': seriesId,
            'uid': uid,
            'profileId': profileId,
            'title': 'Breaking Bad',
            'status': 'Watching',
            'preferredContentLocale': 'en-US',
            'createdAt': Timestamp.now(),
            'updatedAt': Timestamp.now(),
          });
          when(libraryDoc.get).thenAnswer((_) async => snapshot);
          when(libraryDoc.snapshots).thenAnswer((_) => Stream.value(snapshot));

          final fetched = await client.getLibraryEntry(
            uid: uid,
            profileId: profileId,
            seriesId: seriesId,
          );
          expect(fetched?.title, equals('Breaking Bad'));

          expect(
            client.watchLibraryEntry(
              uid: uid,
              profileId: profileId,
              seriesId: seriesId,
            ),
            emits(isA<LibrarySeriesRecord>()),
          );
        },
      );

      test('upsertLibraryEntry sets new doc when not existing', () async {
        final snapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
        when(() => snapshot.exists).thenReturn(false);
        when(libraryDoc.get).thenAnswer((_) async => snapshot);
        when(() => libraryDoc.set(any<Map<String, dynamic>>()))
            .thenAnswer((_) async {});

        final now = DateTime.now();
        final entry = LibrarySeriesRecord(
          seriesId: seriesId,
          uid: uid,
          profileId: profileId,
          title: 'Breaking Bad',
          status: 'Watching',
          preferredContentLocale: 'en-US',
          seriesStatus: 'Returning Series',
          nextAirDate: '2026-12-01',
          nextAirLabel: 'S1E3',
          addedAt: now,
          updatedAt: now,
        );

        await client.upsertLibraryEntry(
          uid: uid,
          profileId: profileId,
          entry: entry,
        );

        verify(
          () => libraryDoc.set(
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having(
                    (m) => m['seriesStatus'],
                    'seriesStatus',
                    'Returning Series',
                  )
                  .having((m) => m['nextAirLabel'], 'nextAirLabel', 'S1E3'),
            ),
          ),
        ).called(1);
      });

      test('upsertLibraryEntry updates mutable fields when existing', () async {
        final snapshot = _MockDocumentSnapshot<Map<String, dynamic>>();
        when(() => snapshot.exists).thenReturn(true);
        when(libraryDoc.get).thenAnswer((_) async => snapshot);
        when(() => libraryDoc.update(any<Map<String, dynamic>>()))
            .thenAnswer((_) async {});

        final now = DateTime.now();
        final entry = LibrarySeriesRecord(
          seriesId: seriesId,
          uid: uid,
          profileId: profileId,
          title: 'Breaking Bad (Updated)',
          status: 'Completed',
          preferredContentLocale: 'en-US',
          seriesStatus: 'Ended',
          nextAirLabel: 'S5E16',
          addedAt: now,
          updatedAt: now,
        );

        await client.upsertLibraryEntry(
          uid: uid,
          profileId: profileId,
          entry: entry,
        );

        verify(
          () => libraryDoc.update(
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having((m) => m['title'], 'title', 'Breaking Bad (Updated)')
                  .having((m) => m['status'], 'status', 'Completed')
                  .having((m) => m['seriesStatus'], 'seriesStatus', 'Ended')
                  .having((m) => m['nextAirLabel'], 'nextAirLabel', 'S5E16'),
            ),
          ),
        ).called(1);
      });

      test('updateWatchStatus updates status string', () async {
        when(() => libraryDoc.update(any<Map<String, dynamic>>()))
            .thenAnswer((_) async {});

        await client.updateWatchStatus(
          uid: uid,
          profileId: profileId,
          seriesId: seriesId,
          status: WatchStatus.completed,
        );

        verify(
          () => libraryDoc.update(
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>().having(
                (m) => m['status'],
                'status',
                'Completed',
              ),
            ),
          ),
        ).called(1);
      });

      test('removeLibraryEntry deletes document', () async {
        when(libraryDoc.delete).thenAnswer((_) async {});

        await client.removeLibraryEntry(
          uid: uid,
          profileId: profileId,
          seriesId: seriesId,
        );

        verify(libraryDoc.delete).called(1);
      });
    });

    group('Episode Tracking & Watch History Operations', () {
      test(
        'watchHistory and getWatchHistory query history collection',
        () async {
          final query = _MockQuery<Map<String, dynamic>>();
          when(() => historyCollection.orderBy('timestamp', descending: true))
              .thenReturn(query);
          when(() => query.limit(50)).thenReturn(query);

          final docSnapshot =
              _MockQueryDocumentSnapshot<Map<String, dynamic>>();
          when(() => docSnapshot.id).thenReturn('evt-1');
          when(docSnapshot.data).thenReturn(<String, dynamic>{
            'eventId': 'evt-1',
            'uid': uid,
            'profileId': profileId,
            'seriesId': seriesId,
            'seriesTitle': 'Breaking Bad',
            'actionType': 'episode_watched',
            'episodeKeys': ['S1E1'],
            'episodesCount': 1,
            'timestamp': Timestamp.now(),
          });

          final querySnapshot = _MockQuerySnapshot<Map<String, dynamic>>();
          when(() => querySnapshot.docs).thenReturn([docSnapshot]);
          when(query.snapshots).thenAnswer((_) => Stream.value(querySnapshot));
          when(query.get).thenAnswer((_) async => querySnapshot);

          final streamResult = client.watchHistory(
            uid: uid,
            profileId: profileId,
          );
          expect(
            streamResult,
            emits(
              isA<List<WatchHistoryRecord>>().having(
                (l) => l.first.eventId,
                'eventId',
                'evt-1',
              ),
            ),
          );

          final getResult = await client.getWatchHistory(
            uid: uid,
            profileId: profileId,
          );
          expect(getResult.length, equals(1));
          expect(getResult.first.eventId, equals('evt-1'));
        },
      );

      test('markEpisodeWatchedBatch commits batch with library and history '
          'update', () async {
        await client.markEpisodeWatchedBatch(
          uid: uid,
          profileId: profileId,
          seriesId: seriesId,
          seriesTitle: 'Breaking Bad',
          episodeKey: 'S1E1',
          posterPath: '/bb.jpg',
          seasonNumber: 1,
          episodeNumber: 1,
        );

        verify(
          () => batch.update(
            libraryDoc,
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having(
                    (m) => m['lastWatchedEpisode'],
                    'lastWatchedEpisode',
                    'S1E1',
                  )
                  .having(
                    (m) => m['lastWatchedSeasonNumber'],
                    'seasonNumber',
                    1,
                  )
                  .having(
                    (m) => m['lastWatchedEpisodeNumber'],
                    'episodeNumber',
                    1,
                  ),
            ),
          ),
        ).called(1);

        verify(
          () => batch.set(
            historyDoc,
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having(
                    (m) => m['actionType'],
                    'actionType',
                    'episode_watched',
                  )
                  .having((m) => m['episodeKeys'], 'episodeKeys', ['S1E1'])
                  .having((m) => m['seasonNumber'], 'seasonNumber', isNull)
                  .having((m) => m['episodesCount'], 'episodesCount', 1),
            ),
          ),
        ).called(1);

        verify(batch.commit).called(1);
      });

      test(
        'unmarkEpisodeWatched removes episode key from watchedEpisodes',
        () async {
          when(() => libraryDoc.update(any<Map<String, dynamic>>()))
              .thenAnswer((_) async {});

          await client.unmarkEpisodeWatched(
            uid: uid,
            profileId: profileId,
            seriesId: seriesId,
            episodeKey: 'S1E1',
          );

          verify(
            () => libraryDoc.update(
              any<Map<String, dynamic>>(
                that: isA<Map<String, dynamic>>().having(
                  (m) => m['watchedEpisodes'],
                  'watchedEpisodes',
                  isNotNull,
                ),
              ),
            ),
          ).called(1);
        },
      );

      test(
        'markSeasonWatchedBatch updates seasons, episodes and writes history',
        () async {
          final episodeKeys = List.generate(10, (i) => 'S1E${i + 1}');

          await client.markSeasonWatchedBatch(
            uid: uid,
            profileId: profileId,
            seriesId: seriesId,
            seriesTitle: 'Breaking Bad',
            seasonNumber: '1',
            episodeKeys: episodeKeys,
            lastEpisodeKey: 'S1E10',
            lastSeasonNumber: 1,
            lastEpisodeNumber: 10,
          );

          verify(
            () => batch.update(
              libraryDoc,
              any<Map<String, dynamic>>(
                that: isA<Map<String, dynamic>>()
                    .having(
                      (m) => m['lastWatchedEpisode'],
                      'lastWatchedEpisode',
                      'S1E10',
                    )
                    .having(
                      (m) => m['lastWatchedSeasonNumber'],
                      'seasonNumber',
                      1,
                    )
                    .having(
                      (m) => m['lastWatchedEpisodeNumber'],
                      'episodeNumber',
                      10,
                    ),
              ),
            ),
          ).called(1);

          verify(
            () => batch.set(
              historyDoc,
              any<Map<String, dynamic>>(
                that: isA<Map<String, dynamic>>()
                    .having(
                      (m) => m['actionType'],
                      'actionType',
                      'season_watched',
                    )
                    .having((m) => m['seasonNumber'], 'seasonNumber', '1')
                    .having((m) => m['episodesCount'], 'episodesCount', 10),
              ),
            ),
          ).called(1);

          verify(batch.commit).called(1);
        },
      );

      test(
        'markPreviousEpisodesWatchedBatch handles empty list cleanly',
        () async {
          await client.markPreviousEpisodesWatchedBatch(
            uid: uid,
            profileId: profileId,
            seriesId: seriesId,
            seriesTitle: 'Breaking Bad',
            targetEpisodeKey: 'S1E5',
            previousEpisodeKeysToMark: const [],
          );

          verifyNever(() => batch.commit());
        },
      );

      test('markPreviousEpisodesWatchedBatch updates library and chunks '
          'history events', () async {
        final episodeKeys = List.generate(5, (i) => 'S1E${i + 1}');

        await client.markPreviousEpisodesWatchedBatch(
          uid: uid,
          profileId: profileId,
          seriesId: seriesId,
          seriesTitle: 'Breaking Bad',
          targetEpisodeKey: 'S1E5',
          previousEpisodeKeysToMark: episodeKeys,
          targetSeasonNumber: 1,
          targetEpisodeNumber: 5,
        );

        verify(
          () => batch.update(
            libraryDoc,
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having(
                    (m) => m['lastWatchedEpisode'],
                    'lastWatchedEpisode',
                    'S1E5',
                  )
                  .having(
                    (m) => m['lastWatchedSeasonNumber'],
                    'seasonNumber',
                    1,
                  )
                  .having(
                    (m) => m['lastWatchedEpisodeNumber'],
                    'episodeNumber',
                    5,
                  ),
            ),
          ),
        ).called(1);

        verify(
          () => batch.set(
            historyDoc,
            any<Map<String, dynamic>>(
              that: isA<Map<String, dynamic>>()
                  .having(
                    (m) => m['actionType'],
                    'actionType',
                    'bulk_previous_watched',
                  )
                  .having((m) => m['episodesCount'], 'episodesCount', 5),
            ),
          ),
        ).called(1);

        verify(batch.commit).called(1);
      });
    });
  });
}

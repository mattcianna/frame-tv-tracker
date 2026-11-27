import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:frame_cache_client/frame_cache_client.dart';
import 'package:test/test.dart';

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('CacheEntry', () {
    final now = DateTime.utc(2026, 11, 25, 12);

    test('supports value equality and hashCode', () {
      final entry1 = CacheEntry<String>(
        payloadJson: '{"id":"show-1"}',
        cachedAt: now,
        isExpired: false,
        data: '{"id":"show-1"}',
      );
      final entry2 = CacheEntry<String>(
        payloadJson: '{"id":"show-1"}',
        cachedAt: now,
        isExpired: false,
        data: '{"id":"show-1"}',
      );
      final differentPayload = entry1.copyWith(payloadJson: '{"id":"show-2"}');
      final differentTime = entry1.copyWith(
        cachedAt: now.add(const Duration(minutes: 1)),
      );
      final differentExpired = entry1.copyWith(isExpired: true);
      final differentData = CacheEntry<String>(
        payloadJson: '{"id":"show-1"}',
        cachedAt: now,
        isExpired: false,
        data: 'different',
      );

      expect(entry1, equals(entry2));
      expect(entry1.hashCode, equals(entry2.hashCode));
      expect(entry1 == entry1, isTrue);
      expect(entry1, isNot(equals(Object())));
      expect(entry1, isNot(equals(differentPayload)));
      expect(entry1, isNot(equals(differentTime)));
      expect(entry1, isNot(equals(differentExpired)));
      expect(entry1, isNot(equals(differentData)));
    });

    test('updatedAt is an alias for cachedAt', () {
      final entry = CacheEntry<String>(
        payloadJson: '{"id":"1"}',
        cachedAt: now,
        isExpired: false,
      );
      expect(entry.updatedAt, equals(now));
      expect(entry.cachedAt, equals(now));
    });

    test('copyWith preserves unchanged properties', () {
      final entry = CacheEntry<String>(
        payloadJson: '{"id":"1"}',
        cachedAt: now,
        isExpired: false,
      );

      final copy = entry.copyWith();
      expect(copy.payloadJson, equals(entry.payloadJson));
      expect(copy.cachedAt, equals(entry.cachedAt));
      expect(copy.isExpired, equals(entry.isExpired));
      expect(copy.data, equals(entry.data));
    });

    test('toString includes relevant fields', () {
      final entry = CacheEntry<String>(
        payloadJson: '{"id":"1"}',
        cachedAt: now,
        isExpired: false,
      );

      expect(entry.toString(), contains('CacheEntry<String>'));
      expect(entry.toString(), contains('{"id":"1"}'));
      expect(entry.toString(), contains('isExpired: false'));
    });
  });

  group('SavedAccountRecord', () {
    final now = DateTime.utc(2026, 11, 25, 14, 30);

    test('supports value equality and hashCode', () {
      final record1 = SavedAccountRecord(
        uid: 'uid-1',
        email: 'user@example.com',
        providerId: 'password',
        lastSignedInAt: now,
        displayName: 'Test User',
        photoUrl: 'https://example.com/photo.png',
      );
      final record2 = SavedAccountRecord(
        uid: 'uid-1',
        email: 'user@example.com',
        providerId: 'password',
        lastSignedInAt: now,
        displayName: 'Test User',
        photoUrl: 'https://example.com/photo.png',
      );
      final differentUid = record1.copyWith(uid: 'uid-2');
      final differentEmail = record1.copyWith(email: 'other@example.com');
      final differentProvider = record1.copyWith(providerId: 'google.com');
      final differentTime = record1.copyWith(
        lastSignedInAt: now.add(const Duration(minutes: 5)),
      );
      final differentName = record1.copyWith(displayName: 'Other');
      final differentPhoto = record1.copyWith(photoUrl: 'https://other.png');

      expect(record1, equals(record2));
      expect(record1.hashCode, equals(record2.hashCode));
      expect(record1 == record1, isTrue);
      expect(record1, isNot(equals(Object())));
      expect(record1, isNot(equals(differentUid)));
      expect(record1, isNot(equals(differentEmail)));
      expect(record1, isNot(equals(differentProvider)));
      expect(record1, isNot(equals(differentTime)));
      expect(record1, isNot(equals(differentName)));
      expect(record1, isNot(equals(differentPhoto)));
    });

    test('supports fromJson and toJson round-trip serialization', () {
      final record = SavedAccountRecord(
        uid: 'uid-42',
        email: 'dev@frame.app',
        providerId: 'google.com',
        lastSignedInAt: now,
        displayName: 'Frame Dev',
        photoUrl: 'https://frame.app/avatar.jpg',
      );

      final json = record.toJson();
      expect(json['uid'], equals('uid-42'));
      expect(json['email'], equals('dev@frame.app'));
      expect(json['providerId'], equals('google.com'));
      expect(json['displayName'], equals('Frame Dev'));
      expect(json['photoUrl'], equals('https://frame.app/avatar.jpg'));
      expect(json['lastSignedInAt'], equals(now.toIso8601String()));

      final parsed = SavedAccountRecord.fromJson(json);
      expect(parsed, equals(record));
    });

    test('copyWith preserves unchanged properties', () {
      final record = SavedAccountRecord(
        uid: 'uid-1',
        email: 'test@tvtracker.local',
        providerId: 'password',
        lastSignedInAt: now,
      );

      final copy = record.copyWith();
      expect(copy.uid, equals(record.uid));
      expect(copy.email, equals(record.email));
      expect(copy.providerId, equals(record.providerId));
      expect(copy.lastSignedInAt, equals(record.lastSignedInAt));
      expect(copy.displayName, isNull);
      expect(copy.photoUrl, isNull);
    });

    test('toString includes relevant fields', () {
      final record = SavedAccountRecord(
        uid: 'uid-1',
        email: 'test@tvtracker.local',
        providerId: 'password',
        lastSignedInAt: now,
      );

      expect(record.toString(), contains('SavedAccountRecord'));
      expect(record.toString(), contains('uid-1'));
      expect(record.toString(), contains('test@tvtracker.local'));
    });
  });

  group('FrameCacheDatabase', () {
    test('uses DateTime.now when clock is not provided', () async {
      final db = FrameCacheDatabase(NativeDatabase.memory());
      final time = db.clock();
      expect(time.difference(DateTime.now()).inSeconds.abs(), lessThan(5));
      expect(db.schemaVersion, equals(1));
      await db.close();
    });
  });

  group('FrameCacheClient', () {
    late DateTime currentTime;
    late FrameCacheClient client;

    DateTime testClock() => currentTime;

    setUp(() {
      currentTime = DateTime.utc(2026, 11, 25, 10);
      client = FrameCacheClient(NativeDatabase.memory(), clock: testClock);
    });

    tearDown(() async {
      await client.close();
    });

    test('exposes database, clock, and default TTLs', () {
      expect(client.database, isA<FrameCacheDatabase>());
      expect(client.clock, isNotNull);
      expect(client.showTtl, equals(const Duration(hours: 24)));
      expect(client.seasonTtl, equals(const Duration(minutes: 30)));
      expect(client.animeTtl, equals(const Duration(hours: 24)));
    });

    test(
      'fromDatabase constructor creates client with injected database',
      () async {
        final db = FrameCacheDatabase(
          NativeDatabase.memory(),
          clock: testClock,
        );
        final customClient = FrameCacheClient.fromDatabase(db);
        expect(customClient.clock(), equals(currentTime));
        await customClient.close();
      },
    );

    test('formatSeasonCacheKey produces canonical format', () {
      expect(
        FrameCacheClient.formatSeasonCacheKey('1396', 1, 'en-US'),
        equals('1396_S1_en-US'),
      );
      expect(
        FrameCacheClient.formatSeasonCacheKey('95396', 2),
        equals('95396_S2_en'),
      );
    });

    group('CachedShows', () {
      test('getShow returns null for missing entry', () async {
        final result = await client.getShow('missing-id');
        expect(result, isNull);
      });

      test('upsertShow stores entry and getShow retrieves it fresh', () async {
        const seriesId = '1396';
        const payload = '{"id":"1396","name":"Breaking Bad"}';

        await client.upsertShow(seriesId, payload, locale: 'en-US');
        final entry = await client.getShow(seriesId, locale: 'en-US');

        expect(entry, isNotNull);
        expect(entry!.payloadJson, equals(payload));
        expect(entry.data, equals(payload));
        expect(entry.cachedAt, equals(currentTime));
        expect(entry.isExpired, isFalse);
      });

      test('getShow with locale mismatch returns null', () async {
        const seriesId = '1396';
        await client.upsertShow(
          seriesId,
          '{"name":"Breaking Bad"}',
          locale: 'en-US',
        );

        final entry = await client.getShow(seriesId, locale: 'it-IT');
        expect(entry, isNull);

        final matching = await client.getShow(seriesId, locale: 'en-US');
        expect(matching, isNotNull);

        final withoutLocaleCheck = await client.getShow(seriesId);
        expect(withoutLocaleCheck, isNotNull);
      });

      test(
        'upsertShow updates existing entry and refreshes timestamp',
        () async {
          const seriesId = '1396';
          await client.upsertShow(seriesId, '{"v":1}');

          currentTime = currentTime.add(const Duration(hours: 2));
          await client.upsertShow(seriesId, '{"v":2}');

          final entry = await client.getShow(seriesId);
          expect(entry, isNotNull);
          expect(entry!.payloadJson, equals('{"v":2}'));
          expect(entry.cachedAt, equals(currentTime));
        },
      );

      test('getShow flags entry as expired after 24 hours', () async {
        const seriesId = '95396';
        await client.upsertShow(seriesId, '{"name":"Severance"}');

        // Advance clock by 23 hours and 59 minutes: fresh
        currentTime = currentTime.add(const Duration(hours: 23, minutes: 59));
        var entry = await client.getShow(seriesId);
        expect(entry!.isExpired, isFalse);

        // Advance clock to 24 hours: expired
        currentTime = currentTime.add(const Duration(minutes: 1));
        entry = await client.getShow(seriesId);
        expect(entry!.isExpired, isTrue);
        expect(entry.payloadJson, equals('{"name":"Severance"}'));
      });

      test('upsertShows batches multiple entries', () async {
        await client.upsertShows({});

        final entries = {
          '1396': '{"id":"1396"}',
          '95396': '{"id":"95396"}',
          '209867': '{"id":"209867"}',
        };

        await client.upsertShows(entries);

        for (final entry in entries.entries) {
          final cached = await client.getShow(entry.key);
          expect(cached, isNotNull);
          expect(cached!.payloadJson, equals(entry.value));
        }
      });

      test('invalidateShow removes specific show', () async {
        await client.upsertShow('1396', '{"name":"Breaking Bad"}');
        await client.upsertShow('95396', '{"name":"Severance"}');

        final deleted = await client.invalidateShow('1396');
        expect(deleted, equals(1));

        expect(await client.getShow('1396'), isNull);
        expect(await client.getShow('95396'), isNotNull);
      });
    });

    group('CachedSeasons', () {
      test('getSeason returns null for missing entry', () async {
        final result = await client.getSeason('1396', 1);
        expect(result, isNull);
      });

      test('upsertSeason stores entry and getSeason retrieves it', () async {
        const seriesId = '1396';
        const payload = '{"season_number":1,"episodes":[{"episode_number":1}]}';

        await client.upsertSeason(seriesId, 1, payload, locale: 'en-US');
        final entry = await client.getSeason(seriesId, 1, locale: 'en-US');

        expect(entry, isNotNull);
        expect(entry!.payloadJson, equals(payload));
        expect(entry.data, equals(payload));
        expect(entry.isExpired, isFalse);
        expect(entry.cachedAt, equals(currentTime));
      });

      test('isolates seasons by seriesId, seasonNumber, and locale', () async {
        await client.upsertSeason('1396', 1, '{"s":1,"l":"en"}');
        await client.upsertSeason('1396', 1, '{"s":1,"l":"it"}', locale: 'it');
        await client.upsertSeason('1396', 2, '{"s":2,"l":"en"}');

        final s1En = await client.getSeason('1396', 1);
        final s1It = await client.getSeason('1396', 1, locale: 'it');
        final s2En = await client.getSeason('1396', 2);
        final s3En = await client.getSeason('1396', 3);

        expect(s1En?.payloadJson, equals('{"s":1,"l":"en"}'));
        expect(s1It?.payloadJson, equals('{"s":1,"l":"it"}'));
        expect(s2En?.payloadJson, equals('{"s":2,"l":"en"}'));
        expect(s3En, isNull);
      });

      test('flags season as expired after 30 minutes', () async {
        await client.upsertSeason('1396', 1, '{"s":1}');

        currentTime = currentTime.add(const Duration(minutes: 29));
        var entry = await client.getSeason('1396', 1);
        expect(entry!.isExpired, isFalse);

        currentTime = currentTime.add(const Duration(minutes: 1));
        entry = await client.getSeason('1396', 1);
        expect(entry!.isExpired, isTrue);
        expect(entry.payloadJson, equals('{"s":1}'));
      });

      test('invalidateSeason removes specific season', () async {
        await client.upsertSeason('1396', 1, '{"s":1}');
        await client.upsertSeason('1396', 2, '{"s":2}');

        final deleted = await client.invalidateSeason('1396', 1);
        expect(deleted, equals(1));

        expect(await client.getSeason('1396', 1), isNull);
        expect(await client.getSeason('1396', 2), isNotNull);
      });

      test('invalidateSeasonsForShow removes all seasons for show', () async {
        await client.upsertSeason('1396', 1, '{"s":1}');
        await client.upsertSeason('1396', 2, '{"s":2}');
        await client.upsertSeason('95396', 1, '{"s":1}');

        final deleted = await client.invalidateSeasonsForShow('1396');
        expect(deleted, equals(2));

        expect(await client.getSeason('1396', 1), isNull);
        expect(await client.getSeason('1396', 2), isNull);
        expect(await client.getSeason('95396', 1), isNotNull);
      });
    });

    group('CachedAnimeEnrichments', () {
      test('getAnimeEnrichment returns null for missing entry', () async {
        final result = await client.getAnimeEnrichment('209867');
        expect(result, isNull);
      });

      test('upsertAnimeEnrichment stores and retrieves fresh entry', () async {
        const seriesId = '209867';
        const payload = '{"anilistId":154587,"format":"TV"}';

        await client.upsertAnimeEnrichment(seriesId, payload);
        final entry = await client.getAnimeEnrichment(seriesId);

        expect(entry, isNotNull);
        expect(entry!.payloadJson, equals(payload));
        expect(entry.data, equals(payload));
        expect(entry.isExpired, isFalse);
        expect(entry.cachedAt, equals(currentTime));
      });

      test('flags anime enrichment as expired after 24 hours', () async {
        const seriesId = '209867';
        await client.upsertAnimeEnrichment(seriesId, '{"anilistId":154587}');

        currentTime = currentTime.add(const Duration(hours: 23, minutes: 59));
        var entry = await client.getAnimeEnrichment(seriesId);
        expect(entry!.isExpired, isFalse);

        currentTime = currentTime.add(const Duration(minutes: 1));
        entry = await client.getAnimeEnrichment(seriesId);
        expect(entry!.isExpired, isTrue);
      });

      test('invalidateAnimeEnrichment removes entry', () async {
        await client.upsertAnimeEnrichment('209867', '{"anilistId":154587}');
        await client.upsertAnimeEnrichment('240411', '{"anilistId":171018}');

        final deleted = await client.invalidateAnimeEnrichment('209867');
        expect(deleted, equals(1));

        expect(await client.getAnimeEnrichment('209867'), isNull);
        expect(await client.getAnimeEnrichment('240411'), isNotNull);
      });
    });

    group('SavedAccounts CRUD', () {
      test('getSavedAccounts returns empty list initially', () async {
        final accounts = await client.getSavedAccounts();
        expect(accounts, isEmpty);
      });

      test(
        'upsertSavedAccount inserts and getSavedAccount retrieves it',
        () async {
          final account = SavedAccountRecord(
            uid: 'uid-1',
            email: 'test@tvtracker.local',
            displayName: 'Matteo',
            photoUrl: 'https://example.com/matteo.png',
            providerId: 'password',
            lastSignedInAt: currentTime,
          );

          await client.upsertSavedAccount(account);

          final retrieved = await client.getSavedAccount('uid-1');
          expect(retrieved, equals(account));
        },
      );

      test(
        'getSavedAccounts returns accounts ordered by lastSignedInAt DESC',
        () async {
          final account1 = SavedAccountRecord(
            uid: 'uid-1',
            email: 'user1@example.com',
            providerId: 'password',
            lastSignedInAt: currentTime,
          );
          final account2 = SavedAccountRecord(
            uid: 'uid-2',
            email: 'user2@example.com',
            providerId: 'google.com',
            lastSignedInAt: currentTime.add(const Duration(hours: 1)),
          );
          final account3 = SavedAccountRecord(
            uid: 'uid-3',
            email: 'user3@example.com',
            providerId: 'password',
            lastSignedInAt: currentTime.subtract(const Duration(hours: 1)),
          );

          await client.upsertSavedAccount(account1);
          await client.upsertSavedAccount(account2);
          await client.upsertSavedAccount(account3);

          final accounts = await client.getSavedAccounts();
          expect(accounts.length, equals(3));
          expect(accounts[0].uid, equals('uid-2'));
          expect(accounts[1].uid, equals('uid-1'));
          expect(accounts[2].uid, equals('uid-3'));
        },
      );

      test('watchSavedAccounts emits updates reactively', () async {
        final account = SavedAccountRecord(
          uid: 'stream-uid-1',
          email: 'stream@example.com',
          providerId: 'password',
          lastSignedInAt: currentTime,
        );

        unawaited(
          expectLater(
            client.watchSavedAccounts(),
            emitsInOrder([
              isEmpty,
              [account],
            ]),
          ),
        );

        // Allow initial empty emission to register
        await Future<void>.delayed(Duration.zero);
        await client.upsertSavedAccount(account);
      });

      test('upsertSavedAccount updates existing account', () async {
        final initial = SavedAccountRecord(
          uid: 'uid-1',
          email: 'old@example.com',
          displayName: 'Old Name',
          providerId: 'password',
          lastSignedInAt: currentTime,
        );
        await client.upsertSavedAccount(initial);

        final updated = SavedAccountRecord(
          uid: 'uid-1',
          email: 'new@example.com',
          displayName: 'New Name',
          photoUrl: 'https://avatar.png',
          providerId: 'google.com',
          lastSignedInAt: currentTime.add(const Duration(minutes: 30)),
        );
        await client.upsertSavedAccount(updated);

        final retrieved = await client.getSavedAccount('uid-1');
        expect(retrieved, equals(updated));
        final all = await client.getSavedAccounts();
        expect(all.length, equals(1));
      });

      test('removeSavedAccount deletes specific account', () async {
        final account = SavedAccountRecord(
          uid: 'uid-1',
          email: 'test@example.com',
          providerId: 'password',
          lastSignedInAt: currentTime,
        );
        await client.upsertSavedAccount(account);

        final deleted = await client.removeSavedAccount('uid-1');
        expect(deleted, equals(1));

        expect(await client.getSavedAccount('uid-1'), isNull);
        expect(await client.getSavedAccounts(), isEmpty);
      });
    });

    group('Pruning and Cleanup', () {
      test(
        'pruneExpired deletes expired shows, seasons, and anime enrichments',
        () async {
          await client.upsertShow('show-old', '{"s":"old"}');
          await client.upsertSeason('show-old', 1, '{"s":1}');
          await client.upsertAnimeEnrichment('show-old', '{"a":"old"}');

          // Advance 1 hour: season expires (TTL 30m), show & anime stay fresh
          currentTime = currentTime.add(const Duration(hours: 1));
          await client.upsertShow('show-fresh', '{"s":"fresh"}');
          await client.upsertSeason('show-fresh', 1, '{"s":1}');
          await client.upsertAnimeEnrichment('show-fresh', '{"a":"fresh"}');

          // Advance 24 more hours: show-old, anime-old, and season-fresh expire
          currentTime = currentTime.add(const Duration(hours: 24));

          // Add persistent saved account
          await client.upsertSavedAccount(
            SavedAccountRecord(
              uid: 'saved-uid',
              email: 'saved@example.com',
              providerId: 'password',
              lastSignedInAt: currentTime.subtract(const Duration(days: 30)),
            ),
          );

          final pruned = await client.pruneExpired();
          expect(pruned, greaterThanOrEqualTo(4));

          expect(await client.getShow('show-old'), isNull);
          expect(await client.getSeason('show-old', 1), isNull);
          expect(await client.getAnimeEnrichment('show-old'), isNull);
          expect(await client.getSeason('show-fresh', 1), isNull);

          // Saved account must NOT be pruned
          expect(await client.getSavedAccount('saved-uid'), isNotNull);
        },
      );

      test('pruneExpired supports custom duration overrides', () async {
        await client.upsertShow('show-1', '{"s":"1"}');
        await client.upsertSeason('show-1', 1, '{"s":1}');
        await client.upsertAnimeEnrichment('show-1', '{"a":"1"}');

        currentTime = currentTime.add(const Duration(minutes: 10));

        var pruned = await client.pruneExpired();
        expect(pruned, equals(0));

        pruned = await client.pruneExpired(
          showTtl: const Duration(minutes: 5),
          seasonTtl: const Duration(minutes: 5),
          animeTtl: const Duration(minutes: 5),
        );
        expect(pruned, equals(3));
        expect(await client.getShow('show-1'), isNull);
        expect(await client.getSeason('show-1', 1), isNull);
        expect(await client.getAnimeEnrichment('show-1'), isNull);
      });

      test(
        'clearCache removes only cached shows, seasons, and anime',
        () async {
          await client.upsertShow('1396', '{"s":1}');
          await client.upsertSeason('1396', 1, '{"s":1}');
          await client.upsertAnimeEnrichment('209867', '{"a":1}');
          await client.upsertSavedAccount(
            SavedAccountRecord(
              uid: 'uid-persist',
              email: 'persist@example.com',
              providerId: 'password',
              lastSignedInAt: currentTime,
            ),
          );

          await client.clearCache();

          expect(await client.getShow('1396'), isNull);
          expect(await client.getSeason('1396', 1), isNull);
          expect(await client.getAnimeEnrichment('209867'), isNull);
          expect(await client.getSavedAccount('uid-persist'), isNotNull);
        },
      );

      test('clearAll removes all rows across all tables', () async {
        await client.upsertShow('1396', '{"s":1}');
        await client.upsertSeason('1396', 1, '{"s":1}');
        await client.upsertAnimeEnrichment('209867', '{"a":1}');
        await client.upsertSavedAccount(
          SavedAccountRecord(
            uid: 'uid-persist',
            email: 'persist@example.com',
            providerId: 'password',
            lastSignedInAt: currentTime,
          ),
        );

        await client.clearAll();

        expect(await client.getShow('1396'), isNull);
        expect(await client.getSeason('1396', 1), isNull);
        expect(await client.getAnimeEnrichment('209867'), isNull);
        expect(await client.getSavedAccount('uid-persist'), isNull);
      });
    });
  });
}

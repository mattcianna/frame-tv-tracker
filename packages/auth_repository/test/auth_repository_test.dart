import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:firebase_auth_client/firebase_auth_client.dart' as client;
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_cache_client/frame_cache_client.dart';
import 'package:mocktail/mocktail.dart';

class _MockFirebaseAuthClient extends Mock implements client.FirebaseAuthClient;

class _MockFrameCacheClient extends Mock implements FrameCacheClient;

void main() {
  setUpAll(() {
    registerFallbackValue(
      SavedAccountRecord(
        uid: 'fallback',
        email: 'fallback@example.com',
        providerId: 'password',
        lastSignedInAt: DateTime.utc(2026),
      ),
    );
  });

  group('AuthRepository', () {
    late client.FirebaseAuthClient mockAuthClient;
    late FrameCacheClient mockCacheClient;
    late AuthRepository repository;

    const testClientUser = client.AuthClientUser(
      uid: 'uid-123',
      email: 'user@example.com',
      displayName: 'Example User',
      photoUrl: 'https://example.com/p.jpg',
    );

    setUp(() {
      mockAuthClient = _MockFirebaseAuthClient();
      mockCacheClient = _MockFrameCacheClient();
      repository = AuthRepository(
        authClient: mockAuthClient,
        cacheClient: mockCacheClient,
      );

      when(() => mockCacheClient.upsertSavedAccount(any()))
          .thenAnswer((_) async {});
    });

    test('can be instantiated with authClient', () {
      expect(
        AuthRepository(
          authClient: mockAuthClient,
          cacheClient: mockCacheClient,
        ),
        isNotNull,
      );
    });

    test('attempts to instantiate default client when none provided', () {
      expect(AuthRepository.new, throwsA(isA<Exception>()));
    });

    group('user', () {
      test(
        'emits AppUser and auto-upserts to cache when authenticated',
        () async {
          final controller = StreamController<client.AuthClientUser?>();
          when(() => mockAuthClient.user).thenAnswer((_) => controller.stream);

          final emission = repository.user.first;
          controller.add(testClientUser);

          final result = await emission;
          expect(
            result,
            equals(
              const AppUser(
                uid: 'uid-123',
                email: 'user@example.com',
                displayName: 'Example User',
                photoUrl: 'https://example.com/p.jpg',
              ),
            ),
          );

          verify(() => mockCacheClient.upsertSavedAccount(any())).called(1);
          await controller.close();
        },
      );

      test('emits AppUser.empty when client user is null or empty', () async {
        final controller = StreamController<client.AuthClientUser?>();
        when(() => mockAuthClient.user).thenAnswer((_) => controller.stream);

        final emission = repository.user.first;
        controller.add(client.AuthClientUser.empty);

        final result = await emission;
        expect(result, equals(AppUser.empty));
        verifyNever(() => mockCacheClient.upsertSavedAccount(any()));
        await controller.close();
      });
    });

    group('currentUser', () {
      test('returns AppUser when client has user', () {
        when(() => mockAuthClient.currentUser).thenReturn(testClientUser);
        expect(
          repository.currentUser,
          equals(
            const AppUser(
              uid: 'uid-123',
              email: 'user@example.com',
              displayName: 'Example User',
              photoUrl: 'https://example.com/p.jpg',
            ),
          ),
        );
      });

      test('returns AppUser.empty when client has null user', () {
        when(() => mockAuthClient.currentUser).thenReturn(null);
        expect(repository.currentUser, equals(AppUser.empty));
      });
    });

    group('signInWithEmailAndPassword', () {
      test('signs in successfully and auto-upserts to cache', () async {
        when(
          () => mockAuthClient.signInWithEmailAndPassword(
            email: 'user@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => testClientUser);

        await repository.signInWithEmailAndPassword(
          email: 'user@example.com',
          password: 'password123',
        );

        verify(
          () => mockAuthClient.signInWithEmailAndPassword(
            email: 'user@example.com',
            password: 'password123',
          ),
        ).called(1);
        verify(() => mockCacheClient.upsertSavedAccount(any())).called(1);
      });

      test('throws InvalidCredentialsFailure on client exception', () async {
        when(
          () => mockAuthClient.signInWithEmailAndPassword(
            email: 'user@example.com',
            password: 'wrong',
          ),
        ).thenThrow(const client.InvalidCredentialsAuthFailure());

        expect(
          () => repository.signInWithEmailAndPassword(
            email: 'user@example.com',
            password: 'wrong',
          ),
          throwsA(isA<InvalidCredentialsFailure>()),
        );
      });

      test('throws UnknownAuthFailure on generic exception', () async {
        when(
          () => mockAuthClient.signInWithEmailAndPassword(
            email: 'user@example.com',
            password: 'bad',
          ),
        ).thenThrow(Exception('boom'));

        expect(
          () => repository.signInWithEmailAndPassword(
            email: 'user@example.com',
            password: 'bad',
          ),
          throwsA(isA<UnknownAuthFailure>()),
        );
      });
    });

    group('signUpWithEmailAndPassword', () {
      test('signs up successfully and auto-upserts to cache', () async {
        when(
          () => mockAuthClient.signUpWithEmailAndPassword(
            email: 'user@example.com',
            password: 'password123',
            displayName: 'User',
          ),
        ).thenAnswer((_) async => testClientUser);

        await repository.signUpWithEmailAndPassword(
          email: 'user@example.com',
          password: 'password123',
          displayName: 'User',
        );

        verify(
          () => mockAuthClient.signUpWithEmailAndPassword(
            email: 'user@example.com',
            password: 'password123',
            displayName: 'User',
          ),
        ).called(1);
        verify(() => mockCacheClient.upsertSavedAccount(any())).called(1);
      });

      test('throws EmailAlreadyInUseFailure on duplicate', () async {
        when(
          () => mockAuthClient.signUpWithEmailAndPassword(
            email: 'user@example.com',
            password: 'password123',
          ),
        ).thenThrow(const client.EmailAlreadyInUseAuthFailure());

        expect(
          () => repository.signUpWithEmailAndPassword(
            email: 'user@example.com',
            password: 'password123',
          ),
          throwsA(isA<EmailAlreadyInUseFailure>()),
        );
      });
    });

    group('signInWithGoogle', () {
      test(
        'signs in with google successfully and auto-upserts to cache',
        () async {
          when(
            () => mockAuthClient.signInWithGoogle(
              loginHint: any(named: 'loginHint'),
            ),
          ).thenAnswer((_) async => testClientUser);

          await repository.signInWithGoogle(loginHint: 'user@example.com');

          verify(
            () =>
                mockAuthClient.signInWithGoogle(loginHint: 'user@example.com'),
          ).called(1);
          verify(() => mockCacheClient.upsertSavedAccount(any())).called(1);
        },
      );

      test('throws GoogleSignInCancelledFailure on cancel', () async {
        when(
          () => mockAuthClient.signInWithGoogle(
            loginHint: any(named: 'loginHint'),
          ),
        ).thenThrow(const client.GoogleSignInCancelledAuthFailure());

        expect(
          () => repository.signInWithGoogle(),
          throwsA(isA<GoogleSignInCancelledFailure>()),
        );
      });
    });

    group('logInWithTestAccount', () {
      test(
        'delegates to signInWithEmailAndPassword with canonical creds',
        () async {
          when(
            () => mockAuthClient.signInWithEmailAndPassword(
              email: AuthRepository.testAccountEmail,
              password: AuthRepository.testAccountPassword,
            ),
          ).thenAnswer((_) async => testClientUser);

          await repository.logInWithTestAccount();

          verify(
            () => mockAuthClient.signInWithEmailAndPassword(
              email: AuthRepository.testAccountEmail,
              password: AuthRepository.testAccountPassword,
            ),
          ).called(1);
        },
      );
    });

    group('signOut', () {
      test('signs out successfully', () async {
        when(() => mockAuthClient.signOut()).thenAnswer((_) async {});

        await repository.signOut();

        verify(() => mockAuthClient.signOut()).called(1);
      });

      test('throws NetworkFailure on client network error', () async {
        when(() => mockAuthClient.signOut())
            .thenThrow(const client.NetworkAuthFailure());

        expect(() => repository.signOut(), throwsA(isA<NetworkFailure>()));
      });
    });

    group('saved accounts', () {
      final now = DateTime.utc(2026, 11, 25);
      final record = SavedAccountRecord(
        uid: 'uid-123',
        email: 'user@example.com',
        displayName: 'Example User',
        photoUrl: 'https://example.com/p.jpg',
        providerId: 'password',
        lastSignedInAt: now,
      );

      test('watchSavedAccounts maps records to domain accounts', () async {
        when(() => mockCacheClient.watchSavedAccounts())
            .thenAnswer((_) => Stream.value([record]));

        final stream = repository.watchSavedAccounts();
        final list = await stream.first;

        expect(list.length, equals(1));
        expect(list.first.uid, equals('uid-123'));
        expect(list.first.email, equals('user@example.com'));
      });

      test(
        'watchSavedAccounts returns empty stream if cacheClient is null',
        () async {
          final repoNoCache = AuthRepository(authClient: mockAuthClient);
          final list = await repoNoCache.watchSavedAccounts().first;
          expect(list, isEmpty);
        },
      );

      test('removeSavedAccount calls cacheClient', () async {
        when(() => mockCacheClient.removeSavedAccount('uid-123'))
            .thenAnswer((_) async => 1);

        await repository.removeSavedAccount('uid-123');

        verify(() => mockCacheClient.removeSavedAccount('uid-123')).called(1);
      });
    });
  });
}

import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/auth/bloc/auth_cubit.dart';
import 'package:frame/features/auth/bloc/auth_state.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  group('AuthCubit', () {
    late AuthRepository authRepository;
    late StreamController<List<SavedAccount>> savedAccountsController;

    setUp(() {
      authRepository = _MockAuthRepository();
      savedAccountsController =
          StreamController<List<SavedAccount>>.broadcast();
      when(() => authRepository.watchSavedAccounts())
          .thenAnswer((_) => savedAccountsController.stream);
    });

    tearDown(() async {
      await savedAccountsController.close();
    });

    test('initial state is AuthState()', () async {
      final cubit = AuthCubit(authRepository: authRepository);
      expect(cubit.state, equals(const AuthState()));
      expect(cubit.authRepository, equals(authRepository));
      await cubit.close();
    });

    test('updates state when saved accounts change', () async {
      final cubit = AuthCubit(authRepository: authRepository);
      final account = SavedAccount(
        uid: 'uid-1',
        email: 'saved@test.com',
        providerId: 'password',
        lastSignedInAt: DateTime.utc(2026),
      );

      savedAccountsController.add([account]);
      await pumpEventQueue();

      expect(cubit.state.savedAccounts, equals([account]));
      expect(cubit.state.hasSavedAccounts, isTrue);
      await cubit.close();
    });

    group('toggleMode', () {
      blocTest<AuthCubit, AuthState>(
        'switches from signIn to signUp mode and resets error',
        build: () => AuthCubit(authRepository: authRepository),
        seed: () => const AuthState(
          status: AuthStatus.failure,
          errorCode: AuthErrorCode.invalidCredentials,
        ),
        act: (cubit) => cubit.toggleMode(),
        expect: () => const [AuthState(mode: AuthMode.signUp)],
      );

      blocTest<AuthCubit, AuthState>(
        'switches from signUp to signIn mode',
        build: () => AuthCubit(authRepository: authRepository),
        seed: () => const AuthState(mode: AuthMode.signUp),
        act: (cubit) => cubit.toggleMode(),
        expect: () => const [AuthState()],
      );
    });

    group('clearError', () {
      blocTest<AuthCubit, AuthState>(
        'clears failure and resets to initial when error is present',
        build: () => AuthCubit(authRepository: authRepository),
        seed: () => const AuthState(
          status: AuthStatus.failure,
          errorCode: AuthErrorCode.network,
        ),
        act: (cubit) => cubit.clearError(),
        expect: () => const [AuthState()],
      );

      blocTest<AuthCubit, AuthState>(
        'does not emit when already in initial state with no error',
        build: () => AuthCubit(authRepository: authRepository),
        act: (cubit) => cubit.clearError(),
        expect: () => <AuthState>[],
      );
    });

    group('submitCredentials', () {
      const email = 'test@example.com';
      const password = 'Password123!';
      const displayName = 'Test User';

      blocTest<AuthCubit, AuthState>(
        'emits [submitting, success] on signInWithEmailAndPassword',
        setUp: () {
          when(
            () => authRepository.signInWithEmailAndPassword(
              email: email,
              password: password,
            ),
          ).thenAnswer((_) async {});
        },
        build: () => AuthCubit(authRepository: authRepository),
        act: (cubit) =>
            cubit.submitCredentials(email: email, password: password),
        expect: () => const [
          AuthState(status: AuthStatus.submitting),
          AuthState(status: AuthStatus.success),
        ],
        verify: (_) {
          verify(
            () => authRepository.signInWithEmailAndPassword(
              email: email,
              password: password,
            ),
          ).called(1);
        },
      );

      blocTest<AuthCubit, AuthState>(
        'emits [submitting, success] on signUpWithEmailAndPassword '
        'when in signUp mode',
        setUp: () {
          when(
            () => authRepository.signUpWithEmailAndPassword(
              email: email,
              password: password,
              displayName: displayName,
            ),
          ).thenAnswer((_) async {});
        },
        build: () => AuthCubit(authRepository: authRepository),
        seed: () => const AuthState(mode: AuthMode.signUp),
        act: (cubit) => cubit.submitCredentials(
          email: email,
          password: password,
          displayName: displayName,
        ),
        expect: () => const [
          AuthState(mode: AuthMode.signUp, status: AuthStatus.submitting),
          AuthState(mode: AuthMode.signUp, status: AuthStatus.success),
        ],
        verify: (_) {
          verify(
            () => authRepository.signUpWithEmailAndPassword(
              email: email,
              password: password,
              displayName: displayName,
            ),
          ).called(1);
        },
      );

      blocTest<AuthCubit, AuthState>(
        'emits [submitting, failure] with invalidCredentials failure',
        setUp: () {
          when(
            () => authRepository.signInWithEmailAndPassword(
              email: email,
              password: password,
            ),
          ).thenThrow(const InvalidCredentialsFailure('Invalid credentials'));
        },
        build: () => AuthCubit(authRepository: authRepository),
        act: (cubit) =>
            cubit.submitCredentials(email: email, password: password),
        expect: () => const [
          AuthState(status: AuthStatus.submitting),
          AuthState(
            status: AuthStatus.failure,
            errorCode: AuthErrorCode.invalidCredentials,
          ),
        ],
      );

      blocTest<AuthCubit, AuthState>(
        'emits [submitting, failure] with emailAlreadyInUse on signUp',
        setUp: () {
          when(
            () => authRepository.signUpWithEmailAndPassword(
              email: email,
              password: password,
              displayName: any(named: 'displayName'),
            ),
          ).thenThrow(const EmailAlreadyInUseFailure('Email in use'));
        },
        build: () => AuthCubit(authRepository: authRepository),
        seed: () => const AuthState(mode: AuthMode.signUp),
        act: (cubit) =>
            cubit.submitCredentials(email: email, password: password),
        expect: () => const [
          AuthState(mode: AuthMode.signUp, status: AuthStatus.submitting),
          AuthState(
            mode: AuthMode.signUp,
            status: AuthStatus.failure,
            errorCode: AuthErrorCode.emailAlreadyInUse,
          ),
        ],
      );

      blocTest<AuthCubit, AuthState>(
        'emits [submitting, failure] with weakPassword',
        setUp: () {
          when(
            () => authRepository.signUpWithEmailAndPassword(
              email: email,
              password: password,
              displayName: any(named: 'displayName'),
            ),
          ).thenThrow(const WeakPasswordFailure('Weak'));
        },
        build: () => AuthCubit(authRepository: authRepository),
        seed: () => const AuthState(mode: AuthMode.signUp),
        act: (cubit) =>
            cubit.submitCredentials(email: email, password: password),
        expect: () => const [
          AuthState(mode: AuthMode.signUp, status: AuthStatus.submitting),
          AuthState(
            mode: AuthMode.signUp,
            status: AuthStatus.failure,
            errorCode: AuthErrorCode.weakPassword,
          ),
        ],
      );

      blocTest<AuthCubit, AuthState>(
        'emits [submitting, failure] with network error on NetworkFailure',
        setUp: () {
          when(
            () => authRepository.signInWithEmailAndPassword(
              email: email,
              password: password,
            ),
          ).thenThrow(const NetworkFailure('Network'));
        },
        build: () => AuthCubit(authRepository: authRepository),
        act: (cubit) =>
            cubit.submitCredentials(email: email, password: password),
        expect: () => const [
          AuthState(status: AuthStatus.submitting),
          AuthState(
            status: AuthStatus.failure,
            errorCode: AuthErrorCode.network,
          ),
        ],
      );
    });

    group('signInWithGoogle', () {
      blocTest<AuthCubit, AuthState>(
        'emits [submitting, success] on successful Google sign in',
        setUp: () {
          when(
            () => authRepository.signInWithGoogle(
              loginHint: any(named: 'loginHint'),
            ),
          ).thenAnswer((_) async {});
        },
        build: () => AuthCubit(authRepository: authRepository),
        act: (cubit) => cubit.signInWithGoogle(loginHint: 'hint@google.com'),
        expect: () => const [
          AuthState(status: AuthStatus.submitting),
          AuthState(status: AuthStatus.success),
        ],
        verify: (_) {
          verify(
            () => authRepository.signInWithGoogle(loginHint: 'hint@google.com'),
          ).called(1);
        },
      );

      blocTest<AuthCubit, AuthState>(
        'emits [submitting, failure] with googleCancelled when user cancels',
        setUp: () {
          when(
            () => authRepository.signInWithGoogle(
              loginHint: any(named: 'loginHint'),
            ),
          ).thenThrow(const GoogleSignInCancelledFailure('User cancelled'));
        },
        build: () => AuthCubit(authRepository: authRepository),
        act: (cubit) => cubit.signInWithGoogle(),
        expect: () => const [
          AuthState(status: AuthStatus.submitting),
          AuthState(
            status: AuthStatus.failure,
            errorCode: AuthErrorCode.googleCancelled,
          ),
        ],
      );
    });

    group('logInWithTestAccount', () {
      blocTest<AuthCubit, AuthState>(
        'emits [submitting, success] on QA quick login',
        setUp: () {
          when(() => authRepository.logInWithTestAccount())
              .thenAnswer((_) async {});
        },
        build: () => AuthCubit(authRepository: authRepository),
        act: (cubit) => cubit.logInWithTestAccount(),
        expect: () => const [
          AuthState(status: AuthStatus.submitting),
          AuthState(status: AuthStatus.success),
        ],
        verify: (_) {
          verify(() => authRepository.logInWithTestAccount()).called(1);
        },
      );
    });

    group('removeSavedAccount', () {
      test('calls repository removeSavedAccount', () async {
        when(() => authRepository.removeSavedAccount('user-1'))
            .thenAnswer((_) async {});

        final cubit = AuthCubit(authRepository: authRepository);
        await cubit.removeSavedAccount('user-1');

        verify(() => authRepository.removeSavedAccount('user-1')).called(1);
        await cubit.close();
      });
    });
  });
}

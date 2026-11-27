import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:bloc/bloc.dart';
import 'package:frame/features/auth/bloc/auth_state.dart';

/// {@template auth_cubit}
/// Cubit managing presentation state and actions for user authentication
/// and local saved-accounts switching.
/// {@endtemplate}
class AuthCubit extends Cubit<AuthState> {
  /// {@macro auth_cubit}
  new({required this.authRepository}) : super(const AuthState()) {
    _savedAccountsSubscription = authRepository.watchSavedAccounts().listen(
      _onSavedAccountsChanged,
    );
  }

  /// The underlying authentication repository.
  final AuthRepository authRepository;
  StreamSubscription<List<SavedAccount>>? _savedAccountsSubscription;

  void _onSavedAccountsChanged(List<SavedAccount> accounts) {
    emit(state.copyWith(savedAccounts: accounts));
  }

  /// Toggles between sign-in and sign-up form modes, clearing errors.
  void toggleMode() {
    emit(
      state.copyWith(
        mode: state.isSignUp ? AuthMode.signIn : AuthMode.signUp,
        status: AuthStatus.initial,
        errorCode: () => null,
      ),
    );
  }

  /// Clears the active error code and resets status to initial.
  void clearError() {
    if (state.errorCode != null || state.status == AuthStatus.failure) {
      emit(state.copyWith(status: AuthStatus.initial, errorCode: () => null));
    }
  }

  /// Submits credentials for either email/password sign-in or registration.
  Future<void> submitCredentials({
    required String email,
    required String password,
    String? displayName,
  }) async {
    emit(state.copyWith(status: AuthStatus.submitting, errorCode: () => null));

    try {
      if (state.isSignUp) {
        await authRepository.signUpWithEmailAndPassword(
          email: email.trim(),
          password: password,
          displayName: displayName?.trim(),
        );
      } else {
        await authRepository.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
      }
      emit(state.copyWith(status: AuthStatus.success, errorCode: () => null));
    } on AuthFailure catch (failure) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: () => _mapFailureToErrorCode(failure),
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: () => AuthErrorCode.unknown,
        ),
      );
    }
  }

  /// Initiates interactive Google Sign-In with an optional [loginHint].
  Future<void> signInWithGoogle({String? loginHint}) async {
    emit(state.copyWith(status: AuthStatus.submitting, errorCode: () => null));

    try {
      await authRepository.signInWithGoogle(loginHint: loginHint);
      emit(state.copyWith(status: AuthStatus.success, errorCode: () => null));
    } on AuthFailure catch (failure) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: () => _mapFailureToErrorCode(failure),
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: () => AuthErrorCode.unknown,
        ),
      );
    }
  }

  /// Convenience alias for Google Sign-In.
  Future<void> logInWithGoogle({String? loginHint}) =>
      signInWithGoogle(loginHint: loginHint);

  /// Authenticates using the canonical QA test account credentials.
  Future<void> logInWithTestAccount() async {
    emit(state.copyWith(status: AuthStatus.submitting, errorCode: () => null));

    try {
      await authRepository.logInWithTestAccount();
      emit(state.copyWith(status: AuthStatus.success, errorCode: () => null));
    } on AuthFailure catch (failure) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: () => _mapFailureToErrorCode(failure),
        ),
      );
    } on Object {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorCode: () => AuthErrorCode.unknown,
        ),
      );
    }
  }

  /// Alias for [logInWithTestAccount].
  Future<void> signInWithTestAccount() => logInWithTestAccount();

  /// Removes a saved account from the local device cache by [uid].
  Future<void> removeSavedAccount(String uid) async {
    try {
      await authRepository.removeSavedAccount(uid);
    } on Object {
      // Gracefully ignore local cache deletion errors.
    }
  }

  AuthErrorCode _mapFailureToErrorCode(AuthFailure failure) {
    if (failure is InvalidCredentialsFailure) {
      return AuthErrorCode.invalidCredentials;
    } else if (failure is EmailAlreadyInUseFailure) {
      return AuthErrorCode.emailAlreadyInUse;
    } else if (failure is WeakPasswordFailure) {
      return AuthErrorCode.weakPassword;
    } else if (failure is GoogleSignInCancelledFailure) {
      return AuthErrorCode.googleCancelled;
    } else if (failure is NetworkFailure) {
      return AuthErrorCode.network;
    }
    return AuthErrorCode.unknown;
  }

  @override
  Future<void> close() async {
    unawaited(_savedAccountsSubscription?.cancel());
    await super.close();
  }
}

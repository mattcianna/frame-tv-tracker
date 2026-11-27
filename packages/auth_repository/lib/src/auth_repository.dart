import 'dart:async';

import 'package:auth_repository/src/exceptions/auth_failure.dart';
import 'package:auth_repository/src/models/app_user.dart';
import 'package:auth_repository/src/models/saved_account.dart';
import 'package:firebase_auth_client/firebase_auth_client.dart'
    hide UnknownAuthFailure;
import 'package:frame_cache_client/frame_cache_client.dart';

/// {@template auth_repository}
/// Repository managing user authentication, session state, and local
/// multi-account persistence.
/// {@endtemplate}
class AuthRepository {
  /// {@macro auth_repository}
  new({FirebaseAuthClient? authClient, this.cacheClient})
    : _authClient = authClient ?? FirebaseAuthClient();

  final FirebaseAuthClient _authClient;

  /// The optional local cache client for saved accounts.
  final FrameCacheClient? cacheClient;

  /// Canonical email address used for QA test account login bypass.
  static const testAccountEmail = 'test@tvtracker.local';

  /// Canonical password used for QA test account login bypass.
  static const testAccountPassword = 'FrameTest!2026#Dev';

  /// Stream of [AppUser] updates. Emits [AppUser.empty] when unauthenticated.
  ///
  /// Automatically upserts non-empty signed-in users into [FrameCacheClient]
  /// for local multi-account switching.
  Stream<AppUser> get user {
    return _authClient.user.asyncMap((clientUser) async {
      if (clientUser == null || clientUser.isEmpty) {
        return AppUser.empty;
      }
      final appUser = AppUser.fromAuthClientUser(clientUser);
      await _autoUpsertUser(appUser);
      return appUser;
    });
  }

  /// The currently authenticated [AppUser], or [AppUser.empty] if none.
  AppUser get currentUser {
    final clientUser = _authClient.currentUser;
    if (clientUser == null || clientUser.isEmpty) {
      return AppUser.empty;
    }
    return AppUser.fromAuthClientUser(clientUser);
  }

  /// Signs in a user using [email] and [password].
  ///
  /// Throws [InvalidCredentialsFailure] if the credentials are invalid.
  /// Throws [NetworkFailure] if a network error occurs.
  /// Throws [UnknownAuthFailure] on any other error.
  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _authClient.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _autoUpsertUser(AppUser.fromAuthClientUser(user));
    } on AuthClientException catch (error) {
      throw AuthFailure.fromAuthClientException(error);
    } catch (error, stackTrace) {
      throw UnknownAuthFailure(error, stackTrace);
    }
  }

  /// Convenience alias for [signInWithEmailAndPassword].
  Future<void> logInWithEmailAndPassword({
    required String email,
    required String password,
  }) => signInWithEmailAndPassword(email: email, password: password);

  /// Registers a new user account with [email] and [password], optionally
  /// setting their [displayName].
  ///
  /// Throws [EmailAlreadyInUseFailure] if the email is already registered.
  /// Throws [WeakPasswordFailure] if the password is too weak.
  /// Throws [InvalidCredentialsFailure] if the email is invalid.
  /// Throws [NetworkFailure] if a network error occurs.
  /// Throws [UnknownAuthFailure] on any other error.
  Future<void> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    try {
      final user = await _authClient.signUpWithEmailAndPassword(
        email: email,
        password: password,
        displayName: displayName,
      );
      await _autoUpsertUser(AppUser.fromAuthClientUser(user));
    } on AuthClientException catch (error) {
      throw AuthFailure.fromAuthClientException(error);
    } catch (error, stackTrace) {
      throw UnknownAuthFailure(error, stackTrace);
    }
  }

  /// Convenience alias for [signUpWithEmailAndPassword].
  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) => signUpWithEmailAndPassword(
    email: email,
    password: password,
    displayName: displayName,
  );

  /// Initiates interactive Google Sign-In and authenticates with Firebase.
  ///
  /// Optionally accepts [loginHint] to pre-fill the Google account chooser.
  ///
  /// Throws [GoogleSignInCancelledFailure] if the user cancels Google Sign-In.
  /// Throws [GoogleSignInFailure] on Google Sign-In failures.
  /// Throws [NetworkFailure] on network errors.
  /// Throws [EmailAlreadyInUseFailure] if an account exists with a different
  /// credential.
  /// Throws [UnknownAuthFailure] on any other error.
  Future<void> signInWithGoogle({String? loginHint}) async {
    try {
      final user = await _authClient.signInWithGoogle(loginHint: loginHint);
      await _autoUpsertUser(AppUser.fromAuthClientUser(user));
    } on AuthClientException catch (error) {
      throw AuthFailure.fromAuthClientException(error);
    } catch (error, stackTrace) {
      throw UnknownAuthFailure(error, stackTrace);
    }
  }

  /// Convenience alias for [signInWithGoogle].
  Future<void> logInWithGoogle({String? loginHint}) =>
      signInWithGoogle(loginHint: loginHint);

  /// Signs in using the canonical QA test account credentials.
  ///
  /// Throws [InvalidCredentialsFailure] if the credentials are rejected.
  /// Throws [NetworkFailure] on network errors.
  /// Throws [UnknownAuthFailure] on any other error.
  Future<void> logInWithTestAccount({
    String email = testAccountEmail,
    String password = testAccountPassword,
  }) async {
    await signInWithEmailAndPassword(email: email, password: password);
  }

  /// Signs out the currently authenticated user.
  ///
  /// Throws [NetworkFailure] on network failures.
  /// Throws [UnknownAuthFailure] on any other error.
  Future<void> signOut() async {
    try {
      await _authClient.signOut();
    } on AuthClientException catch (error) {
      throw AuthFailure.fromAuthClientException(error);
    } catch (error, stackTrace) {
      throw UnknownAuthFailure(error, stackTrace);
    }
  }

  /// Convenience alias for [signOut].
  Future<void> logOut() => signOut();

  /// Watches all locally saved accounts ordered by most recently signed in
  /// first.
  Stream<List<SavedAccount>> watchSavedAccounts() {
    final client = cacheClient;
    if (client == null) {
      return Stream.value(const []);
    }
    return client.watchSavedAccounts().map(
      (records) => records.map(SavedAccount.fromRecord).toList(),
    );
  }

  /// Removes a saved account from the local database by [uid].
  Future<void> removeSavedAccount(String uid) async {
    final client = cacheClient;
    if (client != null) {
      await client.removeSavedAccount(uid);
    }
  }

  Future<void> _autoUpsertUser(AppUser user) async {
    if (user.isEmpty || cacheClient == null) return;
    try {
      await cacheClient!.upsertSavedAccount(
        SavedAccountRecord(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
          photoUrl: user.photoUrl,
          providerId: user.providerId,
          lastSignedInAt: DateTime.now().toUtc(),
        ),
      );
    } on Exception catch (_) {
      // Gracefully ignore local cache write errors so authentication proceeds.
    }
  }
}

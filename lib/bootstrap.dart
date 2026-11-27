import 'dart:async';
import 'dart:developer';

import 'package:anime_api_client/anime_api_client.dart';
import 'package:auth_repository/auth_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_client/firebase_auth_client.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firestore_library_client/firestore_library_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:frame/app/app.dart';
import 'package:frame/firebase_options.dart';
import 'package:frame_cache_client/frame_cache_client.dart';
import 'package:library_repository/library_repository.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:shows_repository/shows_repository.dart';
import 'package:tmdb_api_client/tmdb_api_client.dart';

const bool _useFirebaseEmulatorEnv = bool.hasEnvironment(
  'USE_FIREBASE_EMULATOR',
);

const bool _useFirebaseEmulatorDefine = bool.fromEnvironment(
  'USE_FIREBASE_EMULATOR',
);

const String _firebaseEmulatorHostDefine = String.fromEnvironment(
  'FIREBASE_EMULATOR_HOST',
);

const String _tmdbReadAccessTokenDefine = String.fromEnvironment(
  'TMDB_READ_ACCESS_TOKEN',
);

const String _tmdbApiKeyDefine = String.fromEnvironment('TMDB_API_KEY');

/// Creates and initializes the top-level [FrameApp] widget.
///
/// Ensures bindings, initializes Firebase and local SQLite databases,
/// configures emulator endpoints if requested, and wires up all domain
/// repositories.
Future<Widget> createFrameApp({
  bool useFirebaseEmulator = false,
  String? emulatorHostOverride,
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  final isEmulator = _useFirebaseEmulatorEnv
      ? _useFirebaseEmulatorDefine
      : useFirebaseEmulator;
  final hasExplicitHost =
      (emulatorHostOverride != null && emulatorHostOverride.isNotEmpty) ||
      _firebaseEmulatorHostDefine.isNotEmpty;
  final host = (emulatorHostOverride != null && emulatorHostOverride.isNotEmpty)
      ? emulatorHostOverride
      : (_firebaseEmulatorHostDefine.isNotEmpty
            ? _firebaseEmulatorHostDefine
            : '127.0.0.1');

  final firebaseOptions = DefaultFirebaseOptions.currentPlatform(
    useEmulator: isEmulator,
  );

  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(options: firebaseOptions);
    }
  } on Object catch (error, stackTrace) {
    log(
      'Firebase initialization completed with note: $error',
      name: 'bootstrap',
      stackTrace: stackTrace,
    );
  }

  if (isEmulator) {
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
      await FirebaseAuth.instance.useAuthEmulator(
        host,
        9099,
        automaticHostMapping: !hasExplicitHost,
      );
      FirebaseFirestore.instance.useFirestoreEmulator(
        host,
        8080,
        automaticHostMapping: !hasExplicitHost,
      );
    } on Object catch (error, stackTrace) {
      log(
        'Firebase emulator attachment note: $error',
        name: 'bootstrap',
        stackTrace: stackTrace,
      );
    }
  } else {
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
      );
    } on Object catch (error, stackTrace) {
      log(
        'Firestore settings note: $error',
        name: 'bootstrap',
        stackTrace: stackTrace,
      );
    }
  }

  final tmdbAccessToken = _tmdbReadAccessTokenDefine.isNotEmpty
      ? _tmdbReadAccessTokenDefine
      : _tmdbApiKeyDefine;

  final cacheClient = FrameCacheClient(driftDatabase(name: 'frame_cache'));
  final tmdbApiClient = TmdbApiClient(readAccessToken: tmdbAccessToken);
  final animeApiClient = AnimeApiClient();
  final authClient = FirebaseAuthClient();
  final firestoreClient = FirestoreLibraryClient();

  final authRepository = AuthRepository(
    authClient: authClient,
    cacheClient: cacheClient,
  );
  final showsRepository = ShowsRepository(
    tmdbApiClient: tmdbApiClient,
    animeApiClient: animeApiClient,
    cacheClient: cacheClient,
  );
  final libraryRepository = LibraryRepository(
    firestoreLibraryClient: firestoreClient,
  );
  final notificationsRepository = NotificationsRepository(
    firestoreClient: firestoreClient,
  );

  return FrameApp(
    authRepository: authRepository,
    showsRepository: showsRepository,
    libraryRepository: libraryRepository,
    notificationsRepository: notificationsRepository,
    isEmulatorMode: isEmulator,
    showDevQuickLogin: isEmulator,
  );
}

/// Bootstraps the application, registering global error handlers and running
/// the root widget returned by [createFrameApp].
Future<void> bootstrap({bool defaultUseFirebaseEmulator = false}) async {
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    log(error.toString(), stackTrace: stack);
    return true;
  };

  final app = await createFrameApp(
    useFirebaseEmulator: defaultUseFirebaseEmulator,
  );
  if (kDebugMode) {
    SemanticsBinding.instance.ensureSemantics();
  }
  runApp(app);
}

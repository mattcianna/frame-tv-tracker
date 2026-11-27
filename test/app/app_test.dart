import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/app/app.dart';
import 'package:frame/features/auth/auth.dart';
import 'package:frame/features/history/history.dart';
import 'package:frame/features/library/library.dart';
import 'package:frame/features/search/search.dart';
import 'package:frame/features/settings/settings.dart';
import 'package:frame/features/show_progress/show_progress.dart';
import 'package:frame/firebase_options.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:shows_repository/shows_repository.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockShowsRepository extends Mock implements ShowsRepository;

class _MockLibraryRepository extends Mock implements LibraryRepository;

class _MockNotificationsRepository extends Mock
    implements NotificationsRepository;

class _MockAppBloc extends Mock implements AppBloc;

void main() {
  final testDate = DateTime.utc(2026);

  const testUser = AppUser(
    uid: 'user-123',
    email: 'matteo@frame.app',
    displayName: 'Matteo',
    photoUrl: 'https://frame.app/avatar.png',
  );

  final defaultHouseholdProfile = HouseholdProfile(
    profileId: 'default',
    uid: 'user-123',
    name: 'Matteo',
    avatarColor: '#B45309',
    avatarIcon: 'movie',
    createdAt: testDate,
    updatedAt: testDate,
  );

  final kidsHouseholdProfile = HouseholdProfile(
    profileId: 'kids-1',
    uid: 'user-123',
    name: 'Kids',
    avatarColor: '#0F766E',
    avatarIcon: 'anime',
    isKids: true,
    createdAt: testDate,
    updatedAt: testDate,
  );

  final testSettingsProfile = UserSettingsProfile(
    uid: 'user-123',
    email: 'matteo@frame.app',
    displayName: 'Matteo',
    photoUrl: 'https://frame.app/avatar.png',
    uiLocale: 'it',
    preferredContentLocale: 'it-IT',
    watchRegion: 'IT',
    notificationsEnabled: false,
    createdAt: testDate,
    updatedAt: testDate,
  );

  group('DefaultFirebaseOptions', () {
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
    });

    test('resolves demo-frame emulator fallback on Android and iOS when '
        'unconfigured', () {
      if (DefaultFirebaseOptions.isConfigured) {
        final android = DefaultFirebaseOptions.currentPlatform();
        expect(android.projectId, isNotEmpty);
        expect(android.apiKey, isNotEmpty);
        return;
      }

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final android = DefaultFirebaseOptions.currentPlatform(useEmulator: true);
      expect(android.projectId, equals('demo-frame'));
      expect(android.apiKey, equals('demo-api-key'));

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      final ios = DefaultFirebaseOptions.currentPlatform(useEmulator: true);
      expect(ios.projectId, equals('demo-frame'));
      expect(ios.iosBundleId, equals('com.ciannavei.frame'));
    });

    test('throws StateError when unconfigured and not in emulator mode', () {
      if (DefaultFirebaseOptions.isConfigured) return;

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(
        DefaultFirebaseOptions.currentPlatform,
        throwsA(isA<StateError>()),
      );
    });

    test('throws UnsupportedError on desktop platforms', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      expect(
        () => DefaultFirebaseOptions.currentPlatform(useEmulator: true),
        throwsA(isA<UnsupportedError>()),
      );
    });
  });

  group('AppBloc', () {
    late AuthRepository authRepository;
    late LibraryRepository libraryRepository;
    late NotificationsRepository notificationsRepository;
    late StreamController<AppUser> userStreamController;
    late StreamController<UserSettingsProfile?> settingsStreamController;
    late StreamController<List<HouseholdProfile>> profilesStreamController;

    setUp(() {
      authRepository = _MockAuthRepository();
      libraryRepository = _MockLibraryRepository();
      notificationsRepository = _MockNotificationsRepository();
      userStreamController = StreamController<AppUser>.broadcast();
      settingsStreamController =
          StreamController<UserSettingsProfile?>.broadcast();
      profilesStreamController =
          StreamController<List<HouseholdProfile>>.broadcast();

      when(() => authRepository.user)
          .thenAnswer((_) => userStreamController.stream);
      when(() => authRepository.currentUser).thenReturn(AppUser.empty);
      when(() => authRepository.logOut()).thenAnswer((_) async {});

      when(
        () => libraryRepository.ensureUserAndDefaultProfile(
          uid: any(named: 'uid'),
          email: any(named: 'email'),
          displayName: any(named: 'displayName'),
          photoUrl: any(named: 'photoUrl'),
        ),
      ).thenAnswer((_) async => testSettingsProfile);

      when(() => libraryRepository.watchUserSettings(any()))
          .thenAnswer((_) => settingsStreamController.stream);

      when(() => libraryRepository.watchHouseholdProfiles(any()))
          .thenAnswer((_) => profilesStreamController.stream);

      when(
        () => libraryRepository.setActiveProfile(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => notificationsRepository.syncDeviceToken(
          any(),
          any(),
          any(),
          uiLocale: any(named: 'uiLocale'),
          isEmulatorMode: any(named: 'isEmulatorMode'),
        ),
      ).thenAnswer((_) async => 'fake-fcm-token-01234567890123456789');
    });

    tearDown(() async {
      await userStreamController.close();
      await settingsStreamController.close();
      await profilesStreamController.close();
    });

    AppBloc buildBloc({
      bool isEmulatorMode = false,
      String deviceId = 'pixel9-dev',
      String platform = 'android',
    }) {
      return AppBloc(
        authRepository: authRepository,
        libraryRepository: libraryRepository,
        notificationsRepository: notificationsRepository,
        isEmulatorMode: isEmulatorMode,
        deviceId: deviceId,
        platform: platform,
      );
    }

    test('initial state has empty user and default preferences', () {
      final bloc = buildBloc();
      expect(bloc.state.user, equals(AppUser.empty));
      expect(bloc.state.isAuthenticated, isFalse);
      expect(bloc.state.uiLocale, equals('en'));
      expect(bloc.state.preferredContentLocale, equals('en-US'));
      expect(bloc.state.watchRegion, equals('US'));
      expect(bloc.state.notificationsEnabled, isTrue);
      expect(bloc.state.activeProfileId, equals('default'));
      expect(bloc.state.householdProfiles, isEmpty);
      expect(bloc.state.activeProfile, isNull);
      expect(bloc.state.settings, isNull);
      unawaited(bloc.close());
    });

    test('initializes with current user if already authenticated', () {
      when(() => authRepository.currentUser).thenReturn(testUser);
      final bloc = buildBloc();
      expect(bloc.state.user, equals(testUser));
      expect(bloc.state.isAuthenticated, isTrue);
      unawaited(bloc.close());
    });

    blocTest<AppBloc, AppState>(
      'emits authenticated user, ensures default profile, streams settings '
      'and household profiles, and syncs FCM token',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const AppUserChanged(testUser));
        await Future<void>.delayed(Duration.zero);
        profilesStreamController.add([
          defaultHouseholdProfile,
          kidsHouseholdProfile,
        ]);
        await Future<void>.delayed(Duration.zero);
      },
      expect: () => [
        const AppState(user: testUser),
        AppState(
          user: testUser,
          uiLocale: 'it',
          preferredContentLocale: 'it-IT',
          watchRegion: 'IT',
          notificationsEnabled: false,
          settings: testSettingsProfile,
        ),
        AppState(
          user: testUser,
          uiLocale: 'it',
          preferredContentLocale: 'it-IT',
          watchRegion: 'IT',
          notificationsEnabled: false,
          householdProfiles: [defaultHouseholdProfile, kidsHouseholdProfile],
          settings: testSettingsProfile,
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.activeProfile, equals(defaultHouseholdProfile));
        verify(
          () => libraryRepository.ensureUserAndDefaultProfile(
            uid: testUser.uid,
            email: testUser.email!,
            displayName: testUser.displayName,
            photoUrl: testUser.photoUrl,
          ),
        ).called(1);
        verify(
          () => notificationsRepository.syncDeviceToken(
            testUser.uid,
            'pixel9-dev',
            'android',
            uiLocale: 'it',
          ),
        ).called(1);
        verify(() => libraryRepository.watchUserSettings(testUser.uid))
            .called(1);
        verify(() => libraryRepository.watchHouseholdProfiles(testUser.uid))
            .called(1);
      },
    );

    blocTest<AppBloc, AppState>(
      'AppProfileSelected switches active household profile globally and '
      'persists to LibraryRepository',
      seed: () => AppState(
        user: testUser,
        householdProfiles: [defaultHouseholdProfile, kidsHouseholdProfile],
        settings: testSettingsProfile,
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const AppProfileSelected('kids-1')),
      expect: () => [
        AppState(
          user: testUser,
          activeProfileId: 'kids-1',
          householdProfiles: [defaultHouseholdProfile, kidsHouseholdProfile],
          settings: testSettingsProfile.copyWith(activeProfileId: 'kids-1'),
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.activeProfile, equals(kidsHouseholdProfile));
        verify(
          () => libraryRepository.setActiveProfile(
            uid: testUser.uid,
            profileId: 'kids-1',
          ),
        ).called(1);
      },
    );

    blocTest<AppBloc, AppState>(
      'falls back to first household profile when activeProfileId is not in '
      'profiles list',
      seed: () => AppState(
        user: testUser,
        activeProfileId: 'deleted-profile',
        settings: testSettingsProfile.copyWith(
          activeProfileId: 'deleted-profile',
        ),
      ),
      build: buildBloc,
      act: (bloc) =>
          bloc.add(AppHouseholdProfilesChanged([kidsHouseholdProfile])),
      expect: () => [
        AppState(
          user: testUser,
          activeProfileId: 'kids-1',
          householdProfiles: [kidsHouseholdProfile],
          settings: testSettingsProfile.copyWith(
            activeProfileId: 'deleted-profile',
          ),
        ),
      ],
      verify: (bloc) {
        expect(bloc.state.activeProfile, equals(kidsHouseholdProfile));
      },
    );

    blocTest<AppBloc, AppState>(
      'handles ensureUserAndDefaultProfile and syncDeviceToken failures '
      'gracefully',
      setUp: () {
        when(
          () => libraryRepository.ensureUserAndDefaultProfile(
            uid: any(named: 'uid'),
            email: any(named: 'email'),
            displayName: any(named: 'displayName'),
            photoUrl: any(named: 'photoUrl'),
          ),
        ).thenThrow(Exception('Firestore unavailable'));
        when(
          () => notificationsRepository.syncDeviceToken(
            any(),
            any(),
            any(),
            uiLocale: any(named: 'uiLocale'),
            isEmulatorMode: any(named: 'isEmulatorMode'),
          ),
        ).thenThrow(Exception('FIS error'));
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const AppUserChanged(testUser)),
      expect: () => [const AppState(user: testUser)],
    );

    blocTest<AppBloc, AppState>(
      'resets state when user signs out (AppUser.empty)',
      seed: () => AppState(
        user: testUser,
        uiLocale: 'ar',
        activeProfileId: 'kids-1',
        householdProfiles: [defaultHouseholdProfile, kidsHouseholdProfile],
        settings: testSettingsProfile,
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const AppUserChanged(AppUser.empty)),
      expect: () => [const AppState()],
    );

    blocTest<AppBloc, AppState>(
      'calls authRepository.logOut on AppLogoutRequested',
      build: buildBloc,
      act: (bloc) => bloc.add(const AppLogoutRequested()),
      verify: (_) {
        verify(() => authRepository.logOut()).called(1);
      },
    );

    test('AppEvent and AppState support value equality', () {
      expect(
        const AppUserSubscriptionRequested(),
        equals(const AppUserSubscriptionRequested()),
      );
      expect(
        const AppUserChanged(testUser),
        equals(const AppUserChanged(testUser)),
      );
      expect(
        AppSettingsChanged(testSettingsProfile),
        equals(AppSettingsChanged(testSettingsProfile)),
      );
      expect(
        AppHouseholdProfilesChanged([defaultHouseholdProfile]),
        equals(AppHouseholdProfilesChanged([defaultHouseholdProfile])),
      );
      expect(
        const AppProfileSelected('kids-1'),
        equals(const AppProfileSelected('kids-1')),
      );
      expect(const AppLogoutRequested(), equals(const AppLogoutRequested()));
    });
  });

  group('AppShellScaffold', () {
    late GoRouter router;

    setUp(() {
      router = GoRouter(
        initialLocation: '/a',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, navigationShell) {
              return AppShellScaffold(navigationShell: navigationShell);
            },
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/a',
                    builder: (context, state) =>
                        const Scaffold(body: Center(child: Text('Branch A'))),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/b',
                    builder: (context, state) =>
                        const Scaffold(body: Center(child: Text('Branch B'))),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/c',
                    builder: (context, state) =>
                        const Scaffold(body: Center(child: Text('Branch C'))),
                  ),
                ],
              ),
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/d',
                    builder: (context, state) =>
                        const Scaffold(body: Center(child: Text('Branch D'))),
                  ),
                ],
              ),
            ],
          ),
        ],
      );
    });

    tearDown(() {
      router.dispose();
    });

    Widget buildSubject({ThemeData? theme}) {
      return MaterialApp.router(
        theme: theme ?? FrameTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: kFrameSupportedLocales,
        routerConfig: router,
      );
    }

    for (final themeEntry in [
      ('light', FrameTheme.light),
      ('dark', FrameTheme.dark),
    ]) {
      testWidgets('meets a11y guidelines under ${themeEntry.$1} theme', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(buildSubject(theme: themeEntry.$2));
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('navigates across all four bottom navigation destinations', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject());
      await tester.pump();

      expect(find.byKey(const Key('nav_library')), findsOneWidget);
      expect(find.byKey(const Key('nav_discover')), findsOneWidget);
      expect(find.byKey(const Key('nav_history')), findsOneWidget);
      expect(find.byKey(const Key('nav_settings')), findsOneWidget);
      expect(find.text('Branch A'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_discover')));
      await tester.pumpAndSettle();
      expect(find.text('Branch B'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_history')));
      await tester.pumpAndSettle();
      expect(find.text('Branch C'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_settings')));
      await tester.pumpAndSettle();
      expect(find.text('Branch D'), findsOneWidget);

      await tester.tap(find.byKey(const Key('nav_library')));
      await tester.pumpAndSettle();
      expect(find.text('Branch A'), findsOneWidget);
    });
  });

  group('AppRouter & FrameApp integration (redirects, profiles & locales)', () {
    late AppBloc appBloc;
    late AuthRepository authRepository;
    late ShowsRepository showsRepository;
    late LibraryRepository libraryRepository;
    late NotificationsRepository notificationsRepository;
    late StreamController<AppState> appBlocStreamController;

    setUp(() {
      appBloc = _MockAppBloc();
      authRepository = _MockAuthRepository();
      showsRepository = _MockShowsRepository();
      libraryRepository = _MockLibraryRepository();
      notificationsRepository = _MockNotificationsRepository();
      appBlocStreamController = StreamController<AppState>.broadcast();

      when(() => appBloc.stream)
          .thenAnswer((_) => appBlocStreamController.stream);
      when(() => appBloc.state).thenReturn(const AppState());
      when(() => appBloc.close()).thenAnswer((_) async {});

      when(() => authRepository.user)
          .thenAnswer((_) => Stream.value(AppUser.empty));
      when(() => authRepository.currentUser).thenReturn(AppUser.empty);
      when(() => authRepository.watchSavedAccounts())
          .thenAnswer((_) => Stream.value(const <SavedAccount>[]));

      when(
        () => libraryRepository.watchLibrary(
          any(),
          any(),
          status: any(named: 'status'),
        ),
      ).thenAnswer((_) => Stream.value(const <LibraryEntry>[]));

      when(() => libraryRepository.watchLibraryEntry(any(), any(), any()))
          .thenAnswer((_) => Stream.value(null));

      when(
        () => libraryRepository.watchHistory(
          any(),
          any(),
          limit: any(named: 'limit'),
        ),
      ).thenAnswer((_) => Stream.value(const <WatchHistoryEvent>[]));

      when(() => libraryRepository.watchUserSettings(any()))
          .thenAnswer((_) => Stream.value(testSettingsProfile));

      when(() => libraryRepository.watchHouseholdProfiles(any())).thenAnswer(
        (_) => Stream.value([defaultHouseholdProfile, kidsHouseholdProfile]),
      );

      when(
        () => showsRepository.getTrendingShows(
          page: any(named: 'page'),
          language: any(named: 'language'),
        ),
      ).thenAnswer(
        (_) async =>
            const ShowsPage(page: 1, shows: [], totalPages: 1, totalResults: 0),
      );

      when(
        () => showsRepository.getShowDetail(
          any(),
          language: any(named: 'language'),
          watchRegion: any(named: 'watchRegion'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer(
        (_) async => const ShowDetail(
          id: 1396,
          title: 'Breaking Bad',
          overview: 'Chemistry teacher turns to cooking.',
          numberOfSeasons: 1,
          numberOfEpisodes: 7,
          seasons: [
            SeasonSummary(
              id: 3572,
              seasonNumber: 1,
              name: 'Season 1',
              episodeCount: 7,
            ),
          ],
        ),
      );

      when(
        () => showsRepository.getSeasonDetail(
          any(),
          any(),
          language: any(named: 'language'),
          forceRefresh: any(named: 'forceRefresh'),
        ),
      ).thenAnswer(
        (_) async => const SeasonDetail(
          id: 3572,
          seriesId: '1396',
          seasonNumber: 1,
          name: 'Season 1',
        ),
      );
    });

    tearDown(() async {
      await appBlocStreamController.close();
    });

    testWidgets('unauthenticated user at /library is redirected to /login', (
      tester,
    ) async {
      when(() => appBloc.state).thenReturn(const AppState());

      await tester.pumpWidget(
        FrameApp(
          authRepository: authRepository,
          showsRepository: showsRepository,
          libraryRepository: libraryRepository,
          notificationsRepository: notificationsRepository,
          appBloc: appBloc,
          initialLocation: '/library',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('unauthenticated user at /show/1396 redirects to /login', (
      tester,
    ) async {
      when(() => appBloc.state).thenReturn(const AppState());

      await tester.pumpWidget(
        FrameApp(
          authRepository: authRepository,
          showsRepository: showsRepository,
          libraryRepository: libraryRepository,
          notificationsRepository: notificationsRepository,
          appBloc: appBloc,
          initialLocation: '/show/1396',
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginPage), findsOneWidget);
    });

    testWidgets('authenticated user at /login is redirected to /library', (
      tester,
    ) async {
      when(() => appBloc.state).thenReturn(
        AppState(
          user: testUser,
          householdProfiles: [defaultHouseholdProfile, kidsHouseholdProfile],
        ),
      );

      await tester.pumpWidget(
        FrameApp(
          authRepository: authRepository,
          showsRepository: showsRepository,
          libraryRepository: libraryRepository,
          notificationsRepository: notificationsRepository,
          appBloc: appBloc,
          initialLocation: '/login',
        ),
      );
      await tester.pump();

      expect(find.byType(LibraryPage), findsOneWidget);
    });

    testWidgets(
      'authenticated user navigates across 4 shell tabs and ShowDetailRoute',
      (tester) async {
        when(() => appBloc.state).thenReturn(
          AppState(
            user: testUser,
            householdProfiles: [defaultHouseholdProfile, kidsHouseholdProfile],
          ),
        );

        final router = AppRouter.createRouter(
          appBloc: appBloc,
          initialLocation: '/library',
        );

        await tester.pumpWidget(
          FrameApp(
            authRepository: authRepository,
            showsRepository: showsRepository,
            libraryRepository: libraryRepository,
            notificationsRepository: notificationsRepository,
            appBloc: appBloc,
            router: router,
          ),
        );
        await tester.pump();

        expect(find.byType(LibraryPage), findsOneWidget);

        router.go('/discover');
        await tester.pump();
        expect(find.byType(SearchPage), findsOneWidget);

        router.go('/history');
        await tester.pump();
        expect(find.byType(HistoryPage), findsOneWidget);

        router.go('/settings');
        await tester.pump();
        expect(find.byType(SettingsPage), findsOneWidget);

        router.go('/show/1396?highlightEpisode=S1E1');
        await tester.pump();
        expect(find.byType(ShowDetailPage), findsOneWidget);

        router.dispose();
      },
    );

    testWidgets(
      'LibraryPage profile switcher dispatches AppProfileSelected and '
      'onManageProfilesTap navigates to SettingsRoute',
      (tester) async {
        when(() => appBloc.state).thenReturn(
          AppState(
            user: testUser,
            householdProfiles: [defaultHouseholdProfile, kidsHouseholdProfile],
          ),
        );

        final router = AppRouter.createRouter(
          appBloc: appBloc,
          initialLocation: '/library',
        );

        await tester.pumpWidget(
          FrameApp(
            authRepository: authRepository,
            showsRepository: showsRepository,
            libraryRepository: libraryRepository,
            notificationsRepository: notificationsRepository,
            appBloc: appBloc,
            router: router,
          ),
        );
        await tester.pumpAndSettle();

        final libraryPage = tester.widget<LibraryPage>(
          find.byType(LibraryPage),
        );
        expect(libraryPage.activeProfile, equals(defaultHouseholdProfile));
        expect(
          libraryPage.profiles,
          equals([defaultHouseholdProfile, kidsHouseholdProfile]),
        );

        // Trigger profile switch via LibraryPage callback
        libraryPage.onProfileSelected?.call('kids-1');
        verify(() => appBloc.add(const AppProfileSelected('kids-1'))).called(1);

        // Trigger manage profiles navigation via LibraryPage callback
        libraryPage.onManageProfilesTap?.call();
        await tester.pumpAndSettle();
        expect(router.state.matchedLocation, equals('/settings'));
        expect(find.byType(SettingsPage), findsOneWidget);

        // Trigger switch account from SettingsPage
        final settingsPage = tester.widget<SettingsPage>(
          find.byType(SettingsPage),
        );
        when(() => appBloc.state).thenReturn(const AppState());
        settingsPage.onSwitchAccountTap?.call();
        await tester.pumpAndSettle();
        verify(() => appBloc.add(const AppLogoutRequested())).called(1);
        expect(router.state.matchedLocation, equals('/login'));

        router.dispose();
      },
    );

    testWidgets(
      'dynamically switches locale and text direction across en (LTR), '
      'it (LTR), and ar (RTL)',
      (tester) async {
        var currentState = AppState(
          user: testUser,
          householdProfiles: [defaultHouseholdProfile],
        );
        when(() => appBloc.state).thenAnswer((_) => currentState);

        final router = GoRouter(
          initialLocation: '/',
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) {
                final l10n = context.l10n;
                final direction = Directionality.of(context);
                final locale = Localizations.localeOf(context);
                return Scaffold(
                  body: Column(
                    children: [
                      Text('Locale:${locale.languageCode}'),
                      Text('Dir:${direction.name}'),
                      Text('Nav:${l10n.navLibrary}'),
                    ],
                  ),
                );
              },
            ),
          ],
        );

        await tester.pumpWidget(
          FrameApp(
            authRepository: authRepository,
            showsRepository: showsRepository,
            libraryRepository: libraryRepository,
            notificationsRepository: notificationsRepository,
            appBloc: appBloc,
            router: router,
          ),
        );
        await tester.pumpAndSettle();

        // 1. Default English (en) LTR
        expect(find.text('Locale:en'), findsOneWidget);
        expect(find.text('Dir:ltr'), findsOneWidget);
        expect(find.text('Nav:Library'), findsOneWidget);

        // 2. Switch to Italian (it) LTR
        currentState = currentState.copyWith(uiLocale: 'it');
        appBlocStreamController.add(currentState);
        await tester.pumpAndSettle();

        expect(find.text('Locale:it'), findsOneWidget);
        expect(find.text('Dir:ltr'), findsOneWidget);
        expect(find.text('Nav:Libreria'), findsOneWidget);

        // 3. Switch to Arabic (ar) RTL
        currentState = currentState.copyWith(uiLocale: 'ar');
        appBlocStreamController.add(currentState);
        await tester.pumpAndSettle();

        expect(find.text('Locale:ar'), findsOneWidget);
        expect(find.text('Dir:rtl'), findsOneWidget);
        expect(find.text('Nav:المكتبة'), findsOneWidget);

        router.dispose();
      },
    );
  });
}

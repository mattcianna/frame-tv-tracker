import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/settings/settings.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notifications_repository/notifications_repository.dart';
import 'package:shows_repository/shows_repository.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

class _MockAuthRepository extends Mock implements AuthRepository;

class _MockNotificationsRepository extends Mock
    implements NotificationsRepository;

class _MockShowsRepository extends Mock implements ShowsRepository;

void main() {
  group('SettingsPage & SettingsView', () {
    late LibraryRepository libraryRepository;
    late AuthRepository authRepository;
    late NotificationsRepository notificationsRepository;
    late ShowsRepository showsRepository;

    late StreamController<UserSettingsProfile?> settingsController;
    late StreamController<List<HouseholdProfile>> profilesController;
    late StreamController<List<SavedAccount>> accountsController;

    late UserSettingsProfile sampleProfile;
    late List<HouseholdProfile> sampleHouseholdProfiles;

    setUp(() {
      libraryRepository = _MockLibraryRepository();
      authRepository = _MockAuthRepository();
      notificationsRepository = _MockNotificationsRepository();
      showsRepository = _MockShowsRepository();

      settingsController = StreamController<UserSettingsProfile?>.broadcast();
      profilesController = StreamController<List<HouseholdProfile>>.broadcast();
      accountsController = StreamController<List<SavedAccount>>.broadcast();

      final now = DateTime.now();
      sampleProfile = UserSettingsProfile(
        uid: 'user-123',
        email: 'user@frame.local',
        displayName: 'Matteo',
        activeProfileId: 'profile-1',
        createdAt: now,
        updatedAt: now,
      );

      sampleHouseholdProfiles = [
        HouseholdProfile(
          profileId: 'profile-1',
          uid: 'user-123',
          name: 'Main',
          avatarColor: '#B45309',
          avatarIcon: 'movie',
          createdAt: now,
          updatedAt: now,
        ),
        HouseholdProfile(
          profileId: 'profile-2',
          uid: 'user-123',
          name: 'Kids',
          avatarColor: '#DB2777',
          avatarIcon: 'star',
          isKids: true,
          createdAt: now,
          updatedAt: now,
        ),
      ];

      when(() => libraryRepository.watchUserSettings(any()))
          .thenAnswer((_) => settingsController.stream);
      when(() => libraryRepository.watchHouseholdProfiles(any()))
          .thenAnswer((_) => profilesController.stream);
      when(() => authRepository.watchSavedAccounts())
          .thenAnswer((_) => accountsController.stream);

      when(() => authRepository.currentUser).thenReturn(
        const AppUser(
          uid: 'user-123',
          email: 'user@frame.local',
          displayName: 'Matteo',
        ),
      );

      when(
        () => libraryRepository.updateUserSettings(
          uid: any(named: 'uid'),
          displayName: any(named: 'displayName'),
          photoUrl: any(named: 'photoUrl'),
          uiLocale: any(named: 'uiLocale'),
          preferredContentLocale: any(named: 'preferredContentLocale'),
          watchRegion: any(named: 'watchRegion'),
          notificationsEnabled: any(named: 'notificationsEnabled'),
          activeProfileId: any(named: 'activeProfileId'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => libraryRepository.setActiveProfile(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => libraryRepository.createHouseholdProfile(
          uid: any(named: 'uid'),
          name: any(named: 'name'),
          avatarColor: any(named: 'avatarColor'),
          avatarIcon: any(named: 'avatarIcon'),
          isKids: any(named: 'isKids'),
        ),
      ).thenAnswer(
        (_) async => HouseholdProfile(
          profileId: 'profile-3',
          uid: 'user-123',
          name: 'Anime Fan',
          avatarColor: '#0F766E',
          avatarIcon: 'anime',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

      when(
        () => libraryRepository.updateHouseholdProfile(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          name: any(named: 'name'),
          avatarColor: any(named: 'avatarColor'),
          avatarIcon: any(named: 'avatarIcon'),
          isKids: any(named: 'isKids'),
        ),
      ).thenAnswer((_) async {});

      when(
        () => libraryRepository.deleteHouseholdProfile(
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
      ).thenAnswer((_) async => 'fcm-token-12345678901234567890');

      when(
        () => notificationsRepository.unregisterDeviceToken(
          uid: any(named: 'uid'),
          deviceId: any(named: 'deviceId'),
        ),
      ).thenAnswer((_) async {});

      when(() => showsRepository.clearCache()).thenAnswer((_) async {});
      when(() => authRepository.removeSavedAccount(any()))
          .thenAnswer((_) async {});
      when(() => authRepository.signOut()).thenAnswer((_) async {});
    });

    tearDown(() async {
      await settingsController.close();
      await profilesController.close();
      await accountsController.close();
    });

    Widget buildSubject(
      WidgetTester tester, {
      VoidCallback? onSwitchAccountTap,
      double textScaleFactor = 1,
      ThemeData? theme,
    }) {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      return MultiRepositoryProvider(
        providers: [
          RepositoryProvider<LibraryRepository>.value(value: libraryRepository),
          RepositoryProvider<AuthRepository>.value(value: authRepository),
          RepositoryProvider<NotificationsRepository>.value(
            value: notificationsRepository,
          ),
          RepositoryProvider<ShowsRepository>.value(value: showsRepository),
        ],
        child: MaterialApp(
          theme: theme ?? FrameTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(800, 2400),
              textScaler: TextScaler.linear(textScaleFactor),
            ),
            child: SettingsPage(
              uid: 'user-123',
              userEmail: 'user@frame.local',
              displayName: 'Matteo',
              onSwitchAccountTap: onSwitchAccountTap,
            ),
          ),
        ),
      );
    }

    testWidgets('renders loading spinner initially', (tester) async {
      await tester.pumpWidget(buildSubject(tester));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders account card and saved accounts', (tester) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([
        SavedAccount(
          uid: 'user-999',
          email: 'saved@frame.local',
          providerId: 'password',
          lastSignedInAt: DateTime.now(),
        ),
      ]);
      await tester.pumpAndSettle();

      expect(find.text('Matteo'), findsOneWidget);
      expect(find.text('Signed in as user@frame.local'), findsOneWidget);
      expect(find.text('saved@frame.local'), findsOneWidget);
    });

    testWidgets('calls onSwitchAccountTap when button pressed', (tester) async {
      var switched = false;
      await tester.pumpWidget(
        buildSubject(tester, onSwitchAccountTap: () => switched = true),
      );
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final switchBtn = find.byKey(const Key('settings_switch_account_button'));
      expect(switchBtn, findsOneWidget);
      await tester.tap(switchBtn);
      await tester.pumpAndSettle();

      expect(switched, isTrue);
    });

    testWidgets('opens sign out dialog and confirms sign out', (tester) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final signOutBtn = find.byKey(const Key('settings_sign_out_button'));
      expect(signOutBtn, findsOneWidget);
      await tester.tap(signOutBtn);
      await tester.pumpAndSettle();

      expect(find.text('Sign out of Frame?'), findsOneWidget);
      final confirmBtn = find.byKey(
        const Key('settings_sign_out_confirm_button'),
      );
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();

      verify(() => authRepository.signOut()).called(1);
    });

    testWidgets('renders household profiles and switches active profile', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      expect(find.text('Main'), findsOneWidget);
      expect(find.text('Kids'), findsOneWidget);

      await tester.tap(find.text('Kids'));
      await tester.pumpAndSettle();

      verify(
        () => libraryRepository.setActiveProfile(
          uid: 'user-123',
          profileId: 'profile-2',
        ),
      ).called(1);
    });

    testWidgets('opens Add Profile dialog and creates profile', (tester) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final addBtn = find.byKey(const Key('settings_add_profile_button'));
      await tester.tap(addBtn);
      await tester.pumpAndSettle();

      expect(find.text('Create Profile'), findsOneWidget);

      // Enter profile name
      await tester.enterText(find.byType(TextField), 'Guest');
      await tester.pumpAndSettle();

      // Submit
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      verify(
        () => libraryRepository.createHouseholdProfile(
          uid: 'user-123',
          name: 'Guest',
          avatarColor: any(named: 'avatarColor'),
          avatarIcon: any(named: 'avatarIcon'),
        ),
      ).called(1);
    });

    testWidgets('opens UI language picker and changes language', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final tile = find.byKey(const Key('settings_ui_locale_tile'));
      expect(tile, findsOneWidget);
      await tester.tap(tile);
      await tester.pumpAndSettle();

      final item = find.text('Italiano');
      expect(item, findsOneWidget);
      await tester.tap(item);
      await tester.pumpAndSettle();

      verify(
        () => libraryRepository.updateUserSettings(
          uid: 'user-123',
          uiLocale: 'it',
        ),
      ).called(1);
    });

    testWidgets('opens Content language picker and changes content locale', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final tile = find.byKey(const Key('settings_content_locale_tile'));
      expect(tile, findsOneWidget);
      await tester.tap(tile);
      await tester.pumpAndSettle();

      final item = find.text('日本語 (日本)');
      expect(item, findsOneWidget);
      await tester.tap(item);
      await tester.pumpAndSettle();

      verify(
        () => libraryRepository.updateUserSettings(
          uid: 'user-123',
          preferredContentLocale: 'ja-JP',
        ),
      ).called(1);
    });

    testWidgets('opens Streaming Region picker and changes watch region', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final tile = find.byKey(const Key('settings_watch_region_tile'));
      expect(tile, findsOneWidget);
      await tester.tap(tile);
      await tester.pumpAndSettle();

      final item = find.text('Italy (IT)');
      expect(item, findsOneWidget);
      await tester.tap(item);
      await tester.pumpAndSettle();

      verify(
        () => libraryRepository.updateUserSettings(
          uid: 'user-123',
          watchRegion: 'IT',
        ),
      ).called(1);
    });

    testWidgets('toggles notifications switch', (tester) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final switchWidget = find.byKey(
        const Key('settings_notifications_switch'),
      );
      expect(switchWidget, findsOneWidget);
      await tester.tap(switchWidget);
      await tester.pumpAndSettle();

      verify(
        () => libraryRepository.updateUserSettings(
          uid: 'user-123',
          notificationsEnabled: false,
        ),
      ).called(1);
    });

    testWidgets('syncs push token on button tap', (tester) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final syncBtn = find.byKey(const Key('settings_sync_token_button'));
      expect(syncBtn, findsOneWidget);
      await tester.tap(syncBtn);
      await tester.pumpAndSettle();

      verify(
        () => notificationsRepository.syncDeviceToken(
          'user-123',
          any(),
          any(),
          uiLocale: any(named: 'uiLocale'),
          isEmulatorMode: any(named: 'isEmulatorMode'),
        ),
      ).called(1);
    });

    testWidgets('clears local cache on button tap', (tester) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      final clearBtn = find.byKey(const Key('settings_clear_cache_button'));
      expect(clearBtn, findsOneWidget);
      await tester.tap(clearBtn);
      await tester.pumpAndSettle();

      verify(() => showsRepository.clearCache()).called(1);
    });

    testWidgets('renders About section with app title and version', (
      tester,
    ) async {
      await tester.pumpWidget(buildSubject(tester));
      settingsController.add(sampleProfile);
      profilesController.add(sampleHouseholdProfiles);
      accountsController.add([]);
      await tester.pumpAndSettle();

      expect(find.text('Frame'), findsOneWidget);
      expect(find.text('Version 0.1.0'), findsOneWidget);
    });

    testWidgets('ProfileEditorDialog meets accessibility guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: FrameTheme.light,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ProfileEditorDialog(
              title: 'Create Profile',
              confirmLabel: 'Save',
              onSave: (name, color, icon, {required isKids}) {},
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      expect(tester, meetsGuideline(androidTapTargetGuideline));
      expect(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}

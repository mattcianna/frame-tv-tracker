import 'dart:async';

import 'package:auth_repository/auth_repository.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/settings/settings.dart';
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
  group('SettingsState', () {
    test('supports value equality', () {
      expect(const SettingsState(), equals(const SettingsState()));
    });

    test('copyWith updates properties correctly', () {
      const state = SettingsState();
      final now = DateTime.now();
      final profile = UserSettingsProfile(
        uid: 'user-1',
        email: 'test@frame.local',
        createdAt: now,
        updatedAt: now,
      );

      final updated = state.copyWith(
        status: SettingsStatus.loaded,
        profile: profile,
        errorMessage: 'error',
        infoMessage: 'saved',
        isSigningOut: true,
        isSyncingToken: true,
        isClearingCache: true,
        isManagingProfile: true,
      );

      expect(updated.status, equals(SettingsStatus.loaded));
      expect(updated.profile, equals(profile));
      expect(updated.errorMessage, equals('error'));
      expect(updated.infoMessage, equals('saved'));
      expect(updated.isSigningOut, isTrue);
      expect(updated.isSyncingToken, isTrue);
      expect(updated.isClearingCache, isTrue);
      expect(updated.isManagingProfile, isTrue);
    });

    test('copyWith clears infoMessage and errorMessage when requested', () {
      const state = SettingsState(errorMessage: 'error', infoMessage: 'info');

      final cleared = state.copyWith(
        clearInfoMessage: true,
        clearErrorMessage: true,
      );

      expect(cleared.errorMessage, isNull);
      expect(cleared.infoMessage, isNull);
    });
  });

  group('SettingsCubit', () {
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
          profileId: 'profile-new',
          uid: 'user-123',
          name: 'New Profile',
          avatarColor: '#2563EB',
          avatarIcon: 'tv',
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

    test('initial state has loading status', () {
      final cubit = SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      );

      expect(cubit.state.status, equals(SettingsStatus.loading));
      unawaited(cubit.close());
    });

    blocTest<SettingsCubit, SettingsState>(
      'emits [loaded] when settings stream emits profile',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (_) {
        settingsController.add(sampleProfile);
        profilesController.add(sampleHouseholdProfiles);
        accountsController.add([
          SavedAccount(
            uid: 'user-456',
            email: 'other@frame.local',
            providerId: 'password',
            lastSignedInAt: DateTime.now(),
          ),
        ]);
      },
      expect: () => [
        isA<SettingsState>()
            .having((s) => s.status, 'status', SettingsStatus.loaded)
            .having((s) => s.profile, 'profile', sampleProfile),
        isA<SettingsState>().having(
          (s) => s.householdProfiles.length,
          'householdProfiles.length',
          2,
        ),
        isA<SettingsState>().having(
          (s) => s.savedAccounts.length,
          'savedAccounts.length',
          1,
        ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'setUiLocale updates user settings in repository',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.setUiLocale('it'),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.infoMessage,
          'infoMessage',
          'settingsSavedMessage',
        ),
      ],
      verify: (_) {
        verify(
          () => libraryRepository.updateUserSettings(
            uid: 'user-123',
            uiLocale: 'it',
          ),
        ).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'setPreferredContentLocale updates repository',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.setPreferredContentLocale('ja-JP'),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.infoMessage,
          'infoMessage',
          'settingsSavedMessage',
        ),
      ],
      verify: (_) {
        verify(
          () => libraryRepository.updateUserSettings(
            uid: 'user-123',
            preferredContentLocale: 'ja-JP',
          ),
        ).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'setWatchRegion updates repository',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.setWatchRegion('IT'),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.infoMessage,
          'infoMessage',
          'settingsSavedMessage',
        ),
      ],
      verify: (_) {
        verify(
          () => libraryRepository.updateUserSettings(
            uid: 'user-123',
            watchRegion: 'IT',
          ),
        ).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'setNotificationsEnabled true synchronizes token',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.setNotificationsEnabled(enabled: true),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.infoMessage,
          'infoMessage',
          'settingsSavedMessage',
        ),
      ],
      verify: (_) {
        verify(
          () => libraryRepository.updateUserSettings(
            uid: 'user-123',
            notificationsEnabled: true,
          ),
        ).called(1);
        verify(
          () => notificationsRepository.syncDeviceToken(
            'user-123',
            any(),
            any(),
            uiLocale: any(named: 'uiLocale'),
            isEmulatorMode: any(named: 'isEmulatorMode'),
          ),
        ).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'setNotificationsEnabled false unregisters token',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.setNotificationsEnabled(enabled: false),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.infoMessage,
          'infoMessage',
          'settingsSavedMessage',
        ),
      ],
      verify: (_) {
        verify(
          () => notificationsRepository.unregisterDeviceToken(
            uid: 'user-123',
            deviceId: any(named: 'deviceId'),
          ),
        ).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'syncPushTokenNow emits syncing state and info message',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.syncPushTokenNow(),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.isSyncingToken,
          'isSyncingToken',
          isTrue,
        ),
        isA<SettingsState>()
            .having((s) => s.isSyncingToken, 'isSyncingToken', isFalse)
            .having(
              (s) => s.infoMessage,
              'infoMessage',
              'settingsTokenSyncedMessage',
            ),
      ],
    );

    blocTest<SettingsCubit, SettingsState>(
      'clearLocalCache calls showsRepository.clearCache',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.clearLocalCache(),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.isClearingCache,
          'isClearingCache',
          isTrue,
        ),
        isA<SettingsState>()
            .having((s) => s.isClearingCache, 'isClearingCache', isFalse)
            .having(
              (s) => s.infoMessage,
              'infoMessage',
              'settingsCacheClearedMessage',
            ),
      ],
      verify: (_) {
        verify(() => showsRepository.clearCache()).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'setActiveProfile updates active profile in repository',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.setActiveProfile('profile-2'),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.infoMessage,
          'infoMessage',
          'settingsSavedMessage',
        ),
      ],
      verify: (_) {
        verify(
          () => libraryRepository.setActiveProfile(
            uid: 'user-123',
            profileId: 'profile-2',
          ),
        ).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'deleteHouseholdProfile prevents deleting only profile',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      seed: () => SettingsState(
        status: SettingsStatus.loaded,
        profile: sampleProfile,
        householdProfiles: [sampleHouseholdProfiles.first],
      ),
      act: (cubit) => cubit.deleteHouseholdProfile('profile-1'),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.errorMessage,
          'errorMessage',
          'cannotDeleteLastProfile',
        ),
      ],
      verify: (_) {
        verifyNever(
          () => libraryRepository.deleteHouseholdProfile(
            uid: any(named: 'uid'),
            profileId: any(named: 'profileId'),
          ),
        );
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'deleteHouseholdProfile switches active profile if deleting active '
      'profile',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      seed: () => SettingsState(
        status: SettingsStatus.loaded,
        profile: sampleProfile,
        householdProfiles: sampleHouseholdProfiles,
      ),
      act: (cubit) => cubit.deleteHouseholdProfile('profile-1'),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.isManagingProfile,
          'isManagingProfile',
          isTrue,
        ),
        isA<SettingsState>()
            .having((s) => s.isManagingProfile, 'isManagingProfile', isFalse)
            .having(
              (s) => s.infoMessage,
              'infoMessage',
              'settingsSavedMessage',
            ),
      ],
      verify: (_) {
        verify(
          () => libraryRepository.setActiveProfile(
            uid: 'user-123',
            profileId: 'profile-2',
          ),
        ).called(1);
        verify(
          () => libraryRepository.deleteHouseholdProfile(
            uid: 'user-123',
            profileId: 'profile-1',
          ),
        ).called(1);
      },
    );

    blocTest<SettingsCubit, SettingsState>(
      'signOut calls authRepository.signOut',
      build: () => SettingsCubit(
        libraryRepository: libraryRepository,
        authRepository: authRepository,
        notificationsRepository: notificationsRepository,
        showsRepository: showsRepository,
        uid: 'user-123',
      ),
      act: (cubit) => cubit.signOut(),
      expect: () => [
        isA<SettingsState>().having(
          (s) => s.isSigningOut,
          'isSigningOut',
          isTrue,
        ),
        isA<SettingsState>().having(
          (s) => s.isSigningOut,
          'isSigningOut',
          isFalse,
        ),
      ],
      verify: (_) {
        verify(() => authRepository.signOut()).called(1);
      },
    );
  });
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame/features/library/library.dart';
import 'package:frame/l10n/l10n.dart';
import 'package:frame_ui/frame_ui.dart';
import 'package:library_repository/library_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockLibraryRepository extends Mock implements LibraryRepository;

void main() {
  group('LibraryPage & LibraryView', () {
    late LibraryRepository libraryRepository;
    late StreamController<List<LibraryEntry>> libraryController;
    late StreamController<List<HouseholdProfile>> profilesController;

    const testUid = 'user-1';
    const testProfileId = 'profile-1';

    final entry1 = LibraryEntry(
      seriesId: '1396',
      uid: testUid,
      profileId: testProfileId,
      title: 'Breaking Bad',
      status: WatchStatus.watching,
      preferredContentLocale: 'en-US',
      watchedEpisodes: const {'S1E1'},
      lastWatchedEpisode: 'S1E1',
      lastWatchedSeasonNumber: 1,
      lastWatchedEpisodeNumber: 1,
      totalAiredEpisodes: 62,
      addedAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    final entry2 = LibraryEntry(
      seriesId: '85937',
      uid: testUid,
      profileId: testProfileId,
      title: 'Demon Slayer',
      isAnime: true,
      status: WatchStatus.completed,
      preferredContentLocale: 'en-US',
      watchedEpisodes: const {'S1E1', 'S1E2'},
      totalAiredEpisodes: 2,
      addedAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    final profile1 = HouseholdProfile(
      profileId: testProfileId,
      uid: testUid,
      name: 'Matteo',
      avatarColor: '#B45309',
      avatarIcon: 'movie',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    final profile2 = HouseholdProfile(
      profileId: 'profile-2',
      uid: testUid,
      name: 'Kids Profile',
      avatarColor: '#0F766E',
      avatarIcon: 'anime',
      isKids: true,
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    );

    setUp(() {
      libraryRepository = _MockLibraryRepository();
      libraryController = StreamController<List<LibraryEntry>>.broadcast();
      profilesController = StreamController<List<HouseholdProfile>>.broadcast();

      when(() => libraryRepository.watchLibrary(any(), any()))
          .thenAnswer((_) => libraryController.stream);

      when(() => libraryRepository.watchHouseholdProfiles(any()))
          .thenAnswer((_) => profilesController.stream);

      when(
        () => libraryRepository.markEpisodeWatched(
          uid: any(named: 'uid'),
          profileId: any(named: 'profileId'),
          seriesId: any(named: 'seriesId'),
          seriesTitle: any(named: 'seriesTitle'),
          episodeKey: any(named: 'episodeKey'),
          posterPath: any(named: 'posterPath'),
          isAnime: any(named: 'isAnime'),
          seasonNumber: any(named: 'seasonNumber'),
          episodeNumber: any(named: 'episodeNumber'),
        ),
      ).thenAnswer((_) async {});
    });

    tearDown(() async {
      await libraryController.close();
      await profilesController.close();
    });

    Widget buildTestWidget({
      ValueChanged<String>? onShowTap,
      VoidCallback? onDiscoverTap,
      ValueChanged<String>? onProfileSelected,
      VoidCallback? onManageProfilesTap,
    }) {
      return MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: kFrameSupportedLocales,
        theme: ThemeData(extensions: const [FrameColors.light, FrameSpacing()]),
        home: LibraryPage(
          uid: testUid,
          profileId: testProfileId,
          profiles: [profile1, profile2],
          activeProfile: profile1,
          libraryRepository: libraryRepository,
          onShowTap: onShowTap,
          onDiscoverTap: onDiscoverTap,
          onProfileSelected: onProfileSelected,
          onManageProfilesTap: onManageProfilesTap,
        ),
      );
    }

    testWidgets('renders empty state when library has no entries', (
      tester,
    ) async {
      var discoverTapped = false;
      await tester.pumpWidget(
        buildTestWidget(onDiscoverTap: () => discoverTapped = true),
      );
      libraryController.add([]);
      await tester.pumpAndSettle();

      expect(find.byType(FrameEmptyState), findsOneWidget);
      expect(find.text('Your library is empty'), findsOneWidget);

      await tester.tap(find.text('Discover Shows'));
      await tester.pump();
      expect(discoverTapped, isTrue);
    });

    testWidgets('renders Home sections and quick watch button on Home', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      String? tappedSeriesId;
      await tester.pumpWidget(
        buildTestWidget(onShowTap: (id) => tappedSeriesId = id),
      );
      libraryController.add([entry1, entry2]);
      await tester.pumpAndSettle();

      // Verify sections
      expect(find.byKey(const Key('home_section_to_watch')), findsOneWidget);
      expect(find.byKey(const Key('home_section_completed')), findsOneWidget);

      // Verify show card
      expect(find.text('Breaking Bad'), findsWidgets);
      expect(find.text('Demon Slayer'), findsWidgets);

      // Verify 1-tap quick watch button on Breaking Bad card
      final quickButton = find.byKey(const Key('quick_watch_button_1396'));
      expect(quickButton, findsOneWidget);
      expect(find.text('Watch S1E2'), findsOneWidget);

      // Tap 1-tap watch button
      await tester.tap(quickButton);
      await tester.pump();

      verify(
        () => libraryRepository.markEpisodeWatched(
          uid: testUid,
          profileId: testProfileId,
          seriesId: '1396',
          seriesTitle: 'Breaking Bad',
          episodeKey: 'S1E2',
          posterPath: any(named: 'posterPath'),
          seasonNumber: 1,
          episodeNumber: 2,
        ),
      ).called(1);

      // Tap show card to navigate
      await tester.tap(find.text('Breaking Bad').first);
      await tester.pump();
      expect(tappedSeriesId, '1396');
    });

    testWidgets('profile switcher pill opens bottom sheet with profiles', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      String? selectedProfile;
      var manageTapped = false;

      await tester.pumpWidget(
        buildTestWidget(
          onProfileSelected: (p) => selectedProfile = p,
          onManageProfilesTap: () => manageTapped = true,
        ),
      );
      libraryController.add([entry1]);
      profilesController.add([profile1, profile2]);
      await tester.pumpAndSettle();

      final pill = find.byKey(const Key('library_profile_switcher_pill'));
      expect(pill, findsOneWidget);

      await tester.tap(pill);
      await tester.pumpAndSettle();

      expect(find.text('Who is watching?'), findsOneWidget);
      expect(find.text('Matteo'), findsWidgets);
      expect(find.text('Kids Profile'), findsOneWidget);

      // Tap Kids Profile
      await tester.tap(find.text('Kids Profile'));
      await tester.pumpAndSettle();
      expect(selectedProfile, 'profile-2');

      // Reopen and tap manage profiles
      await tester.tap(pill);
      await tester.pumpAndSettle();

      final manageBtn = find.byKey(const Key('library_manage_profiles_button'));
      expect(manageBtn, findsOneWidget);
      await tester.tap(manageBtn);
      await tester.pumpAndSettle();
      expect(manageTapped, isTrue);
    });

    testWidgets('search query filters entries', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      libraryController.add([entry1, entry2]);
      await tester.pumpAndSettle();

      final searchField = find.byKey(const Key('library_search_field'));
      expect(searchField, findsOneWidget);

      await tester.enterText(searchField, 'Demon');
      await tester.pumpAndSettle();

      expect(find.text('Demon Slayer'), findsWidgets);
      expect(find.text('Breaking Bad'), findsNothing);
    });

    testWidgets('renders cleanly at 200% font scale without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: buildTestWidget(),
        ),
      );
      libraryController.add([entry1, entry2]);
      await tester.pumpAndSettle();

      expect(find.text('Breaking Bad'), findsOneWidget);
      expect(find.text('Demon Slayer'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders all 4 Home sections and airStatus pills', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1200, 2400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final toWatchShow = LibraryEntry(
        seriesId: '10',
        uid: testUid,
        profileId: testProfileId,
        title: 'To Watch Ongoing',
        status: WatchStatus.watching,
        preferredContentLocale: 'en-US',
        seriesStatus: 'Returning Series',
        totalAiredEpisodes: 5,
        watchedEpisodes: const {'S1E1'},
        addedAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );

      final caughtUpShow = LibraryEntry(
        seriesId: '20',
        uid: testUid,
        profileId: testProfileId,
        title: 'Caught Up Ongoing',
        status: WatchStatus.watching,
        preferredContentLocale: 'en-US',
        seriesStatus: 'Returning Series',
        totalAiredEpisodes: 2,
        watchedEpisodes: const {'S1E1', 'S1E2'},
        addedAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );

      final completedShow = LibraryEntry(
        seriesId: '30',
        uid: testUid,
        profileId: testProfileId,
        title: 'Completed Concluded',
        status: WatchStatus.completed,
        preferredContentLocale: 'en-US',
        seriesStatus: 'Ended',
        totalAiredEpisodes: 10,
        watchedEpisodes: const {'S1E1'},
        addedAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );

      final droppedShow = LibraryEntry(
        seriesId: '40',
        uid: testUid,
        profileId: testProfileId,
        title: 'Dropped Show',
        status: WatchStatus.dropped,
        preferredContentLocale: 'en-US',
        addedAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );

      await tester.pumpWidget(buildTestWidget());
      libraryController.add([
        toWatchShow,
        caughtUpShow,
        completedShow,
        droppedShow,
      ]);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_section_to_watch')), findsOneWidget);
      expect(find.byKey(const Key('home_section_caught_up')), findsOneWidget);
      expect(find.byKey(const Key('home_section_completed')), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('home_section_on_hold_dropped')),
        findsOneWidget,
      );

      expect(find.text('Ongoing'), findsWidgets);
      expect(find.text('Concluded'), findsWidgets);
    });

    testWidgets('Unclear entry renders Unclear pill and stays in Caught Up', (
      tester,
    ) async {
      final unclearCaughtUp = LibraryEntry(
        seriesId: '25',
        uid: testUid,
        profileId: testProfileId,
        title: 'My Dress-Up Darling',
        status: WatchStatus.watching,
        preferredContentLocale: 'en-US',
        seriesStatus: 'Unclear',
        totalAiredEpisodes: 12,
        watchedEpisodes: {for (var i = 1; i <= 12; i++) 'S1E$i'},
        addedAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );

      await tester.pumpWidget(buildTestWidget());
      libraryController.add([unclearCaughtUp]);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_section_caught_up')), findsOneWidget);
      expect(find.byKey(const Key('home_section_completed')), findsNothing);
      expect(find.text('Unclear'), findsOneWidget);
    });

    testWidgets(
      'renders Countdown section when entries have upcoming air date',
      (tester) async {
        String? tappedSeriesId;
        final futureDate = DateTime.now()
            .add(const Duration(days: 3))
            .toIso8601String();

        final countdownShow = LibraryEntry(
          seriesId: '50',
          uid: testUid,
          profileId: testProfileId,
          title: 'Upcoming Hit',
          status: WatchStatus.watching,
          preferredContentLocale: 'en-US',
          seriesStatus: 'Returning Series',
          nextAirDate: futureDate,
          nextAirLabel: 'S2E1',
          addedAt: DateTime(2026),
          updatedAt: DateTime(2026),
        );

        await tester.pumpWidget(
          buildTestWidget(onShowTap: (id) => tappedSeriesId = id),
        );
        libraryController.add([countdownShow]);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('home_section_countdown')), findsOneWidget);
        expect(find.byKey(const Key('countdown_card_50')), findsOneWidget);
        expect(find.text('Upcoming Hit'), findsWidgets);

        await tester.tap(find.byKey(const Key('countdown_card_50')));
        expect(tappedSeriesId, '50');
      },
    );

    testWidgets(
      'hides Countdown section when no entries have upcoming air date',
      (tester) async {
        await tester.pumpWidget(buildTestWidget());
        libraryController.add([entry1]);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('home_section_countdown')), findsNothing);
        expect(find.byKey(const Key('home_section_to_watch')), findsOneWidget);
      },
    );

    testWidgets('renders Countdown section cleanly at 200% font scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(() {
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      final futureDate = DateTime.now()
          .add(const Duration(days: 2))
          .toIso8601String();

      final countdownShow = LibraryEntry(
        seriesId: '60',
        uid: testUid,
        profileId: testProfileId,
        title: 'Accessible Show Title',
        status: WatchStatus.watching,
        preferredContentLocale: 'en-US',
        nextAirDate: futureDate,
        nextAirLabel: 'S3',
        addedAt: DateTime(2026),
        updatedAt: DateTime(2026),
      );

      await tester.pumpWidget(buildTestWidget());
      libraryController.add([countdownShow]);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('home_section_countdown')), findsOneWidget);
      expect(find.byKey(const Key('countdown_card_60')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}

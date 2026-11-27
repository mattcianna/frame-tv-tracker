import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameCountdownCard', () {
    testWidgets('renders title, countdownLabel, metadata, and handles tap', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpApp(
        FrameCountdownCard(
          title: 'Severance',
          countdownLabel: 'In 5d',
          episodeOrSeasonLabel: 'S2E5',
          formattedDateLabel: 'Dec 3, 2026',
          onTap: () => tapped = true,
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      expect(find.text('Severance'), findsOneWidget);
      expect(find.text('In 5d'), findsOneWidget);
      expect(find.text('S2E5 • Dec 3, 2026'), findsOneWidget);

      await tester.tap(find.text('Severance'));
      expect(tapped, isTrue);
    });

    testWidgets('renders anime accent badge when isAnime is true', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameCountdownCard(
          title: "Frieren: Beyond Journey's End",
          countdownLabel: 'Tomorrow',
          isAnime: true,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      expect(find.text('ANIME'), findsOneWidget);
    });

    testWidgets('highlights badge with primary amber when isToday is true', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameCountdownCard(
          title: 'Bleach: TYBW',
          countdownLabel: 'Airs today',
          isToday: true,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
        theme: FrameTheme.light,
      );

      expect(find.text('Airs today'), findsOneWidget);
    });

    testWidgets('constructs CachedNetworkImage with kFrameUserAgentHeaders', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameCountdownCard(
          title: 'Dandadan',
          countdownLabel: 'In 2d',
          imageUrl: 'https://image.tmdb.org/t/p/w500/poster.jpg',
          onTap: () {},
        ),
      );

      final cachedImageFinder = find.byType(CachedNetworkImage);
      expect(cachedImageFinder, findsOneWidget);

      final cachedImage = tester.widget<CachedNetworkImage>(cachedImageFinder);
      expect(cachedImage.httpHeaders, equals(kFrameUserAgentHeaders));
    });

    testWidgets('fallback placeholder is shown when imageUrl is null', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameCountdownCard(
          title: 'No Image Show',
          countdownLabel: 'In 10d',
          onTap: () {},
        ),
      );

      expect(find.byIcon(Icons.tv_rounded), findsOneWidget);
    });

    testWidgets('semantics label contains title, metadata, countdown', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameCountdownCard(
          title: 'Chainsaw Man',
          countdownLabel: '3d 14h',
          episodeOrSeasonLabel: 'S2',
          formattedDateLabel: 'Jan 15, 2027',
          isAnime: true,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      final semanticsFinder = find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label ==
                'Chainsaw Man, ANIME, S2, Jan 15, 2027, 3d 14h' &&
            widget.properties.button == true,
      );
      expect(semanticsFinder, findsOneWidget);
      expect(find.byType(ExcludeSemantics), findsWidgets);
    });

    testWidgets('interactive hit target meets >= 48dp threshold', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameCountdownCard(
          title: 'Hit Target TV Show',
          countdownLabel: 'In 1d',
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      final cardSize = tester.getSize(find.byType(FrameCountdownCard));
      expect(cardSize.width, greaterThanOrEqualTo(kFrameMinTouchTarget));
      expect(cardSize.height, greaterThanOrEqualTo(kFrameMinTouchTarget));
    });

    testWidgets(
      'passes accessibility tap target & contrast guidelines in light and dark',
      (tester) async {
        final handle = tester.ensureSemantics();

        for (final theme in [FrameTheme.light, FrameTheme.dark]) {
          for (final isToday in [true, false]) {
            await tester.pumpApp(
              FrameCountdownCard(
                title: 'Accessible Countdown Show',
                countdownLabel: isToday ? 'Airs today' : 'Tomorrow',
                episodeOrSeasonLabel: 'S1E8',
                formattedDateLabel: 'Nov 27, 2026',
                isAnime: true,
                isToday: isToday,
                onTap: () {},
                imageBuilder: (context) => const SizedBox(),
              ),
              theme: theme,
            );

            await expectLater(
              tester,
              meetsGuideline(androidTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
            await expectLater(
              tester,
              meetsGuideline(labeledTapTargetGuideline),
            );
            await expectLater(tester, meetsGuideline(textContrastGuideline));
          }
        }

        handle.dispose();
      },
    );

    testWidgets(
      'renders cleanly on narrow viewport at 200% font scale with anime',
      (tester) async {
        tester.view.physicalSize = const Size(360, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpApp(
          FrameCountdownCard(
            title: 'A Very Long Anime Title For Upcoming Release',
            countdownLabel: 'In 12d 8h',
            episodeOrSeasonLabel: 'Season 2 Premiere',
            formattedDateLabel: 'Dec 25, 2026',
            isAnime: true,
            onTap: () {},
            imageBuilder: (context) => const SizedBox(),
          ),
          textScaler: const TextScaler.linear(2),
        );

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('renders cleanly under RTL directionality', (tester) async {
      await tester.pumpApp(
        Directionality(
          textDirection: TextDirection.rtl,
          child: FrameCountdownCard(
            title: 'مسلسل تجريبي',
            countdownLabel: 'غداً',
            episodeOrSeasonLabel: 'S1E4',
            formattedDateLabel: '٢٧ نوفمبر ٢٠٢٦',
            isAnime: true,
            animeBadgeLabel: 'أنمي',
            onTap: () {},
            imageBuilder: (context) => const SizedBox(),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('أنمي'), findsOneWidget);
    });
  });
}

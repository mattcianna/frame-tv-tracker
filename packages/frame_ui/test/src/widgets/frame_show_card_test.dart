import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frame_ui/frame_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('FrameShowCard', () {
    testWidgets('renders title, subtitle, and handles tap callback', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpApp(
        FrameShowCard(
          title: 'Severance',
          subtitle: 'Apple TV+ • 2022',
          onTap: () => tapped = true,
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      expect(find.text('Severance'), findsOneWidget);
      expect(find.text('Apple TV+ • 2022'), findsOneWidget);

      await tester.tap(find.text('Severance'));
      expect(tapped, isTrue);
    });

    testWidgets('renders anime accent badge when isAnime is true', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameShowCard(
          title: "Frieren: Beyond Journey's End",
          isAnime: true,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      expect(find.text('ANIME'), findsOneWidget);
    });

    testWidgets('renders unwatched badge when unwatchedCount > 0', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameShowCard(
          title: 'Breaking Bad',
          unwatchedCount: 4,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      expect(find.text('+4'), findsOneWidget);
    });

    testWidgets('renders progress bar when progress provided', (tester) async {
      await tester.pumpApp(
        FrameShowCard(
          title: 'Dandadan',
          progress: 0.6,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('renders statusChip when provided', (tester) async {
      await tester.pumpApp(
        FrameShowCard(
          title: 'Succession',
          statusChip: const Text('Watching Status'),
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      expect(find.text('Watching Status'), findsOneWidget);
    });

    testWidgets('constructs CachedNetworkImage with kFrameUserAgentHeaders', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameShowCard(
          title: 'Attack on Titan',
          imageUrl: 'https://image.tmdb.org/t/p/w500/poster.jpg',
          onTap: () {},
        ),
      );

      final cachedImageFinder = find.byType(CachedNetworkImage);
      expect(cachedImageFinder, findsOneWidget);

      final cachedImage = tester.widget<CachedNetworkImage>(cachedImageFinder);
      expect(cachedImage.httpHeaders, equals(kFrameUserAgentHeaders));
      expect(cachedImage.httpHeaders?['User-Agent'], equals(kFrameUserAgent));
    });

    testWidgets('fallback placeholder is shown when imageUrl is null', (
      tester,
    ) async {
      await tester.pumpApp(FrameShowCard(title: 'No Image Show', onTap: () {}));

      expect(find.byIcon(Icons.tv_rounded), findsOneWidget);
    });

    testWidgets(
      'semantics label contains title, anime, unwatched count, progress',
      (tester) async {
        await tester.pumpApp(
          FrameShowCard(
            title: 'Frieren',
            isAnime: true,
            subtitle: 'Madhouse',
            unwatchedCount: 3,
            progress: 0.75,
            onTap: () {},
            imageBuilder: (context) => const SizedBox(),
          ),
        );

        final semanticsFinder = find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.label ==
                  'Frieren, Anime, Madhouse, 3 unwatched episodes, 75% watched',
        );
        expect(semanticsFinder, findsOneWidget);
      },
    );

    testWidgets('interactive hit target meets >= 48x48dp threshold', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameShowCard(
          title: 'Hit Target TV Show',
          width: 180,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
      );

      final cardSize = tester.getSize(find.byType(FrameShowCard));
      expect(cardSize.width, greaterThanOrEqualTo(kFrameMinTouchTarget));
      expect(cardSize.height, greaterThanOrEqualTo(kFrameMinTouchTarget));
    });

    testWidgets('renders footerAction independently outside card tap target', (
      tester,
    ) async {
      var cardTapped = false;
      var footerTapped = false;

      await tester.pumpApp(
        FrameShowCard(
          title: 'Severance',
          onTap: () => cardTapped = true,
          imageBuilder: (context) => const SizedBox(),
          footerAction: FilledButton(
            onPressed: () => footerTapped = true,
            child: const Text('Watch S1E5'),
          ),
        ),
      );

      await tester.tap(find.text('Watch S1E5'));
      await tester.pump();
      expect(footerTapped, isTrue);
      expect(cardTapped, isFalse);

      await tester.tap(find.text('Severance'));
      await tester.pump();
      expect(cardTapped, isTrue);
    });

    testWidgets(
      'passes accessibility tap target guidelines in light and dark',
      (tester) async {
        final handle = tester.ensureSemantics();

        for (final theme in [FrameTheme.light, FrameTheme.dark]) {
          await tester.pumpApp(
            FrameShowCard(
              title: 'Accessible TV Show',
              subtitle: 'Drama • 2024',
              isAnime: true,
              unwatchedCount: 2,
              onTap: () {},
              imageBuilder: (context) => const SizedBox(),
            ),
            theme: theme,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        }

        handle.dispose();
      },
    );

    testWidgets('renders cleanly on small viewport at 200% font scaling', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpApp(
        FrameShowCard(
          title: 'A Very Long TV Show Title That Wraps Nicely Across Lines',
          subtitle: 'Streaming Network and Studio',
          unwatchedCount: 12,
          progress: 0.45,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
        textScaler: const TextScaler.linear(2),
      );

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders airStatusLabel for Ongoing and Concluded shows', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameShowCard(
          title: 'Severance',
          airStatusLabel: 'Ongoing',
          isConcluded: false,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
        theme: FrameTheme.light,
      );

      expect(find.text('Ongoing'), findsOneWidget);
      expect(find.bySemanticsLabel('Severance, Ongoing'), findsOneWidget);

      await tester.pumpApp(
        FrameShowCard(
          title: 'Breaking Bad',
          airStatusLabel: 'Concluded',
          isConcluded: true,
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
        theme: FrameTheme.dark,
      );

      expect(find.text('Concluded'), findsOneWidget);
      expect(find.bySemanticsLabel('Breaking Bad, Concluded'), findsOneWidget);
    });

    testWidgets('renders FrameAirStatus.unclear badge in light theme', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameShowCard(
          title: 'No Game No Life',
          airStatus: FrameAirStatus.unclear,
          airStatusLabel: 'Unclear',
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
        theme: FrameTheme.light,
      );

      expect(find.text('Unclear'), findsOneWidget);
      expect(find.bySemanticsLabel('No Game No Life, Unclear'), findsOneWidget);

      final textWidget = tester.widget<Text>(find.text('Unclear'));
      final colors = FrameTheme.light.colorScheme;
      expect(textWidget.style?.color, equals(colors.onSurfaceVariant));

      final containerFinder = find.ancestor(
        of: find.text('Unclear'),
        matching: find.byType(Container),
      );
      final container = tester.widget<Container>(containerFinder.first);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, equals(colors.surfaceContainerHighest));
      expect(
        decoration.border,
        equals(Border.all(color: colors.outlineVariant, width: 0.75)),
      );
    });

    testWidgets('renders FrameAirStatus.unclear badge in dark theme', (
      tester,
    ) async {
      await tester.pumpApp(
        FrameShowCard(
          title: 'No Game No Life',
          airStatus: FrameAirStatus.unclear,
          airStatusLabel: 'Unclear',
          onTap: () {},
          imageBuilder: (context) => const SizedBox(),
        ),
        theme: FrameTheme.dark,
      );

      expect(find.text('Unclear'), findsOneWidget);
      expect(find.bySemanticsLabel('No Game No Life, Unclear'), findsOneWidget);

      final textWidget = tester.widget<Text>(find.text('Unclear'));
      final colors = FrameTheme.dark.colorScheme;
      expect(textWidget.style?.color, equals(colors.onSurfaceVariant));

      final containerFinder = find.ancestor(
        of: find.text('Unclear'),
        matching: find.byType(Container),
      );
      final container = tester.widget<Container>(containerFinder.first);
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, equals(colors.surfaceContainerHighest));
      expect(
        decoration.border,
        equals(Border.all(color: colors.outlineVariant, width: 0.75)),
      );
    });

    testWidgets(
      'airStatus parameter resolves ongoing, concluded, and unclear cleanly',
      (tester) async {
        await tester.pumpApp(
          FrameShowCard(
            title: 'Solo Leveling',
            airStatus: FrameAirStatus.ongoing,
            airStatusLabel: 'Ongoing',
            onTap: () {},
            imageBuilder: (context) => const SizedBox(),
          ),
          theme: FrameTheme.light,
        );

        final ongoingText = tester.widget<Text>(find.text('Ongoing'));
        expect(
          ongoingText.style?.color,
          equals(FrameTheme.light.colorScheme.tertiary),
        );

        await tester.pumpApp(
          FrameShowCard(
            title: 'Fullmetal Alchemist',
            airStatus: FrameAirStatus.concluded,
            airStatusLabel: 'Concluded',
            onTap: () {},
            imageBuilder: (context) => const SizedBox(),
          ),
          theme: FrameTheme.light,
        );

        final concludedText = tester.widget<Text>(find.text('Concluded'));
        expect(
          concludedText.style?.color,
          equals(FrameTheme.light.colorScheme.onSecondaryContainer),
        );
      },
    );

    testWidgets(
      'passes accessibility and text contrast checks for unclear air status',
      (tester) async {
        final handle = tester.ensureSemantics();

        for (final theme in [FrameTheme.light, FrameTheme.dark]) {
          await tester.pumpApp(
            FrameShowCard(
              title: 'Pending Series',
              subtitle: 'Mystery • TBA',
              airStatus: FrameAirStatus.unclear,
              airStatusLabel: 'Unclear',
              onTap: () {},
              imageBuilder: (context) => const SizedBox(),
            ),
            theme: theme,
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }

        handle.dispose();
      },
    );
  });
}

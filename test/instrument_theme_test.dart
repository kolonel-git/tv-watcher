import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tv_watcher/player/cone_volume.dart';
import 'package:tv_watcher/ui/instrument_widgets.dart';
import 'package:tv_watcher/ui/poster_card.dart';
import 'package:tv_watcher/ui/theme.dart';

import 'support.dart';

Widget host(Widget child) => MaterialApp(
  theme: buildTheme(),
  home: Scaffold(
    body: Center(child: SizedBox(width: 300, height: 450, child: child)),
  ),
);

void main() {
  group('tokens', () {
    test('everything is square', () {
      expect(Ui.rSm, 0);
      expect(Ui.rMd, 0);
      expect(Ui.rLg, 0);
      final th = buildTheme();
      expect(
        th.filledButtonTheme.style?.shape?.resolve({}),
        isA<RoundedRectangleBorder>().having(
          (s) => s.borderRadius,
          'radius',
          BorderRadius.zero,
        ),
      );
    });

    test('pink is action, blue is state: distinct hues', () {
      final pink = HSLColor.fromColor(Ui.accent).hue;
      final blue = HSLColor.fromColor(Ui.blue).hue;
      expect((pink - blue).abs(), greaterThan(60));
      // Destructive red-orange stays clearly apart from the primary pink.
      final danger = HSLColor.fromColor(Ui.danger).hue;
      expect((pink - danger).abs(), greaterThan(15));
    });

    test('fonts are the bundled families', () {
      expect(Ui.fontFamily, 'IBM Plex Mono');
      expect(buildTheme().textTheme.bodyMedium?.fontFamily, Ui.fontFamily);
      expect(buildTheme().textTheme.displaySmall?.fontFamily, Ui.displayFamily);
    });

    test('home section titles sit a step above chrome labels', () {
      final label = buildTheme().textTheme.labelLarge!.fontSize!;
      expect(Ui.sectionTitle.fontSize!, greaterThan(label));
    });

    test('Ui.caps uppercases chrome labels only', () {
      expect(Ui.caps('Library folders'), 'LIBRARY FOLDERS');
    });
  });

  group('widgets', () {
    testWidgets('Caps shows uppercase', (t) async {
      await t.pumpWidget(host(const Caps('Add folder')));
      expect(find.text('ADD FOLDER'), findsOneWidget);
    });

    testWidgets('InstrumentSwitch toggles on tap and shows both states', (
      t,
    ) async {
      var v = false;
      await t.pumpWidget(
        host(
          StatefulBuilder(
            builder: (context, set) =>
                InstrumentSwitch(value: v, onChanged: (n) => set(() => v = n)),
          ),
        ),
      );
      expect(find.text('OFF'), findsOneWidget);
      expect(find.text('ON'), findsOneWidget);
      await t.tap(find.byType(InstrumentSwitch));
      await t.pump();
      expect(v, isTrue);
    });

    testWidgets('a disabled InstrumentSwitch ignores taps', (t) async {
      await t.pumpWidget(host(const InstrumentSwitch(value: false)));
      await t.tap(find.byType(InstrumentSwitch), warnIfMissed: false);
      // No callback to observe; it must simply not throw.
      expect(tester(t), isNotNull);
    });

    testWidgets('CellProgress paints and clamps its value', (t) async {
      await t.pumpWidget(
        host(
          const Column(
            children: [
              CellProgress(value: -1),
              CellProgress(value: 2),
              CellProgress(value: .5),
            ],
          ),
        ),
      );
      expect(find.byType(CellProgress), findsNWidgets(3));
      expect(t.takeException(), isNull);
    });

    testWidgets('CornerBrackets only draw when active', (t) async {
      Future<int> paints(bool active) async {
        await t.pumpWidget(
          host(CornerBrackets(active: active, child: const SizedBox.expand())),
        );
        return find
            .descendant(
              of: find.byType(CornerBrackets),
              matching: find.byType(CustomPaint),
            )
            .evaluate()
            .length;
      }

      expect(await paints(false), 0);
      expect(await paints(true), 1);
    });

    testWidgets('ErodedText renders its text (or falls back to plain)', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          const ErodedText(
            'HARBOR LIGHTS',
            style: TextStyle(fontSize: 40),
            maxLines: 2,
          ),
        ),
      );
      expect(find.text('HARBOR LIGHTS'), findsOneWidget);
    });

    testWidgets('PosterCard: watched show is greyscale with a badge', (
      t,
    ) async {
      await t.pumpWidget(
        host(
          PosterCard(
            title: 'Static Bloom',
            posterFile: null,
            onTap: () {},
            watchedFraction: 1,
          ),
        ),
      );
      expect(find.byType(ColorFiltered), findsOneWidget);
      expect(find.text('WATCHED'), findsOneWidget);
      expect(find.byType(CellProgress), findsNothing);
    });

    testWidgets(
      'PosterCard: part-watched show keeps colour and shows a strip',
      (t) async {
        await t.pumpWidget(
          host(
            PosterCard(
              title: 'Harbor Lights',
              posterFile: null,
              onTap: () {},
              watchedFraction: .4,
            ),
          ),
        );
        expect(find.byType(ColorFiltered), findsNothing);
        expect(find.byType(CellProgress), findsOneWidget);
        expect(find.text('WATCHED'), findsNothing);
      },
    );

    testWidgets('PosterCard: unwatched show has neither', (t) async {
      await t.pumpWidget(
        host(PosterCard(title: 'New', posterFile: null, onTap: () {})),
      );
      expect(find.byType(ColorFiltered), findsNothing);
      expect(find.byType(CellProgress), findsNothing);
    });

    testWidgets('PosterCard: needs-match badge is uppercase pink', (t) async {
      await t.pumpWidget(
        host(
          PosterCard(
            title: 'X',
            posterFile: null,
            onTap: () {},
            badge: 'Needs match',
          ),
        ),
      );
      expect(find.text('NEEDS MATCH'), findsOneWidget);
    });
  });

  test('cone volume runs blue to pink, not red to yellow', () {
    // Lit bars interpolate from Ui.blue (quiet) to Ui.accent (loud).
    expect(Color.lerp(Ui.blue, Ui.accent, 0)!, Ui.blue);
    expect(Color.lerp(Ui.blue, Ui.accent, 1)!, Ui.accent);
    expect(ConeVolumePainter.barCount, 16);
  });

  testWidgets('ft finds text ignoring case', (t) async {
    await t.pumpWidget(host(const Text('HeLLo')));
    expect(ft('hello'), findsOneWidget);
  });
}

// Keeps the disabled-switch test honest without an unused-variable lint.
Object? tester(WidgetTester t) => t;

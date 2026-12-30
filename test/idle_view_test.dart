import 'dart:async';
import 'dart:math' as math;

import 'package:drift/drift.dart' show InsertMode, Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pickstock/app.dart';
import 'package:pickstock/data/quote/quote.dart';
import 'package:pickstock/l10n/app_localizations.dart';
import 'package:pickstock/l10n/localization_delegates.dart';
import 'package:pickstock/repo/db/app_database.dart';
import 'package:pickstock/repo/price_repo.dart';
import 'package:pickstock/repo/settings/settings_repo.dart';
import 'package:pickstock/repo/theme_repo.dart';
import 'package:pickstock/ui/ingest_view_model.dart';
import 'package:pickstock/ui/report/widgets/jobs_button.dart';
import 'package:pickstock/ui/settings/widgets/settings_dialog.dart';
import 'package:pickstock/ui/snapshot/market_leaders_view_model.dart';
import 'package:pickstock/ui/snapshot/snapshot_view_model.dart';
import 'package:pickstock/ui/snapshot/widgets/snapshot_idle_view.dart';
import 'package:pickstock/ui/snapshot/widgets/snapshot_report.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';

import 'support/test_directory.dart';

const Size _desktopSize = Size(1600, 1200);

void main() {
  setUp(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await registerTestDependencies();
  });

  tearDown(GetIt.I.reset);

  testWidgets('a first launch shows only the introduction', (tester) async {
    await _pumpApp(tester);

    expect(find.text('Select a company'), findsOneWidget);
    // Nothing opened yet, and nothing priced to rank.
    expect(find.text('Recently viewed'), findsNothing);
    expect(find.text('Largest by market value'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ranks the largest companies overall and by sector', (
    tester,
  ) async {
    await _seedCompanies();
    final prices = GetIt.I.get<PriceRepo>();
    final asOf = DateTime(2026, 11, 6, 21);
    Future<void> price(String cik, double perShare) => prices.save(
      cik,
      Quote(pricePerShare: perShare, asOf: asOf, isQuoted: true),
    );
    // Apple $4.45T and NVIDIA $3.65T in tech, Microsoft $3.00T in tech too,
    // Berkshire $1.08T on its own in finance.
    await price(_apple, 300);
    await price(_nvidia, 150);
    await price(_microsoft, 400);
    await price(_berkshire, 500);

    await _pumpApp(tester);

    expect(find.text('Largest by market value'), findsOneWidget);
    double top(String text) => tester.getTopLeft(find.text(text).first).dy;
    expect(top(r'$4.45T'), lessThan(top(r'$3.65T')));
    expect(top(r'$3.65T'), lessThan(top(r'$3.00T')));
    expect(top(r'$3.00T'), lessThan(top(r'$1.08T')));
    expect(
      find.text('Share price × shares outstanding. Prices as of 6 Nov 21:00.'),
      findsOneWidget,
    );

    // Each again in its own sector, in the filter's order: tech, then
    // finance, which holds Berkshire alone.
    expect(find.text('Largest by sector'), findsOneWidget);
    // Tagged with their sector in the overall ranking only: three tech tags
    // and one finance tag there, none in the sector rankings below, which
    // would double them.
    expect(
      find.descendant(
        of: find.byType(OutlineBadge),
        matching: find.text('Tech'),
      ),
      findsNWidgets(3),
    );
    expect(
      find.descendant(
        of: find.byType(OutlineBadge),
        matching: find.text('Finance'),
      ),
      findsOneWidget,
    );
    expect(find.text(r'$4.45T'), findsNWidgets(2));
    expect(find.text(r'$1.08T'), findsNWidgets(2));
    // Berkshire trades only under share classes, so the first of them.
    expect(find.text('BRK-A'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sector button scrolls to its table and hides nothing', (
    tester,
  ) async {
    await _seedCompanies();
    final prices = GetIt.I.get<PriceRepo>();
    for (final (cik, billions, shares) in [
      (_apple, 500.0, 14.84),
      (_nvidia, 300.0, 24.3),
      (_microsoft, 200.0, 7.5),
      (_berkshire, 100.0, 2.16),
    ]) {
      await prices.save(cik, Quote.entered(billions / shares));
    }
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1100, 420);
    await tester.pumpAndSettle();

    final finance = find.widgetWithText(OutlineButton, 'Finance');
    await tester.scrollUntilVisible(
      finance,
      100,
      scrollable: find
          .descendant(
            of: find.byType(SnapshotIdleView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    Finder heading(String sector) => find.descendant(
      of: _headings,
      matching: find.text(sector, skipOffstage: false),
      skipOffstage: false,
    );
    bool isInWindow(Finder finder) {
      final top = tester.getTopLeft(finder).dy;
      return top >= 0 && top < 420;
    }

    expect(isInWindow(heading('Finance')), isFalse);
    await tester.tap(finance);
    await tester.pumpAndSettle();

    expect(isInWindow(heading('Finance')), isTrue);
    // The sector above keeps its table.
    expect(heading('Tech'), findsOneWidget);

    // From the keyboard, with the button far above what it scrolls to.
    Element label(String text) => tester.element(
      find.descendant(
        of: find.byType(OutlineButton, skipOffstage: false),
        matching: find.text(text, skipOffstage: false),
        skipOffstage: false,
      ),
    );
    Focus.of(label('Tech')).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(primaryFocus, Focus.of(label('Finance')));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(isInWindow(heading('Finance')), isTrue);

    // Tab goes on with that sector's companies, in view.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final focused = find.byElementPredicate(
      (element) => element == primaryFocus!.context,
    );
    expect(
      find.descendant(of: focused, matching: find.text('BRK-A')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a tab for each size, ranked from one in each', (tester) async {
    await _seedSizes([
      (7372, [12, 3, 0, 2, 1]),
      (6331, [1, 0, 0, 1, 0]),
    ]);
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1600, 2400);
    await tester.pumpAndSettle();

    // Largest first, each with its range, whichever is picked.
    const tabs = {
      'Mega cap': r'$40B or more',
      'Large cap': r'$10B to $40B',
      'Mid cap': r'$3B to $10B',
      'Small cap': r'$1B to $3B',
      'Micro cap': r'$1B or less',
    };
    var previous = Offset.zero;
    for (final MapEntry(key: name, value: range) in tabs.entries) {
      final tab = _sizeTab(name);
      final Offset(:dx, :dy) = tester.getTopLeft(tab);
      // On the same line, or on the next: the test font is a wide one.
      expect(dy > previous.dy || dx > previous.dx, isTrue, reason: name);
      previous = Offset(dx, dy);
      expect(
        find.descendant(of: tab, matching: find.text(range)),
        findsOneWidget,
      );
    }

    Finder inPane(String text) => find.descendant(
      of: find.byType(SnapshotIdleView),
      matching: find.text(text),
    );
    void expectRank(String ticker, String rank) => expect(
      find.descendant(
        of: find.ancestor(
          of: inPane(ticker).last,
          matching: find.byType(GhostButton),
        ),
        matching: find.text(rank),
      ),
      findsOneWidget,
      reason: ticker,
    );
    List<String> sectorsShown() => [
      for (final text in tester.widgetList<Text>(
        find.descendant(of: _headings, matching: find.byType(Text)),
      ))
        text.data!,
    ];

    // Mega caps to begin with: ten of the twelve, and those that are also in
    // the overall ranking twice.
    expect(sectorsShown(), containsAllInOrder(['Tech', 'Finance']));
    expect(inPane('S7372-0-0'), findsNWidgets(2));
    expect(inPane('S7372-0-9'), findsOneWidget);
    expect(inPane('S7372-0-10'), findsNothing);
    expectRank('S7372-0-0', '1');
    expectRank('S7372-0-9', '10');
    expectRank('S6331-0-0', '1');

    final overallRow = find
        .descendant(
          of: find.byType(SnapshotIdleView),
          matching: find.byType(GhostButton),
        )
        .first;
    final overall = tester.widget(overallRow);
    await tester.tap(_sizeTab('Large cap'));
    await tester.pumpAndSettle();
    expectRank('S7372-1-0', '1');
    expectRank('S7372-1-2', '3');
    // In the overall ranking alone now, which was not built again.
    expect(inPane('S7372-0-0'), findsOneWidget);
    expect(tester.widget(overallRow), same(overall));
    expect(inPane('S7372-0-9'), findsNothing);
    // Finance has no company this large, and no button to go to it.
    expect(sectorsShown(), isNot(contains('Finance')));
    expect(_sectorButton('Finance'), findsNothing);
    expect(_sectorButton('Tech'), findsOneWidget);

    await tester.tap(_sizeTab('Small cap'));
    await tester.pumpAndSettle();
    expectRank('S7372-3-0', '1');
    expectRank('S6331-3-0', '1');

    await tester.tap(_sizeTab('Micro cap'));
    await tester.pumpAndSettle();
    expectRank('S7372-4-0', '1');

    // Nobody is that size: the tab says so and the others stay.
    const empty = 'No sector has a company of this size with a known price.';
    expect(find.text(empty), findsNothing);
    await tester.tap(_sizeTab('Mid cap'));
    await tester.pumpAndSettle();
    expect(find.text(empty), findsOneWidget);
    expect(sectorsShown(), isNot(contains('Tech')));
    for (final name in tabs.keys) {
      expect(_sizeTab(name), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('the size tabs work from the keyboard and say which is picked', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _seedSizes([
      (7372, [1, 1, 1, 1, 1]),
    ]);
    await _pumpApp(tester);
    expect(
      tester.getSemantics(_sizeTab('Mega cap')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );

    Focus.of(tester.element(find.text('Mega cap'))).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(primaryFocus, Focus.of(tester.element(find.text('Large cap'))));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(_sizeTab('Large cap')),
      isSemantics(isButton: true, isSelected: true, hasTapAction: true),
    );
    expect(
      tester.getSemantics(_sizeTab('Mega cap')),
      isSemantics(isButton: true, isSelected: false, hasTapAction: true),
    );
    // The focus stays on the tab, for the next size.
    expect(primaryFocus, Focus.of(tester.element(find.text('Large cap'))));
    semantics.dispose();
  });

  testWidgets('keeps the size picked while the window has no room for it', (
    tester,
  ) async {
    await _seedSizes([
      (7372, [1, 0, 0, 2, 0]),
    ]);
    await _pumpApp(tester);
    await tester.tap(_sizeTab('Small cap'));
    await tester.pumpAndSettle();
    expect(tester.widget<SelectedButton>(_sizeTab('Small cap')).value, isTrue);

    tester.view.physicalSize = const Size(800, 900);
    await tester.pumpAndSettle();
    expect(find.byType(SnapshotIdleView), findsNothing);
    tester.view.physicalSize = _desktopSize;
    await tester.pumpAndSettle();

    expect(tester.widget<SelectedButton>(_sizeTab('Small cap')).value, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all five sizes are in sight in a narrow pane', (tester) async {
    await _seedSizes([
      (7372, [1, 0, 0, 0, 1]),
    ]);
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1000, 1600);
    await tester.pumpAndSettle();
    final pane = tester.getRect(find.byType(SnapshotIdleView));
    // Too narrow for one line.
    expect(
      tester.getTopLeft(_sizeTab('Micro cap')).dy,
      greaterThan(tester.getTopLeft(_sizeTab('Mega cap')).dy),
    );

    for (final size in ['Mega', 'Large', 'Mid', 'Small', 'Micro']) {
      final tab = _sizeTab('$size cap');
      expect(tab.hitTestable(), findsOneWidget);
      expect(tester.getRect(tab).right, lessThanOrEqualTo(pane.right));
      await tester.tap(tab);
      await tester.pumpAndSettle();
      expect(tester.widget<SelectedButton>(tab).value, isTrue);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('builds only the rows near the window, in either layout', (
    tester,
  ) async {
    await _seedSizes([
      for (final sic in [7372, 6331, 8000, 6510, 1311, 4911])
        (sic, [10, 0, 0, 0, 0]),
    ]);
    await _pumpApp(tester);
    Finder heading(String sector) => find.descendant(
      of: _headings,
      matching: find.text(sector, skipOffstage: false),
      skipOffstage: false,
    );

    // Side by side.
    tester.view.physicalSize = const Size(1600, 420);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(heading('Pharma & health')).dx,
      greaterThan(tester.getTopLeft(heading('Tech')).dx),
    );
    expect(heading('Utilities'), findsOneWidget);
    expect(find.text('S4911-0-9', skipOffstage: false), findsNothing);
    expect(tester.takeException(), isNull);

    // One below the other.
    tester.view.physicalSize = const Size(1100, 420);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(heading('Pharma & health')).dx,
      tester.getTopLeft(heading('Tech')).dx,
    );
    expect(heading('Utilities'), findsOneWidget);
    expect(find.text('S4911-0-9', skipOffstage: false), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pressing a small cap opens its report', (tester) async {
    await _seedCompanies();
    await GetIt.I.get<PriceRepo>().save(_apple, Quote.entered(2e9 / 14.84e9));
    await _pumpApp(tester);
    await tester.tap(_sizeTab('Small cap'));
    await tester.pumpAndSettle();

    // In the overall ranking, and in its sector's table.
    final rows = find.descendant(
      of: find.byType(SnapshotIdleView),
      matching: find.text('AAPL'),
    );
    expect(rows, findsNWidgets(2));
    await tester.tap(rows.last);
    await tester.pumpAndSettle();

    expect(find.byType(SnapshotIdleView), findsNothing);
    expect(find.byType(SnapshotReport), findsOneWidget);
    expect(GetIt.I.get<SettingsRepo>().recentTickers.first, 'AAPL');
  });

  testWidgets('Enter opens a company, and the pane goes with its focus', (
    tester,
  ) async {
    await _seedCompanies();
    await GetIt.I.get<PriceRepo>().save(_apple, Quote.entered(100));
    await _pumpApp(tester);
    final row = find
        .descendant(
          of: find.byType(SnapshotIdleView),
          matching: find.text('AAPL'),
        )
        .last;
    await tester.ensureVisible(row);
    Focus.of(tester.element(row)).requestFocus();
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.byType(SnapshotIdleView), findsNothing);
    expect(find.byType(SnapshotReport), findsOneWidget);
    expect(tester.takeException(), isNull);
    // Nothing is left holding the focus: the next Tab finds a control.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(primaryFocus?.context?.mounted, isTrue);
    expect(primaryFocus, isNot(isA<FocusScopeNode>()));
  });

  for (final mode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('the pane can be read by everyone, ${mode.name}', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await _seedSizes([
        (7372, [2, 2, 2, 2, 2]),
      ]);
      final themes = GetIt.I.get<ThemeRepo>();
      tester.view
        ..physicalSize = const Size(1000, 1800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      // The pane alone: the guidelines check everything in the window.
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => SnapshotViewModel()),
            ChangeNotifierProvider(create: (_) => MarketLeadersViewModel()),
          ],
          child: ShadcnApp(
            theme: themes.lightTheme,
            darkTheme: themes.darkTheme,
            themeMode: mode,
            localizationsDelegates: appLocalizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(child: SnapshotIdleView()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Micro cap'), findsOneWidget);

      // The picked size stands out from the strip the tabs are on.
      final colours =
          (mode == ThemeMode.dark ? themes.darkTheme : themes.lightTheme)
              .colorScheme;
      final isFilled = paints..rrect(color: colours.background);
      expect(colours.background, isNot(colours.muted));
      expect(_sizeTab('Mega cap'), isFilled);
      expect(_sizeTab('Large cap'), isNot(isFilled));

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(
        tester,
        meetsGuideline(
          CustomMinimumContrastGuideline(
            finder: find.descendant(
              of: find.byType(SnapshotIdleView),
              matching: find.byType(Text),
            ),
          ),
        ),
      );
      semantics.dispose();
    });
  }

  testWidgets('the Tab key skips no sector beside a longer one', (
    tester,
  ) async {
    // Side by side: a short table and a long one, each way round.
    const counts = [
      (7372, [1, 0, 0, 0, 0]),
      (8000, [10, 0, 0, 0, 0]),
      (6331, [10, 0, 0, 0, 0]),
      (6510, [2, 0, 0, 0, 0]),
    ];
    final expected = await _seedSizes(counts);
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1500, 420);
    await tester.pumpAndSettle();

    /// The company in focus, or `null` on anything else, a row out of sight
    /// included.
    String? focused() {
      final row = primaryFocus!.context!;
      if (row.findAncestorWidgetOfExactType<SnapshotIdleView>() == null) {
        return null;
      }
      return tester
          .widgetList<Text>(
            find.descendant(
              of: find.byElementPredicate((element) => element == row),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data)
          .where(expected.contains)
          .firstOrNull;
    }

    // The real-estate button is the last stop before the companies.
    Focus.of(
      tester.element(
        find.descendant(
          of: find.byType(OutlineButton, skipOffstage: false),
          matching: find.text('Real estate', skipOffstage: false),
          skipOffstage: false,
        ),
      ),
    ).requestFocus();
    await tester.pumpAndSettle();
    final forwards = <String?>[];
    for (var i = 0; i < expected.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      forwards.add(focused());
    }
    expect(expected.difference(forwards.toSet()), isEmpty);

    final backwards = [focused()];
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    for (var i = 1; i < expected.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      backwards.add(focused());
    }
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(backwards, forwards.reversed);
  });

  testWidgets('a sector gone to keeps the focus when another appears', (
    tester,
  ) async {
    await _seedCompanies();
    final prices = GetIt.I.get<PriceRepo>();
    await prices.save(_berkshire, Quote.entered(100));
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1100, 900);
    await tester.pumpAndSettle();

    await tester.ensureVisible(_sectorButton('Finance'));
    await tester.pumpAndSettle();
    await tester.tap(_sectorButton('Finance'));
    await tester.pumpAndSettle();
    final heading = primaryFocus;
    expect(heading?.debugLabel, 'financials');

    // Tech comes before finance, which moves down.
    await prices.save(_apple, Quote.entered(100));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(OutlineButton, 'Tech'), findsOneWidget);
    expect(primaryFocus, heading);
  });

  for (final (layout, width) in [('one column', 1100.0), ('two', 1600.0)]) {
    testWidgets('a company keeps the focus as others arrive, $layout', (
      tester,
    ) async {
      await _seedCompanies();
      final prices = GetIt.I.get<PriceRepo>();
      await prices.save(_nvidia, Quote.entered(10));
      await prices.save(_berkshire, Quote.entered(100));
      await _pumpApp(tester);
      tester.view.physicalSize = Size(width, 1600);
      await tester.pumpAndSettle();
      Finder row(String ticker) => find
          .descendant(
            of: find.byType(SnapshotIdleView),
            matching: find.text(ticker),
          )
          .last;
      FocusNode nodeOf(String ticker) => Focus.of(tester.element(row(ticker)));

      // Another company goes above it in its own table.
      nodeOf('NVDA').requestFocus();
      await tester.pumpAndSettle();
      await prices.save(_apple, Quote.entered(100));
      await tester.pumpAndSettle();
      expect(row('AAPL'), findsOneWidget);
      expect(primaryFocus, nodeOf('NVDA'));

      // Its sector moves up, and down again.
      nodeOf('BRK-A').requestFocus();
      await tester.pumpAndSettle();
      await prices.save(_apple, Quote.entered(1));
      await prices.save(_nvidia, Quote.entered(1));
      await tester.pumpAndSettle();
      expect(_sectorButton('Tech'), findsNothing);
      expect(primaryFocus, nodeOf('BRK-A'));
      await prices.save(_apple, Quote.entered(100));
      await tester.pumpAndSettle();
      expect(_sectorButton('Tech'), findsOneWidget);
      expect(primaryFocus, nodeOf('BRK-A'));

      // It becomes a small cap: its sector goes from this tab, and no company
      // inherits the focus, not even the one that had it before.
      nodeOf('AAPL').requestFocus();
      await tester.pumpAndSettle();
      nodeOf('BRK-A').requestFocus();
      await tester.pumpAndSettle();
      await prices.save(_berkshire, Quote.entered(1));
      await tester.pumpAndSettle();
      expect(_sectorButton('Finance'), findsNothing);
      expect(primaryFocus, isA<FocusScopeNode>());

      // Where the sector stays, its heading takes the focus, and Tab goes on to
      // its first company.
      await prices.save(_nvidia, Quote.entered(10));
      await tester.pumpAndSettle();
      nodeOf('AAPL').requestFocus();
      await tester.pumpAndSettle();
      nodeOf('NVDA').requestFocus();
      await tester.pumpAndSettle();
      await prices.save(_nvidia, Quote.entered(1));
      await tester.pumpAndSettle();
      expect(primaryFocus?.debugLabel, 'technology');
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(primaryFocus, nodeOf('AAPL'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows neither tabs nor tables while the prices are read', (
    tester,
  ) async {
    await _seedSizes([
      (7372, [1, 0, 0, 0, 0]),
    ]);
    final prices = _HeldPriceRepo();
    GetIt.I
      ..unregister<PriceRepo>()
      ..registerSingleton<PriceRepo>(prices);
    // Tall enough for all of the pane.
    tester.view
      ..physicalSize = const Size(1600, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const PickStockApp());
    // Not settled: the placeholders of the overall ranking never stop moving.
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(prices.isAsked, isTrue);
    expect(find.text('Largest by market value'), findsOneWidget);
    expect(find.text('Largest by sector'), findsNothing);
    expect(_sizeTab('Mega cap'), findsNothing);

    prices.release.complete();
    await tester.pumpAndSettle();
    expect(find.text('Largest by sector'), findsOneWidget);
    expect(_sizeTab('Mega cap'), findsOneWidget);
    expect(_sectorButton('Tech'), findsOneWidget);
  });

  testWidgets('ranks a company without a sector overall, with no tabs', (
    tester,
  ) async {
    await _seedCompanies();
    await GetIt.I.get<AppDatabase>().customStatement(
      "UPDATE companies SET sic = NULL WHERE cik = '$_apple'",
    );
    await GetIt.I.get<PriceRepo>().save(_apple, Quote.entered(100));
    await _pumpApp(tester);

    expect(find.text('Largest by market value'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SnapshotIdleView),
        matching: find.text('AAPL'),
      ),
      findsOneWidget,
    );
    expect(find.text('Largest by sector'), findsNothing);
    expect(find.byType(SelectedButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sector button keeps the focus as sectors come and go', (
    tester,
  ) async {
    await _seedCompanies();
    final prices = GetIt.I.get<PriceRepo>();
    await prices.save(_berkshire, Quote.entered(500));
    await _pumpApp(tester);
    FocusNode focusOf(Finder button) => Focus.of(
      tester.element(
        find.descendant(of: button, matching: find.byType(Icon)).first,
      ),
    );
    final company = Focus.of(
      tester.element(
        find
            .descendant(
              of: find.byType(SnapshotIdleView),
              matching: find.text('BRK-A'),
            )
            .first,
      ),
    )..requestFocus();
    await tester.pumpAndSettle();
    focusOf(_sectorButton('Finance')).requestFocus();
    await tester.pumpAndSettle();

    // Tech comes before it, and goes again.
    await prices.save(_apple, Quote.entered(300));
    await tester.pumpAndSettle();
    expect(_sectorButton('Tech'), findsOneWidget);
    expect(primaryFocus, focusOf(_sectorButton('Finance')));
    await prices.clear(_apple);
    await tester.pumpAndSettle();
    expect(_sectorButton('Tech'), findsNothing);
    expect(primaryFocus, focusOf(_sectorButton('Finance')));

    // Its own sector goes: Enter must not open the company focused before.
    await prices.save(_apple, Quote.entered(300));
    await prices.save(_berkshire, Quote.entered(1));
    await tester.pumpAndSettle();
    expect(_sectorButton('Finance'), findsNothing);
    expect(company.context?.mounted, isTrue);
    expect(primaryFocus, isNot(company));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(SnapshotIdleView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a sector gone to that goes away leaves nothing focused', (
    tester,
  ) async {
    await _seedCompanies();
    await GetIt.I.get<PriceRepo>().save(_berkshire, Quote.entered(500));
    await _pumpApp(tester);
    final overall = Focus.of(
      tester.element(
        find
            .descendant(
              of: find.byType(SnapshotIdleView),
              matching: find.text('BRK-A'),
            )
            .first,
      ),
    )..requestFocus();
    await tester.pumpAndSettle();
    await tester.tap(_sectorButton('Finance'));
    await tester.pumpAndSettle();
    expect(primaryFocus?.debugLabel, 'financials');

    await tester.tap(_sizeTab('Small cap'));
    await tester.pumpAndSettle();
    expect(_sectorButton('Finance'), findsNothing);
    expect(overall.context?.mounted, isTrue);
    expect(primaryFocus, isNot(overall));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(SnapshotIdleView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a new price moves a company to its place under another tab', (
    tester,
  ) async {
    await _seedCompanies();
    final prices = GetIt.I.get<PriceRepo>();
    Future<void> worth(String cik, double billions, double shares) =>
        prices.save(cik, Quote.entered(billions / shares));
    await worth(_nvidia, 30, 24.3);
    await worth(_apple, 9.8, 14.84);
    await worth(_microsoft, 10.1, 7.5);
    await worth(_berkshire, 39.97, 2.16);
    await _pumpApp(tester);
    // One column, whose rows have room for the size bars.
    tester.view.physicalSize = const Size(1200, 2400);
    await tester.pumpAndSettle();

    // The rows of the sectors' tables: below the last sector button.
    List<String> tickers() {
      final buttons = find.descendant(
        of: find.byType(SnapshotIdleView),
        matching: find.byType(OutlineButton),
      );
      if (buttons.evaluate().isEmpty) return const [];
      final top = tester.getBottomLeft(buttons.last).dy;
      return [
        for (final row
            in find
                .descendant(
                  of: find.byType(SnapshotIdleView),
                  matching: find.byType(GhostButton),
                )
                .evaluate())
          if (tester.getTopLeft(find.byWidget(row.widget)).dy > top)
            tester
                .widgetList<Text>(
                  find.descendant(
                    of: find.byWidget(row.widget),
                    matching: find.byType(Text),
                  ),
                )
                .elementAt(1)
                .data!,
      ];
    }

    await tester.tap(_sizeTab('Mid cap'));
    await tester.pumpAndSettle();
    expect(tickers(), ['AAPL']);

    await worth(_apple, 10.2, 14.84);
    await tester.pumpAndSettle();
    expect(tickers(), isEmpty);
    expect(_sectorButton('Tech'), findsNothing);

    await tester.tap(_sizeTab('Large cap'));
    await tester.pumpAndSettle();
    expect(tickers(), ['NVDA', 'AAPL', 'MSFT', 'BRK-A']);
    // Shown rounded to the threshold, and still below it.
    expect(find.text(r'$40.0B'), findsNWidgets(2));

    // Each bar is measured against the largest of its own sector and size.
    double bar(String ticker) => tester
        .widget<FractionallySizedBox>(
          find.descendant(
            of: find.ancestor(
              of: find.text(ticker).last,
              matching: find.byType(GhostButton),
            ),
            matching: find.byType(FractionallySizedBox),
          ),
        )
        .widthFactor!;
    expect(bar('NVDA'), 1);
    expect(bar('AAPL'), closeTo(10.2 / 30, 0.001));
    expect(bar('BRK-A'), 1);
    expect(tester.takeException(), isNull);
  });

  for (final isStill in [false, true]) {
    testWidgets('a sector button scrolls in two columns, '
        '${isStill ? 'at once' : 'smoothly'}', (tester) async {
      await _seedSizes([
        for (final sic in [7372, 6331, 8000, 6510, 1311, 4911])
          (sic, [10, 0, 0, 0, 0]),
      ]);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          FakeAccessibilityFeatures(disableAnimations: isStill);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pumpApp(tester);
      tester.view.physicalSize = const Size(1600, 700);
      await tester.pumpAndSettle();
      final button = _sectorButton('Utilities');
      await tester.scrollUntilVisible(
        button,
        100,
        scrollable: find
            .descendant(
              of: find.byType(SnapshotIdleView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      final heading = _heading('Utilities');
      expect(tester.getTopLeft(heading).dy, greaterThan(700));

      await tester.tap(button);
      await tester.pump();
      final first = tester.getTopLeft(heading).dy;
      await tester.pumpAndSettle();
      final settled = tester.getTopLeft(heading).dy;
      expect(settled, inInclusiveRange(0, 700));
      expect(first, isStill ? settled : greaterThan(700));
      // It has a sector beside it, which stays.
      final beside = tester.getTopLeft(_heading('Energy'));
      expect(beside.dy, settled);
      expect(beside.dx, isNot(tester.getTopLeft(heading).dx));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('all five sizes are in sight in the narrowest pane', (
    tester,
  ) async {
    await _seedSizes([
      (7372, [1, 0, 0, 0, 1]),
    ]);
    // The list dragged as wide as it goes, in the narrowest window with both.
    await GetIt.I.get<SettingsRepo>().setMasterPaneWidth(
      ThemeRepo.masterListMaxWidth,
    );
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1000, 3000);
    await tester.pumpAndSettle();
    final pane = tester.getRect(find.byType(SnapshotIdleView));
    for (final size in ['Mega', 'Large', 'Mid', 'Small', 'Micro']) {
      final tab = _sizeTab('$size cap');
      await tester.ensureVisible(tab);
      await tester.pumpAndSettle();
      expect(tab.hitTestable(), findsOneWidget, reason: size);
      expect(tester.getRect(tab).right, lessThanOrEqualTo(pane.right));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a long sector name stays inside its button and the pane', (
    tester,
  ) async {
    await _seedSizes([
      (8000, [1, 0, 0, 0, 0]),
    ]);
    await GetIt.I.get<SettingsRepo>().setMasterPaneWidth(
      ThemeRepo.masterListMaxWidth,
    );
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1000, 6000);
    await tester.pumpAndSettle();
    const name = 'Pharma & health';
    final button = _sectorButton(name);
    expect(
      tester
          .getRect(find.descendant(of: button, matching: find.text(name)))
          .right,
      lessThan(tester.getRect(button).right),
    );
    expect(
      tester.getRect(_heading(name)).right,
      lessThanOrEqualTo(tester.getRect(find.byType(SnapshotIdleView)).right),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a company keeps the focus when its sector moves far away', (
    tester,
  ) async {
    await _seedSizes([
      for (final sic in [7372, 6331, 8000, 1311]) (sic, [10, 0, 0, 0, 0]),
      (4911, [3, 0, 0, 0, 0]),
    ]);
    final database = GetIt.I.get<AppDatabase>();
    final others = [
      for (final row in await database.allPrices())
        if (!row.cik.startsWith('S4911')) row,
    ];
    Future<void> clearOthers() => (database.delete(
      database.sharePrices,
    )..where((row) => row.cik.isIn(others.map((row) => row.cik)))).go();
    await clearOthers();
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1100, 900);
    await tester.pumpAndSettle();
    final pane = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SnapshotIdleView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await Scrollable.ensureVisible(tester.element(_heading('Utilities')));
    await tester.pumpAndSettle();
    final row = find.descendant(
      of: find.byType(SnapshotIdleView),
      matching: find.text('S4911-0-1'),
    );
    final node = Focus.of(tester.element(row.last))..requestFocus();
    await tester.pumpAndSettle();

    // The day's closes: four full sectors go in above it.
    await database.batch(
      (batch) => batch.insertAll(database.sharePrices, others),
    );
    await tester.pumpAndSettle();
    expect(_heading('Energy'), findsOneWidget);
    expect(primaryFocus, node);

    // Tab goes on from there, either way, and shows where it is.
    for (final (isBackwards, neighbour) in [
      (false, 'S4911-0-2'),
      (true, 'S4911-0-0'),
    ]) {
      node.requestFocus();
      await tester.pumpAndSettle();
      pane.position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(primaryFocus, node);
      if (isBackwards) {
        await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (isBackwards) {
        await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      }
      await tester.pumpAndSettle();
      final next = find.byElementPredicate(
        (element) => element == primaryFocus!.context,
      );
      expect(
        find.descendant(of: next, matching: find.text(neighbour)),
        findsOneWidget,
      );
      expect(tester.getTopLeft(next).dy, inInclusiveRange(0, 900));
    }

    // It leaves the table while out of view: the heading takes the focus.
    node.requestFocus();
    await tester.pumpAndSettle();
    pane.position.jumpTo(0);
    await tester.pumpAndSettle();
    await GetIt.I.get<PriceRepo>().clear('S4911-0-1');
    await tester.pumpAndSettle();
    expect(primaryFocus?.debugLabel, 'utilities');
    expect(tester.takeException(), isNull);
  });

  group('wherever the pane is scrolled to, Tab goes on from', () {
    late List<String> order;

    /// Three full sectors in [width], and the pane's scrolling.
    Future<ScrollPosition> open(WidgetTester tester, double width) async {
      await _seedSizes([
        for (final sic in [7372, 8000, 6331]) (sic, [10, 0, 0, 0, 0]),
      ]);
      order = [
        for (final sic in [7372, 8000, 6331])
          for (var i = 0; i < 10; i++) 'S$sic-0-$i',
      ];
      await _pumpApp(tester);
      tester.view.physicalSize = Size(width, 500);
      await tester.pumpAndSettle();
      return tester
          .state<ScrollableState>(
            find
                .descendant(
                  of: find.byType(SnapshotIdleView),
                  matching: find.byType(Scrollable),
                )
                .first,
          )
          .position;
    }

    for (final (layout, width) in [('one column', 1100.0), ('two', 1600.0)]) {
      testWidgets('each company, $layout', (tester) async {
        final position = await open(tester, width);
        for (final from in [0, 1, 9, 10, 19, 20]) {
          for (final step in [1, -1]) {
            for (final isAtEnd in [false, true]) {
              final to = from + step;
              if (to < 0) continue;
              await _focusCompany(tester, position, order[from]);
              position.jumpTo(isAtEnd ? position.maxScrollExtent : 0);
              await tester.pumpAndSettle();
              await _tab(tester, isBackwards: step < 0);
              expect(
                _focusedCompany(tester),
                order[to],
                reason: 'from ${order[from]}, at the end: $isAtEnd',
              );
            }
          }
        }
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a company whose rank changed meanwhile', (tester) async {
      final position = await open(tester, 1100);
      await _focusCompany(tester, position, order[22]);
      position.jumpTo(0);
      await tester.pumpAndSettle();
      // Fifth to third, and the first two change places.
      final prices = GetIt.I.get<PriceRepo>();
      await prices.save(order[24], Quote.entered(3));
      await prices.save(order[21], Quote.entered(2));
      await tester.pumpAndSettle();
      expect(_focusedCompany(tester), order[22]);

      await _tab(tester);
      expect(_focusedCompany(tester), order[23]);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a sector gone to, and its button', (tester) async {
      final position = await open(tester, 1100);
      await tester.scrollUntilVisible(
        _sectorButton('Finance'),
        100,
        scrollable: find
            .descendant(
              of: find.byType(SnapshotIdleView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      final button = Focus.of(
        tester.element(
          find.descendant(
            of: _sectorButton('Finance'),
            matching: find.text('Finance'),
          ),
        ),
      );
      await tester.tap(_sectorButton('Tech'));
      await tester.pumpAndSettle();
      expect(primaryFocus?.debugLabel, 'technology');
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      await _tab(tester);
      expect(_focusedCompany(tester), order.first);

      button.requestFocus();
      await tester.pumpAndSettle();
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      await _tab(tester);
      expect(_focusedCompany(tester), order.first);
    });

    testWidgets('a company the window or a dialog took the focus from', (
      tester,
    ) async {
      final position = await open(tester, 1100);
      await _focusCompany(tester, position, order[15]);
      final node = primaryFocus;
      position.jumpTo(0);
      await tester.pumpAndSettle();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(primaryFocus, isNot(node));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(primaryFocus, node);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.comma);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsDialog), findsOneWidget);
      expect(primaryFocus, isNot(node));
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byType(SettingsDialog), findsNothing);
      expect(primaryFocus, node);
      expect(position.pixels, 0);

      await _tab(tester);
      expect(_focusedCompany(tester), order[16]);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

    testWidgets('nowhere, backwards, to the last company', (tester) async {
      // All of the list beside it is in the window, so that the pane holds the
      // last control there is.
      await GetIt.I.get<SettingsRepo>().setMasterPaneWidth(640);
      await open(tester, 1400);
      tester.view.physicalSize = const Size(1400, 1650);
      await tester.pumpAndSettle();
      primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      final last = find.descendant(
        of: find.byType(SnapshotIdleView),
        matching: find.text(order.last, skipOffstage: false),
        skipOffstage: false,
      );
      expect(last, findsNothing);

      await _tab(tester, isBackwards: true);
      expect(_focusedCompany(tester), order.last);
      expect(last.hitTestable(), findsOneWidget);
      await _tab(tester, isBackwards: true);
      expect(_focusedCompany(tester), order[28]);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('the focus of the company that drops to eleventh goes to the '
      'heading', (tester) async {
    await _seedSizes([
      (7372, [11, 0, 0, 0, 0]),
    ]);
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1600, 2400);
    await tester.pumpAndSettle();
    final prices = GetIt.I.get<PriceRepo>();
    final tenth = find.descendant(
      of: find.byType(SnapshotIdleView),
      matching: find.text('S7372-0-9'),
    );
    Focus.of(tester.element(tenth.last)).requestFocus();
    await tester.pumpAndSettle();

    await prices.save('S7372-0-10', Quote.entered(2));
    await tester.pumpAndSettle();
    expect(tenth, findsNothing);
    expect(primaryFocus?.debugLabel, 'technology');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a data update reaches the rankings on screen', (tester) async {
    await GetIt.I.reset();
    final ingest = FakeBulkIngestRepo()
      ..staged = fakeStagedIngest(testNewerArchiveDate);
    await registerTestDependencies(bulkIngestRepo: ingest);
    await _seedCompanies();
    await GetIt.I.get<PriceRepo>().save(_apple, Quote.entered(10));
    await _pumpApp(tester);
    expect(_sectorButton('Tech'), findsOneWidget);

    final update = tester
        .element(find.byType(SnapshotIdleView))
        .read<IngestViewModel>()
        .applyUpdate();
    await tester.pump();
    await GetIt.I.get<AppDatabase>().customStatement(
      "UPDATE companies SET shares_outstanding = 2e8 WHERE cik = '$_apple'",
    );
    await tester.pump();
    expect(ingest.loads, 1);
    expect(_sectorButton('Tech'), findsOneWidget);
    ingest.finishLoad.complete();
    await update;
    await tester.pumpAndSettle();

    // Worth $2B on the new share count.
    expect(_sectorButton('Tech'), findsNothing);
    await tester.tap(_sizeTab('Small cap'));
    await tester.pumpAndSettle();
    expect(_sectorButton('Tech'), findsOneWidget);
  });

  testWidgets('coming back to the window does not scroll the pane', (
    tester,
  ) async {
    await _seedCompanies();
    await GetIt.I.get<PriceRepo>().save(_apple, Quote.entered(100));
    await _pumpApp(tester);
    tester.view.physicalSize = const Size(1100, 300);
    await tester.pumpAndSettle();
    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(SnapshotIdleView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    Focus.of(
      tester.element(
        find
            .descendant(
              of: find.byType(SnapshotIdleView),
              matching: find.text('AAPL', skipOffstage: false),
              skipOffstage: false,
            )
            .first,
      ),
    ).requestFocus();
    await tester.pumpAndSettle();
    final focused = primaryFocus;
    final end = scrollable.position.maxScrollExtent;
    expect(end, greaterThan(300));
    scrollable.position.jumpTo(end);
    await tester.pumpAndSettle();

    // The desktop takes the focus away with the window, and gives it back.
    FocusManager.instance.rootScope.requestScopeFocus();
    await tester.pumpAndSettle();
    expect(primaryFocus, isNot(focused));
    focused!.requestFocus();
    await tester.pumpAndSettle();

    expect(primaryFocus, focused);
    expect(scrollable.position.pixels, end);
  });

  testWidgets('the Tab key goes through the pane in order', (tester) async {
    await _seedCompanies();
    final prices = GetIt.I.get<PriceRepo>();
    for (final (cik, billions, shares) in [
      (_apple, 500.0, 14.84),
      (_nvidia, 100.0, 24.3),
      (_microsoft, 50.0, 7.5),
      (_berkshire, 200.0, 2.16),
    ]) {
      await prices.save(cik, Quote.entered(billions / shares));
    }
    await _pumpApp(tester);
    // Two columns, with most of the pane out of view.
    tester.view.physicalSize = const Size(1500, 420);
    await tester.pumpAndSettle();

    final pane = find.byType(SnapshotIdleView);
    // The ticker, size or sector the focused control shows.
    String focused() {
      final control = primaryFocus!.context!;
      expect(
        control.findAncestorWidgetOfExactType<SnapshotIdleView>(),
        isNotNull,
      );
      return tester
          .widgetList<Text>(
            find.descendant(
              of: find.byElementPredicate((element) => element == control),
              matching: find.byType(Text),
            ),
          )
          .map((text) => text.data ?? '')
          .firstWhere((text) => int.tryParse(text) == null);
    }

    Focus.of(
      tester.element(
        find.descendant(of: pane, matching: find.text('AAPL')).first,
      ),
    ).requestFocus();
    await tester.pumpAndSettle();

    // The overall ranking, the sizes, the sector buttons, then one sector after
    // the other.
    const order = [
      ...['AAPL', 'BRK-A', 'NVDA', 'MSFT'],
      ...['Mega cap', 'Large cap', 'Mid cap', 'Small cap', 'Micro cap'],
      ...['Tech', 'Finance'],
      ...['AAPL', 'NVDA', 'MSFT', 'BRK-A'],
    ];
    final forwards = [focused()];
    while (forwards.length < order.length) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      forwards.add(focused());
    }
    expect(forwards, order);

    // The ring is drawn within the row, which its table would clip it to.
    final row = find.ancestor(
      of: find.byElementPredicate(
        (element) => element == primaryFocus!.context,
      ),
      matching: find.byType(GhostButton),
    );
    final ring = find.descendant(
      of: row,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is DecoratedBox && widget.decoration is ShapeDecoration,
      ),
    );
    expect(tester.getRect(ring), tester.getRect(row));

    final backwards = [focused()];
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    while (backwards.length < order.length) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      backwards.add(focused());
    }
    expect(backwards, order.reversed);

    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    // On past the last company, out of the pane.
    bool isInPane() =>
        primaryFocus!.context!
            .findAncestorWidgetOfExactType<SnapshotIdleView>() !=
        null;
    for (var i = 0; i < order.length; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(isInPane(), isFalse);

    // And round through the window's other controls: in at the top, which is
    // scrolled to again.
    final scrollable = tester.state<ScrollableState>(
      find.descendant(of: pane, matching: find.byType(Scrollable)).first,
    );
    expect(scrollable.position.pixels, greaterThan(0));
    for (var i = 0; i < 40 && !isInPane(); i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
    }
    expect(focused(), order.first);

    // Backwards from the window's first control: in at the bottom.
    scrollable.position.jumpTo(0);
    Focus.of(
      tester.element(
        find
            .descendant(
              of: find.byType(JobsButton),
              matching: find.byType(Icon),
            )
            .first,
      ),
    ).requestFocus();
    await tester.pumpAndSettle();
    expect(isInPane(), isFalse);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(focused(), order.last);
    expect(tester.takeException(), isNull);
  });

  test('quotes the common stock, never a foreign OTC line', () {
    expect(primarySymbol(['JPM', 'JPM-PC', 'VYLD']), 'JPM');
    expect(primarySymbol(['CMCSA', 'CCZ']), 'CMCSA');
    expect(primarySymbol(['ORCL-PD', 'ORCL']), 'ORCL');
    expect(primarySymbol(['BRK-A', 'BRK-B']), 'BRK-A');
    expect(primarySymbol(['BEIGF']), isNull);
    expect(primarySymbol(['BEIGF', 'ONC']), 'ONC');
  });

  testWidgets('remembers the companies opened, across launches', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _search(tester, 'NVDA');
    await _search(tester, 'AAPL');
    await _search(tester, 'NVDA');

    // Most recent first, each company once.
    expect(GetIt.I.get<SettingsRepo>().recentTickers, ['NVDA', 'AAPL']);

    // A new launch, with the remembered list read back from the database.
    await tester.pumpWidget(const SizedBox());
    await GetIt.I.get<SettingsRepo>().load();
    await _pumpApp(tester);

    expect(find.text('Recently viewed'), findsOneWidget);
    final chips = find.ancestor(
      of: find.text('NVDA'),
      matching: find.byType(OutlineButton),
    );
    expect(chips, findsOneWidget);

    await tester.tap(chips);
    await tester.pumpAndSettle();
    expect(find.text('Recently viewed'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps no more than ten companies', (tester) async {
    final settings = GetIt.I.get<SettingsRepo>();
    await settings.setRecentTickers([for (var i = 0; i < 10; i++) 'T$i']);
    await _pumpApp(tester);
    await _search(tester, 'AAPL');

    final recent = settings.recentTickers;
    expect(recent, hasLength(10));
    expect(recent.first, 'AAPL');
    expect(recent, isNot(contains('T9')));
  });
}

/// Stored prices that take until [release] to be read.
class _HeldPriceRepo extends LocalPriceRepo {
  final Completer<void> release = Completer();
  bool isAsked = false;

  @override
  Future<Map<String, Quote>> allPrices() async {
    isAsked = true;
    await release.future;
    return super.allPrices();
  }
}

Finder _sizeTab(String name) => find.widgetWithText(SelectedButton, name);

/// The button in the pane, not the filter above the list.
Finder _sectorButton(String sector) => find.descendant(
  of: find.byType(SnapshotIdleView),
  matching: find.widgetWithText(OutlineButton, sector),
);

/// The headings of the sectors' tables, those out of view included.
final Finder _headings = find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.header == true,
  skipOffstage: false,
);

Finder _heading(String sector) => find.descendant(
  of: _headings,
  matching: find.text(sector, skipOffstage: false),
  skipOffstage: false,
);

/// Focuses [ticker] in its sector's table, scrolling to where it is built.
Future<void> _focusCompany(
  WidgetTester tester,
  ScrollPosition position,
  String ticker,
) async {
  final rows = find.descendant(
    of: find.byType(SnapshotIdleView),
    matching: find.text(ticker, skipOffstage: false),
    skipOffstage: false,
  );
  final heading = _heading(switch (ticker.substring(1, 5)) {
    '7372' => 'Tech',
    '8000' => 'Pharma & health',
    _ => 'Finance',
  });
  await Scrollable.ensureVisible(tester.element(heading));
  await tester.pumpAndSettle();
  position.jumpTo(math.min(position.pixels + 100, position.maxScrollExtent));
  await tester.pumpAndSettle();
  Focus.of(tester.element(rows.last)).requestFocus();
  await tester.pumpAndSettle();
  expect(_focusedCompany(tester), ticker);
}

/// The company whose row has the focus, if one has.
String? _focusedCompany(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byElementPredicate(
          (element) => element == primaryFocus?.context,
          skipOffstage: false,
        ),
        matching: find.byType(Text, skipOffstage: false),
        skipOffstage: false,
      ),
    )
    .map((text) => text.data ?? '')
    .where(RegExp(r'^S\d{4}-\d-\d+$').hasMatch)
    .firstOrNull;

Future<void> _tab(WidgetTester tester, {bool isBackwards = false}) async {
  if (isBackwards) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
  await tester.sendKeyEvent(LogicalKeyboardKey.tab);
  if (isBackwards) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
  await tester.pumpAndSettle();
}

const String _apple = '0000320193';
const String _nvidia = '0001045810';
const String _microsoft = '0000789019';
const String _berkshire = '0001067983';

/// Share counts, industries and a year of earnings for four of the test
/// directory's filers: what picks them as worth pricing.
Future<void> _seedCompanies() async {
  final database = GetIt.I.get<AppDatabase>();
  const companies = [
    (_apple, 'Apple Inc.', 3571, 14.84e9, 112e9),
    (_nvidia, 'NVIDIA CORP', 3674, 24.3e9, 73e9),
    (_microsoft, 'MICROSOFT CORP', 7372, 7.5e9, 88e9),
    (_berkshire, 'BERKSHIRE HATHAWAY INC', 6331, 2.16e9, 89e9),
  ];
  await database.batch((batch) {
    batch.insertAll(database.companies, [
      for (final (cik, name, sic, shares, _) in companies)
        CompaniesCompanion.insert(
          cik: cik,
          name: name,
          sic: Value(sic),
          sharesOutstanding: Value(shares),
        ),
    ], mode: InsertMode.insertOrReplace);
    batch.insertAll(database.fiscalYears, [
      for (final (cik, _, _, _, netIncome) in companies)
        FiscalYearsCompanion.insert(
          cik: cik,
          fiscalYear: 2025,
          netIncome: Value(netIncome),
        ),
    ], mode: InsertMode.insertOrReplace);
  });
}

/// Priced companies by industry code, with how many there are of each size, the
/// largest size first. Returns their tickers: the code, the size and the rank.
Future<Set<String>> _seedSizes(List<(int, List<int>)> counts) async {
  const largest = [90e9, 30e9, 9e9, 2.9e9, 0.9e9];
  final tickers = <String>{};
  final database = GetIt.I.get<AppDatabase>();
  await database.batch((batch) {
    for (final (sic, sizes) in counts) {
      for (final (size, count) in sizes.indexed) {
        for (var i = 0; i < count; i++) {
          final id = 'S$sic-$size-$i';
          tickers.add(id);
          batch
            ..insert(
              database.companies,
              CompaniesCompanion.insert(
                cik: id,
                name: 'Company $id',
                sic: Value(sic),
                sharesOutstanding: Value(largest[size] - i * 1e6),
              ),
            )
            ..insert(
              database.tickers,
              TickersCompanion.insert(symbol: id, cik: id, name: id),
            )
            ..insert(
              database.fiscalYears,
              FiscalYearsCompanion.insert(
                cik: id,
                fiscalYear: 2025,
                netIncome: const Value(1e6),
              ),
            )
            ..insert(
              database.sharePrices,
              SharePricesCompanion.insert(
                cik: id,
                pricePerShare: 1,
                asOf: DateTime.now(),
                isQuoted: const Value(true),
              ),
            );
        }
      }
    }
  });
  return tickers;
}

Future<void> _pumpApp(WidgetTester tester) async {
  tester.view
    ..physicalSize = _desktopSize
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const PickStockApp());
  await tester.pumpAndSettle();
}

Future<void> _search(WidgetTester tester, String ticker) async {
  await tester.enterText(find.byType(TextField), ticker);
  await tester.pump();
  await tester.testTextInput.receiveAction(TextInputAction.search);
  await tester.pumpAndSettle();
}

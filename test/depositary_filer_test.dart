import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pickstock/app.dart';
import 'package:pickstock/data/snapshot/company.dart';
import 'package:pickstock/data/snapshot/financial_snapshot.dart';
import 'package:pickstock/data/snapshot/fiscal_year_figures.dart';
import 'package:pickstock/data/snapshot/report_tab.dart';
import 'package:pickstock/data/snapshot/trailing_figures.dart';
import 'package:pickstock/data/valuation/valuation.dart';
import 'package:pickstock/data/valuation/valuation_verdict.dart';
import 'package:pickstock/repo/db/app_database.dart';
import 'package:pickstock/repo/sec/sec_repo.dart';

import 'support/test_directory.dart';

/// Thirteen ordinary shares to each share listed.
const String _beOne = '0001651308';

/// One to one, so its count fits its price.
const String _teva = '0000818686';

/// A second, foreign symbol, and no depositary shares at all.
const String _resMed = '0000943819';

FinancialSnapshot _snapshotOf(String cik) => FinancialSnapshot(
  company: Company(
    ticker: 'EG',
    cik: cik,
    name: 'Example Corp',
    sic: 2834,
    sharesOutstanding: 1484.9e6,
  ),
  years: const [
    FiscalYearFigures(
      fiscalYear: 2024,
      revenue: 3.8e9,
      netIncome: 0.1e9,
      operatingCashFlow: 0.9e9,
      capitalExpenditure: 0.1e9,
      dilutedShares: 1400e6,
    ),
    FiscalYearFigures(
      fiscalYear: 2025,
      revenue: 5.3e9,
      netIncome: 0.29e9,
      operatingCashFlow: 1.13e9,
      capitalExpenditure: 0.1e9,
      dilutedShares: 1474.8e6,
    ),
  ],
  trailing: TrailingFigures(
    periodEnd: DateTime(2026, 9, 30),
    fiscalYear: 2026,
    quarter: 3,
    dilutedShares: 1512e6,
  ),
);

/// Answers every lookup with the BeOne-shaped filer.
class _DepositarySecRepo implements SecRepo {
  const _DepositarySecRepo();

  @override
  Future<FinancialSnapshot> fetchSnapshot(String ticker) async =>
      _snapshotOf(_beOne);
}

void main() {
  group('a price quoted for a depositary share', () {
    final valuation = Valuation(
      snapshot: _snapshotOf(_beOne),
      pricePerShare: 446.82,
    );

    test('is not multiplied by a count of ordinary shares', () {
      expect(Valuation.shareCountOf(_snapshotOf(_beOne)), isNull);
      expect(valuation.marketCap, isNull);
      expect(valuation.enterpriseValue, isNull);
    });

    test('is not set against earnings or value per ordinary share', () {
      expect(valuation.earningsPerShare, isNull);
      expect(valuation.priceEarningsRatio, isNull);
      expect(valuation.fairValueLow, isNull);
      expect(valuation.fairValueHigh, isNull);
      expect(valuation.verdict, ValuationVerdict.unknown);
    });
  });

  test('a filer whose shares match its price is valued as before', () {
    for (final cik in [_teva, _resMed]) {
      final valuation = Valuation(
        snapshot: _snapshotOf(cik),
        pricePerShare: 40,
      );
      expect(valuation.marketCap, 1484.9e6 * 40);
      expect(valuation.earningsPerShare, closeTo(0.29e9 / 1512e6, 1e-9));
      expect(valuation.verdict, isNot(ValuationVerdict.unknown));
    }
  });

  group('in the app', () {
    late AppDatabase database;

    setUp(() async {
      TestWidgetsFlutterBinding.ensureInitialized();
      database = await registerTestDependencies(withFinancials: true);
    });

    tearDown(() async {
      await database.close();
      await GetIt.I.reset();
    });

    test('it is given no size to be ranked by', () async {
      for (final (cik, symbol) in [(_beOne, 'ONC'), (_teva, 'TEVA')]) {
        await database
            .into(database.companies)
            .insert(
              CompaniesCompanion.insert(
                cik: cik,
                name: symbol,
                sharesOutstanding: const Value(1.4e9),
              ),
            );
        await database
            .into(database.tickers)
            .insert(
              TickersCompanion.insert(symbol: symbol, cik: cik, name: symbol),
            );
        await database
            .into(database.fiscalYears)
            .insert(FiscalYearsCompanion.insert(cik: cik, fiscalYear: 2025));
      }

      final samples = await database.sizeSamples(fromYear: 2023, toYear: 2027);
      final ciks = {for (final sample in samples) sample.cik};
      expect(ciks, contains(_teva));
      expect(ciks, isNot(contains(_beOne)));
    });

    testWidgets('its report says why there is no value', (tester) async {
      GetIt.I
        ..unregister<SecRepo>()
        ..registerSingleton<SecRepo>(const _DepositarySecRepo());
      tester.view
        ..physicalSize = const Size(1600, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(const PickStockApp());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apple Inc.'));
      await tester.pumpAndSettle();

      for (final tab in [ReportTab.valuation, ReportTab.expectations]) {
        await openReportTab(tester, tab);
        expect(
          find.textContaining('American depositary share'),
          findsOneWidget,
        );
        expect(find.textContaining('No share count is on file'), findsNothing);
        expect(find.text('Set a price'), findsNothing);
      }
    });
  });
}

import 'dart:async';

import 'package:drift/drift.dart' show InsertMode, Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pickstock/data/quote/quote.dart';
import 'package:pickstock/data/snapshot/company_size.dart';
import 'package:pickstock/data/snapshot/market_leader.dart';
import 'package:pickstock/data/snapshot/sic_sector.dart';
import 'package:pickstock/repo/db/app_database.dart';
import 'package:pickstock/repo/price_repo.dart';
import 'package:pickstock/repo/quote/bulk_price_refresh.dart';
import 'package:pickstock/ui/browse/list_valuation_view_model.dart'
    show listQuoteSpacing;
import 'package:pickstock/ui/snapshot/market_leaders_view_model.dart';
import 'package:pickstock/ui/snapshot/snapshot_view_model.dart'
    show quoteFreshness;

import 'support/test_directory.dart';

const String _apple = '0000320193';
const String _nvidia = '0001045810';
const String _microsoft = '0000789019';
const String _berkshire = '0001067983';

// Plain `test`: the rankings await real database queries, which a widget
// test's fake clock never lets finish.

void main() {
  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  late AppDatabase database;
  late _QuoteRepo quotes;

  Future<void> boot({FakeBulkPriceRepo? closes, bool canQuote = true}) async {
    quotes = _QuoteRepo(isConfigured: canQuote, price: 100);
    database = await registerTestDependencies(
      quoteRepo: quotes,
      bulkPriceRepo: closes,
    );
    // The harness leaves re-quoting off; this is the test of it.
    MarketLeadersViewModel.isRefreshEnabled = true;
    await _seedCompanies(database);
  }

  tearDown(() async {
    await database.close();
    await GetIt.I.reset();
  });

  /// Stores [perShare] for [cik], asked for [age] ago, and true as of then
  /// unless [asOf] says otherwise.
  Future<void> price(
    String cik,
    double perShare, {
    Duration? age,
    DateTime? asOf,
  }) {
    final asked = DateTime.now().subtract(age ?? Duration.zero);
    return GetIt.I.get<PriceRepo>().save(
      cik,
      Quote(
        pricePerShare: perShare,
        asOf: asOf ?? asked,
        isQuoted: true,
        fetchedAt: asked,
      ),
    );
  }

  test('re-quotes the overall ranking once its prices are stale', () async {
    await boot();
    await price(_apple, 300, age: quoteFreshness * 2);
    await price(_nvidia, 150);
    await price(_microsoft, 400);
    await price(_berkshire, 500);
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.ensureFresh();

    // No bulk closes, so a stale price is quoted again, and only that one.
    expect(quotes.requested, ['AAPL']);
  });

  test(
    'with the day\'s closes loaded, a stored close is never re-quoted',
    () async {
      // The rankings are a screen, and a screen is about the day: however
      // long ago the closes were stored, Finnhub is not asked for one of them.
      await boot(closes: FakeBulkPriceRepo({'AAPL': 300}));
      for (final (cik, perShare) in [
        (_apple, 300.0),
        (_nvidia, 150.0),
        (_microsoft, 400.0),
      ]) {
        await price(cik, perShare, age: const Duration(days: 2));
      }
      final viewModel = MarketLeadersViewModel();
      addTearDown(viewModel.dispose);

      await viewModel.ensureFresh();

      expect(viewModel.leaders.first.company.cik, _apple);
      // Berkshire has no price at all, so it alone is asked for.
      expect(quotes.requested, hasLength(1));
      expect(quotes.requested.single, startsWith('BRK'));
    },
  );

  test(
    'with the day\'s closes loaded, a typed price is left alone too',
    () async {
      // The closes and the scan keep the reader's own price; the rankings
      // do not overwrite it with a quote either.
      await boot(closes: FakeBulkPriceRepo({'AAPL': 300}));
      await GetIt.I.get<PriceRepo>().save(_apple, Quote.entered(300));
      await price(_nvidia, 150);
      await price(_microsoft, 400);
      await price(_berkshire, 500);
      final viewModel = MarketLeadersViewModel();
      addTearDown(viewModel.dispose);

      await viewModel.ensureFresh();

      expect(quotes.requested, isEmpty);
      expect(
        (await GetIt.I.get<PriceRepo>().priceFor(_apple))?.isQuoted,
        isFalse,
      );
    },
  );

  test('re-ranks on the stored prices when the day\'s closes land', () async {
    final closes = FakeBulkPriceRepo({'AAPL': 10});
    await boot(closes: closes, canQuote: false);
    // Quoted before the closes' day, so the close replaces it.
    await price(_apple, 300, asOf: DateTime.utc(2026, 11, 6, 21));
    await price(_nvidia, 150);
    await price(_microsoft, 400);
    await price(_berkshire, 500);
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.ensureFresh();
    expect(viewModel.leaders.first.company.cik, _apple);

    // Apple closes at $10, which drops it to the bottom of the ranking
    // without the pane being shown again.
    await GetIt.I.get<BulkPriceRefresh>().refreshIfDue();
    for (var tries = 0; tries < 40; tries++) {
      if (viewModel.leaders.last.company.cik == _apple) break;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(viewModel.leaders.first.company.cik, _nvidia);
    expect(viewModel.leaders.last.company.cik, _apple);
    expect(quotes.requested, isEmpty);
  });

  /// The size Apple is ranked under, or `null` when it is in no group.
  CompanySize? sizeOfApple(MarketLeadersViewModel viewModel) {
    for (final ranking in viewModel.sectorRankings) {
      for (final group in ranking.groups) {
        if (group.leaders.any((leader) => leader.company.cik == _apple)) {
          return group.size;
        }
      }
    }
    return null;
  }

  Future<void> settle(bool Function() isSettled) async {
    for (var tries = 0; tries < 40 && !isSettled(); tries++) {
      await Future<void>.delayed(const Duration(milliseconds: 25));
    }
  }

  test('ranks small companies too, at prices of any age, unquoted', () async {
    await boot();
    await _seedSmallCompanies(database);
    await price('small39', 20, age: const Duration(days: 200));
    MarketLeadersViewModel.isRefreshEnabled = false;
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.ensureFresh();

    final group = viewModel.sectorRankings.single.groups.single;
    expect(group.size, CompanySize.small);
    expect(group.leaders.single.company.cik, 'small39');
    // Not among the companies the overall ranking is drawn from.
    expect(viewModel.leaders, isEmpty);
    expect(quotes.requested, isEmpty);
  });

  test('companies beyond the candidates change no quote or leader', () async {
    await boot();
    for (final cik in [_apple, _nvidia, _microsoft, _berkshire]) {
      await price(cik, 1);
    }
    await _seedSmallCompanies(database);
    for (var i = 0; i < 39; i++) {
      await price('small$i', 1);
    }
    // Long due a quote, were it one of those worth asking for.
    await price('small39', 1, age: const Duration(days: 200));
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.ensureFresh();

    expect(quotes.requested, isEmpty);
    final before = viewModel.leaders;
    expect(before, hasLength(marketLeaderCount));

    // Worth more than any other, and still only in its sector's ranking.
    await price('small39', 1000);
    MarketLeader first() =>
        viewModel.sectorRankings.first.groups.first.leaders.first;
    await settle(() => first().company.cik == 'small39');
    expect(first().company.cik, 'small39');
    expect(viewModel.leaders, before);
  });

  test('leaves out a company listed as a depositary share', () async {
    await boot(canQuote: false);
    // BeOne, whose share stands for thirteen of those it counts.
    const beOne = '0001651308';
    await database.batch((batch) {
      batch
        ..insert(
          database.companies,
          CompaniesCompanion.insert(
            cik: beOne,
            name: 'BeOne Medicines',
            sic: const Value(2834),
            sharesOutstanding: const Value(1.4e9),
          ),
        )
        ..insert(
          database.tickers,
          TickersCompanion.insert(symbol: 'ONC', cik: beOne, name: 'BeOne'),
        )
        ..insert(
          database.fiscalYears,
          FiscalYearsCompanion.insert(
            cik: beOne,
            fiscalYear: 2025,
            netIncome: const Value(1e9),
          ),
        );
    });
    await price(beOne, 300);
    await price(_apple, 1);
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.ensureFresh();

    expect(viewModel.leaders.single.company.cik, _apple);
    expect(viewModel.sectorRankings.single.sector, SicSector.technology);
  });

  test('a price saved anywhere moves a company between sizes', () async {
    await boot(canQuote: false);
    await price(_apple, 9.8e9 / 14.84e9);
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.ensureFresh();
    expect(sizeOfApple(viewModel), CompanySize.mid);

    // Typed in the report, say: nothing tells the rankings but the store.
    final prices = GetIt.I.get<PriceRepo>();
    await prices.save(_apple, Quote.entered(10.2e9 / 14.84e9));
    await settle(() => sizeOfApple(viewModel) == CompanySize.large);
    expect(
      viewModel.sectorRankings.single.groups.single.size,
      CompanySize.large,
    );

    await prices.clear(_apple);
    await settle(() => viewModel.leaders.isEmpty);
    expect(viewModel.sectorRankings, isEmpty);
    expect(viewModel.leaders, isEmpty);
  });

  test('starts on the mega caps and tells of another size once', () async {
    await boot(canQuote: false);
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);
    var told = 0;
    viewModel.addListener(() => told++);
    expect(viewModel.selectedSize, CompanySize.mega);

    viewModel
      ..selectSize(CompanySize.small)
      ..selectSize(CompanySize.small);
    expect(viewModel.selectedSize, CompanySize.small);
    expect(viewModel.selectedGroups, isEmpty);
    expect(told, 1);

    // New prices leave the choice alone.
    await price(_apple, 2e9 / 14.84e9);
    await viewModel.ensureFresh();
    expect(viewModel.selectedSize, CompanySize.small);
    final (sector, group) = viewModel.selectedGroups.single;
    expect(sector, SicSector.technology);
    expect(group.leaders.single.company.cik, _apple);
  });

  test('a price that changes during the first load is not missed', () async {
    await boot(canQuote: false);
    await price(_apple, 9.8e9 / 14.84e9);
    final prices = _ChangingPriceRepo();
    GetIt.I
      ..unregister<PriceRepo>()
      ..registerSingleton<PriceRepo>(prices);
    // Saved once the first read has its answer, and before it is ranked on.
    prices.onRead = () async {
      await prices.save(_apple, Quote.entered(10.2e9 / 14.84e9));
      // Long enough for the change to be announced while the read goes on.
      await Future<void>.delayed(const Duration(milliseconds: 50));
    };
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.ensureFresh();
    await settle(() => sizeOfApple(viewModel) == CompanySize.large);

    expect(sizeOfApple(viewModel), CompanySize.large);
    expect(viewModel.leaders.single.marketCap, closeTo(10.2e9, 1));
  });

  test('the day\'s closes move a company between sizes', () async {
    await boot(
      closes: FakeBulkPriceRepo({'AAPL': 10.2e9 / 14.84e9}),
      canQuote: false,
    );
    // Quoted before the closes' day, so the close replaces it.
    await price(_apple, 9.8e9 / 14.84e9, asOf: DateTime.utc(2026, 11, 6, 21));
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);
    await viewModel.ensureFresh();
    expect(sizeOfApple(viewModel), CompanySize.mid);

    await GetIt.I.get<BulkPriceRefresh>().refreshIfDue();
    await settle(() => sizeOfApple(viewModel) == CompanySize.large);

    expect(sizeOfApple(viewModel), CompanySize.large);
    expect(viewModel.sectorRankings.single.groups, hasLength(1));
  });

  test('closes that land during a round of quotes end it', () async {
    await boot(
      closes: FakeBulkPriceRepo({
        for (final symbol in ['AAPL', 'NVDA', 'MSFT']) symbol: 1,
      }),
    );
    await price(_berkshire, 1);
    // Three companies wait for a quote, and the closes price all of them
    // while the first is being asked for.
    quotes.onAsked = (_) => GetIt.I.get<BulkPriceRefresh>().refreshIfDue();
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.ensureFresh();
    await settle(() => viewModel.leaders.length == 4);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(quotes.requested, hasLength(1));
    expect(viewModel.leaders, hasLength(4));
    expect(
      viewModel.leaders.map((leader) => leader.quote.pricePerShare),
      everyElement(1),
    );
    expect(sizeOfApple(viewModel), CompanySize.large);
  });

  test('closes that land during a round move a company, and the round '
      'gives way to one for whoever they left out', () async {
    await boot(
      closes: FakeBulkPriceRepo({'AAPL': 10.2e9 / 14.84e9, 'MSFT': 1}),
    );
    // Quoted before the closes' day, so the close replaces it.
    await price(_apple, 9.8e9 / 14.84e9, asOf: DateTime.utc(2026, 11, 6, 21));
    // Berkshire is asked for first, then Microsoft would be, then NVIDIA.
    CompanySize? before;
    late final MarketLeadersViewModel viewModel;
    quotes.onAsked = (_) async {
      before ??= sizeOfApple(viewModel);
      await GetIt.I.get<BulkPriceRefresh>().refreshIfDue();
    };
    viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);

    final watch = Stopwatch()..start();
    await viewModel.ensureFresh();
    await settle(() => quotes.requested.length == 2);
    // The old round would have waited this long before passing over Microsoft.
    expect(watch.elapsed, lessThan(listQuoteSpacing));

    expect(before, CompanySize.mid);
    expect(sizeOfApple(viewModel), CompanySize.large);
    expect(quotes.requested, hasLength(2));
    expect(quotes.requested.last, 'NVDA');
  });

  test('a data update is ranked on without asking for a quote', () async {
    await boot();
    for (final cik in [_apple, _nvidia, _microsoft, _berkshire]) {
      await price(cik, 1);
    }
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);
    // Never shown, so there is nothing to bring up to date.
    await viewModel.reloadFigures();
    expect(viewModel.sectorRankings, isEmpty);

    await viewModel.ensureFresh();
    final before = viewModel.sectorRankings;
    await viewModel.reloadFigures();
    expect(viewModel.sectorRankings, same(before));

    await database.customStatement(
      "UPDATE companies SET shares_outstanding = 2e9 WHERE cik = '$_apple'",
    );
    await viewModel.reloadFigures();
    expect(sizeOfApple(viewModel), CompanySize.small);
    expect(quotes.requested, isEmpty);
  });

  test('a price typed during a round of quotes is kept', () async {
    await boot(closes: FakeBulkPriceRepo({'AAPL': 300}));
    await price(_microsoft, 400);
    await price(_berkshire, 500);
    final prices = GetIt.I.get<PriceRepo>();
    // Typed while the first of the two is being asked for.
    quotes.onAsked = (_) async {
      await prices.save(_apple, Quote.entered(1));
      await prices.save(_nvidia, Quote.entered(1));
    };
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);

    await viewModel.ensureFresh();

    expect(quotes.requested, hasLength(1));
    expect((await prices.priceFor(_apple))?.isQuoted, isFalse);
    expect((await prices.priceFor(_nvidia))?.isQuoted, isFalse);
  });

  test('a price typed during a round is kept without closes too', () async {
    await boot();
    await price(_microsoft, 400);
    await price(_berkshire, 500);
    final prices = GetIt.I.get<PriceRepo>();
    // Typed an hour ago: without the day's closes, that is due a quote.
    await prices.save(
      _apple,
      Quote(
        pricePerShare: 2,
        asOf: DateTime.now().subtract(const Duration(hours: 1)),
        isQuoted: false,
      ),
    );
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);
    // The first company asked for is priced by hand, and so is the one
    // waiting. A data update then makes the round start over.
    quotes.onAsked = (_) async {
      if (quotes.requested.length > 1) return;
      await prices.save(_apple, Quote.entered(1));
      await prices.save(_nvidia, Quote.entered(1));
      await viewModel.reloadFigures();
    };

    await viewModel.ensureFresh();
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(quotes.requested, hasLength(1));
    expect((await prices.priceFor(_apple))?.pricePerShare, 1);
    expect((await prices.priceFor(_nvidia))?.pricePerShare, 1);
  });

  test('a data update during a round of quotes asks for none twice', () async {
    await boot();
    quotes.failure = QuoteFailure.noCoverage;
    await price(_microsoft, 1);
    await price(_berkshire, 1);
    final viewModel = MarketLeadersViewModel();
    addTearDown(viewModel.dispose);
    // Lands while the second of the two unpriced companies is asked for.
    quotes.onAsked = (_) async {
      if (quotes.requested.length != 2) return;
      await database.customStatement(
        "UPDATE companies SET shares_outstanding = 2e9 WHERE cik = '$_microsoft'",
      );
      await viewModel.reloadFigures();
    };

    await viewModel.ensureFresh();
    CompanySize sizeOfMicrosoft() =>
        viewModel.sectorRankings.first.groups.first.size;
    await settle(() => sizeOfMicrosoft() == CompanySize.small);
    await Future<void>.delayed(const Duration(milliseconds: 200));

    expect(sizeOfMicrosoft(), CompanySize.small);
    expect(quotes.requested, unorderedEquals(['AAPL', 'NVDA']));
  });

  test('sizes a filer with no cover count on its newest quarter', () async {
    await boot();
    // Apple's cover count is dropped, and it split four for one after its
    // annual report: the quarter's diluted count is the current one.
    await database.customStatement(
      "UPDATE companies SET shares_outstanding = NULL WHERE cik = '$_apple'",
    );
    await database.customStatement(
      "UPDATE fiscal_years SET diluted_shares = 3.7e9 WHERE cik = '$_apple'",
    );
    await database
        .into(database.trailingYears)
        .insert(
          TrailingYearsCompanion.insert(
            cik: _apple,
            periodEnd: DateTime(2026, 6, 30),
            fiscalYear: 2026,
            quarter: 3,
            dilutedShares: const Value(14.8e9),
          ),
        );

    final samples = await database.sizeSamples(fromYear: 2023, toYear: 2027);
    final apple = samples.singleWhere((sample) => sample.cik == _apple);
    expect(apple.shares, 14.8e9);
    // A cover count still comes first, as it does in the valuation.
    final nvidia = samples.singleWhere((sample) => sample.cik == _nvidia);
    expect(nvidia.shares, 24.3e9);
  });
}

/// Stored prices of which one changes while they are first read.
class _ChangingPriceRepo extends LocalPriceRepo {
  Future<void> Function()? onRead;

  @override
  Future<Map<String, Quote>> allPrices() async {
    final prices = await super.allPrices();
    final change = onRead;
    onRead = null;
    await change?.call();
    return prices;
  }
}

/// A quote source where something else can happen while a quote is asked for.
class _QuoteRepo extends FakeQuoteRepo {
  _QuoteRepo({super.isConfigured, super.price});

  Future<void> Function(String ticker)? onAsked;

  @override
  Future<Quote> quoteFor(String ticker, {bool forJob = false}) async {
    final answer = super.quoteFor(ticker, forJob: forJob);
    // Failed answers are handed on, not reported as unhandled.
    unawaited(answer.then((_) {}, onError: (_) {}));
    await onAsked?.call(ticker);
    return answer;
  }
}

/// Forty tech filers with next to no earnings: too many for all of them to be
/// worth a quote. `small39` is the last in line.
Future<void> _seedSmallCompanies(AppDatabase database) {
  return database.batch((batch) {
    for (var i = 0; i < 40; i++) {
      final cik = 'small$i';
      batch
        ..insert(
          database.companies,
          CompaniesCompanion.insert(
            cik: cik,
            name: cik,
            sic: const Value(7372),
            sharesOutstanding: const Value(1e8),
          ),
        )
        ..insert(
          database.tickers,
          TickersCompanion.insert(symbol: 'SM$i', cik: cik, name: cik),
        )
        ..insert(
          database.fiscalYears,
          FiscalYearsCompanion.insert(
            cik: cik,
            fiscalYear: 2025,
            netIncome: Value(1000.0 - i),
          ),
        );
    }
  });
}

/// Share counts, industries and a year of earnings for four of the test
/// directory's filers: what picks them as worth pricing.
Future<void> _seedCompanies(AppDatabase database) async {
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

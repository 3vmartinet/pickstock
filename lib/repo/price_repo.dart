import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:pickstock/data/quote/quote.dart';
import 'package:pickstock/repo/db/app_database.dart';

AppDatabase get _database => GetIt.I.get<AppDatabase>();

/// Remembers the last share price known for a company, however it was found.
///
/// A stored price is what makes the report work with the network down and
/// without a key: a quote fetched today is still the last thing PickStock knew
/// tomorrow, and it says so rather than pretending to be live.
abstract interface class PriceRepo {
  /// The last price known for [cik], or `null` if none is.
  Future<Quote?> priceFor(String cik);

  Future<void> save(String cik, Quote quote);

  Future<void> clear(String cik);

  /// The last price known for every company that has one, by CIK.
  Future<Map<String, Quote>> allPrices();

  /// Fires whenever a stored price is saved, replaced or cleared, whichever
  /// part of the app did it.
  Stream<void> get changes;
}

class LocalPriceRepo implements PriceRepo {
  const LocalPriceRepo();

  @override
  Future<Quote?> priceFor(String cik) async {
    final row = await _database.priceFor(cik);
    return row == null ? null : _quoteOf(row);
  }

  @override
  Future<void> save(String cik, Quote quote) => _database.savePrice(
    cik,
    pricePerShare: quote.pricePerShare,
    asOf: quote.asOf,
    isQuoted: quote.isQuoted,
    // A quote is saved as soon as it arrives, so a quote that does not say
    // when it was asked for was asked for just now.
    fetchedAt: quote.isQuoted ? quote.fetchedAt ?? DateTime.now() : null,
  );

  @override
  Future<void> clear(String cik) => _database.clearPrice(cik);

  @override
  Future<Map<String, Quote>> allPrices() async => {
    for (final row in await _database.allPrices()) row.cik: _quoteOf(row),
  };

  @override
  Stream<void> get changes => _database.priceChanges;

  static Quote _quoteOf(SharePriceRow row) => Quote(
    pricePerShare: row.pricePerShare,
    asOf: row.asOf,
    isQuoted: row.isQuoted,
    fetchedAt: row.fetchedAt,
  );
}

/// Holds prices for the run only, for the mock-data build and for tests that
/// have no database.
class MemoryPriceRepo implements PriceRepo {
  final Map<String, Quote> _prices = {};
  final StreamController<void> _changes = StreamController.broadcast();

  @override
  Future<Quote?> priceFor(String cik) async => _prices[cik];

  @override
  Future<void> save(String cik, Quote quote) async {
    _prices[cik] = quote;
    _changes.add(null);
  }

  @override
  Future<void> clear(String cik) async {
    _prices.remove(cik);
    _changes.add(null);
  }

  @override
  Future<Map<String, Quote>> allPrices() async => Map.of(_prices);

  @override
  Stream<void> get changes => _changes.stream;
}

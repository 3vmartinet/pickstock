import 'dart:async';

export 'package:pickstock/repo/sec/ticker_directory_repo.dart'
    show primarySymbol;
import 'package:pickstock/repo/sec/ticker_directory_repo.dart'
    show primarySymbol;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:pickstock/data/quote/quote.dart';
import 'package:pickstock/data/snapshot/company.dart';
import 'package:pickstock/data/snapshot/company_size.dart';
import 'package:pickstock/data/snapshot/market_leader.dart';
import 'package:pickstock/data/snapshot/sector_ranking.dart';
import 'package:pickstock/data/snapshot/sic_sector.dart';
import 'package:pickstock/extensions/object_extensions.dart';
import 'package:pickstock/repo/db/app_database.dart';
import 'package:pickstock/repo/price_repo.dart';
import 'package:pickstock/repo/quote/bulk_price_refresh.dart';
import 'package:pickstock/repo/quote/quote_repo.dart';
import 'package:pickstock/ui/browse/list_valuation_view_model.dart';
import 'package:pickstock/ui/snapshot/snapshot_view_model.dart';

AppDatabase get _database => GetIt.I.get<AppDatabase>();
PriceRepo get _priceRepo => GetIt.I.get<PriceRepo>();
QuoteRepo get _quoteRepo => GetIt.I.get<QuoteRepo>();
BulkPriceRefresh get _bulkPrices => GetIt.I.get<BulkPriceRefresh>();

/// How many of a sector's companies are quoted. They are drawn in turn from
/// the sector's largest by each measure of size the filings give before a
/// price is known: earnings and cash flow track market value most closely,
/// and revenue catches the thin-margin giants they miss, such as retailers
/// and distributors. The three overlap heavily, so they are interleaved until
/// this many distinct companies are found. Every other company is ranked too,
/// at whatever price is already stored for it.
const int _perSector = 15;

/// The same, across every filer, so a giant without an industry code still
/// makes the overall ranking. These are also the companies priced first and
/// kept freshest, being the ones the overall ranking is drawn from.
const int _overall = 25;

/// How long a price may stand for the sector rankings before it is asked for
/// again. Longer than [quoteFreshness]: ranking ten companies by size does
/// not turn on the day's moves, and the sectors together ask for nearly two
/// hundred companies, which is minutes of the quote budget to price.
const Duration sectorPriceGuard = Duration(hours: 24);

/// Commodity trusts (GLD, SLV, IAU) file under this code: their "market
/// value" is the metal they hold, not a business.
const Set<int> _excludedSics = {6221};

/// How many years old a company's latest filing may be and still count.
const int _maxFilingAgeYears = 3;

/// A company that can be ranked once a price is known for it.
class _Filer {
  const _Filer({
    required this.company,
    required this.shares,
    required this.sector,
    required this.isCandidate,
    required this.isOverall,
    required this.netIncome,
  });

  final Company company;
  final double shares;
  final SicSector? sector;

  /// Large enough by its filings to be worth a quote, and to stand in the
  /// overall ranking.
  final bool isCandidate;

  /// Drawn for the overall ranking, which is kept to [quoteFreshness].
  final bool isOverall;

  final double netIncome;
}

/// The largest companies by market value, overall and within each sector and
/// size, for the empty report pane.
///
/// Every company with a stored price, a share count that goes with it and a
/// recent filing is ranked in its sector, at the latest price known for it,
/// however old. Which companies to ask a price for is read from the filings
/// instead: the largest of each sector by earnings, cash flow and revenue.
/// Stored prices go up first, so the rankings are on screen at once, offline
/// and without a key; stale ones among those candidates are then re-quoted
/// one at a time, paced like the list's own pricing.
///
/// Prices are saved all over the app: by the list's tiles, a scan, an open
/// report and the day's closes as well as from here. The rankings listen for
/// all of them and are built again from the store, which costs no quote.
///
/// Where the day's closes are loaded in bulk, a stored price is never stale,
/// a typed one included: the rankings are a screen, and a screen is about the
/// day, so only a company with no price at all is quoted.
class MarketLeadersViewModel extends ChangeNotifier {
  /// Whether stale prices are re-quoted. Off in tests, for the same reason as
  /// [ListValuationViewModel.isEnabled].
  static bool isRefreshEnabled = true;

  MarketLeadersViewModel() {
    if (GetIt.I.isRegistered<BulkPriceRefresh>()) {
      _bulkPrices.addListener(_onBulkPrices);
    }
    _priceChanges = _priceRepo.changes.listen((_) => _onPricesChanged());
  }

  late final StreamSubscription<void> _priceChanges;

  /// The day's closes cover nearly every company, so a round of quotes still
  /// under way is asking for prices that have just arrived. It ends, and the
  /// next one asks only for what the closes left out.
  void _onBulkPrices() {
    if (_isDisposed) return;
    _loadedAt = null;
    _startRound();
    if (_isLoading) {
      _queueRun(asksForQuotes: true);
    } else if (_hasLoaded) {
      unawaited(ensureFresh());
    }
    // Never shown yet: the first showing reads the new prices anyway.
  }

  void _onPricesChanged() {
    // Before the companies are known there is nothing to price, and the
    // first load reads the prices after them.
    if (_isDisposed || _filers.isEmpty) return;
    unawaited(_readPrices());
  }

  /// Whether the day's closes are loaded in bulk, which makes every stored
  /// close good for the day.
  static bool get _hasBulkPrices =>
      GetIt.I.isRegistered<BulkPriceRefresh>() && _bulkPrices.isConfigured;

  List<_Filer> _filers = const [];
  Map<String, Quote> _prices = const {};
  List<MarketLeader> _leaders = const [];
  List<SectorRanking> _sectorRankings = const [];
  CompanySize _selectedSize = CompanySize.mega;
  List<(SicSector, SizeGroup)> _selectedGroups = const [];

  bool _isLoading = false;
  bool _hasLoaded = false;
  bool _isDisposed = false;
  DateTime? _loadedAt;

  /// Whether the load under way goes on to ask for quotes.
  bool _isAsking = false;

  /// Asked for during a load, which it follows, and whether it asks for
  /// quotes.
  bool _isRunQueued = false;
  bool _isQueuedAsking = false;

  /// Companies the current round of quotes got no price for. Kept when a data
  /// update makes the round start over, so that none is asked for twice.
  final Set<String> _unanswered = {};

  /// When that round began: a price typed since is the reader's latest word.
  DateTime _roundStartedAt = DateTime.now();

  /// The read of stored prices under way, and whether one changed during it.
  Future<void>? _priceRead;
  bool _isPriceReadStale = false;

  /// Whether the first read of stored prices is still under way.
  bool get isLoading => _isLoading && !_hasLoaded;

  /// The largest companies of all, largest first.
  List<MarketLeader> get leaders => _leaders;

  /// The largest companies of each sector and size, in the sector filter's
  /// order. The same list until its content changes.
  List<SectorRanking> get sectorRankings => _sectorRankings;

  /// The size the sector rankings are shown for. Kept here rather than in the
  /// pane, which goes away while the window is too narrow for it.
  CompanySize get selectedSize => _selectedSize;

  void selectSize(CompanySize size) {
    if (size == _selectedSize) return;
    _selectedSize = size;
    _selectGroups();
    _notify();
  }

  /// The sectors that have companies of [selectedSize], with those companies.
  /// The same list until the size or the rankings change.
  List<(SicSector, SizeGroup)> get selectedGroups => _selectedGroups;

  void _selectGroups() => _selectedGroups = [
    for (final ranking in _sectorRankings)
      if (ranking.groupOf(_selectedSize) case final group?)
        (ranking.sector, group),
  ];

  /// Loads the rankings unless they were loaded within [quoteFreshness].
  ///
  /// Called each time the empty pane is shown, so coming back to it after a
  /// while brings the prices up to date without re-asking on every visit.
  Future<void> ensureFresh() async {
    final loadedAt = _loadedAt;
    if (loadedAt != null &&
        DateTime.now().difference(loadedAt) < quoteFreshness) {
      return;
    }
    if (_isLoading && _isAsking) return;
    _startRound();
    if (_isLoading) {
      _queueRun(asksForQuotes: true);
    } else {
      await _run(asksForQuotes: true);
    }
  }

  /// Ranks on the figures a data update has just swapped in.
  ///
  /// Asks for no quote of its own: new filings are no reason to spend any.
  /// During a round of quotes, that round starts over with the new companies,
  /// and skips the prices it has already fetched.
  Future<void> reloadFigures() async {
    if (_isLoading) {
      _queueRun(asksForQuotes: _isAsking);
    } else if (_hasLoaded) {
      await _run(asksForQuotes: false);
    }
  }

  void _startRound() {
    _unanswered.clear();
    _roundStartedAt = DateTime.now();
  }

  void _queueRun({required bool asksForQuotes}) {
    _isRunQueued = true;
    _isQueuedAsking |= asksForQuotes;
  }

  Future<void> _run({required bool asksForQuotes}) async {
    _isLoading = true;
    _isAsking = asksForQuotes;
    if (asksForQuotes) _loadedAt = DateTime.now();
    _notify();
    try {
      _filers = await _readFilers();
      await _readPrices();
      _hasLoaded = true;
      _notify();
      if (asksForQuotes && isRefreshEnabled && _quoteRepo.isConfigured) {
        await _refresh(_staleCandidates());
      }
    } catch (error) {
      logWarning(() => 'Market leaders could not be read: $error');
    } finally {
      _hasLoaded = true;
      _isLoading = false;
      _isAsking = false;
      _notify();
    }
    if (_isRunQueued && !_isDisposed) {
      final isAsking = _isQueuedAsking;
      _isRunQueued = false;
      _isQueuedAsking = false;
      unawaited(_run(asksForQuotes: isAsking));
    }
  }

  /// Reads every stored price and ranks on them. Prices that change during
  /// the read are read once more before it completes.
  Future<void> _readPrices() {
    if (_priceRead case final underWay?) {
      _isPriceReadStale = true;
      return underWay;
    }
    return _priceRead = _readPricesUntilSettled().whenComplete(
      () => _priceRead = null,
    );
  }

  Future<void> _readPricesUntilSettled() async {
    try {
      do {
        _isPriceReadStale = false;
        _prices = await _priceRepo.allPrices();
      } while (_isPriceReadStale && !_isDisposed);
      if (_rank()) _notify();
    } catch (error) {
      logWarning(() => 'Stored prices could not be read: $error');
    }
  }

  /// Builds both rankings from scratch, so a company whose price was cleared
  /// or whose figures were replaced leaves them. Returns whether either
  /// changed.
  bool _rank() {
    final candidates = <MarketLeader>[];
    final priced = <MarketLeader>[];
    for (final filer in _filers) {
      final quote = _prices[filer.company.cik];
      if (quote == null) continue;
      final leader = MarketLeader(
        company: filer.company,
        quote: quote,
        shares: filer.shares,
        sector: filer.sector,
      );
      priced.add(leader);
      if (filer.isCandidate) candidates.add(leader);
    }

    final leaders = MarketLeader.largest(candidates);
    final sectorRankings = SectorRanking.rank(priced);
    final isSameOverall = listEquals(leaders, _leaders);
    final isSameBySector = listEquals(sectorRankings, _sectorRankings);
    if (!isSameOverall) _leaders = leaders;
    if (!isSameBySector) {
      _sectorRankings = sectorRankings;
      _selectGroups();
    }
    return !isSameOverall || !isSameBySector;
  }

  /// Every company that can be ranked, marking those worth a quote: the
  /// largest of each sector, and of all of them, by each measure of size the
  /// filings give.
  Future<List<_Filer>> _readFilers() async {
    final year = DateTime.now().year;
    final samples = [
      for (final sample in await _database.sizeSamples(
        fromYear: year - _maxFilingAgeYears,
        toYear: year + 1,
      ))
        if (!_excludedSics.contains(sample.sic)) sample,
    ];

    final sectors = [for (final sample in samples) SicSector.of(sample.sic)];
    final bySector = <SicSector, List<SizeSample>>{};
    for (final (index, sample) in samples.indexed) {
      if (sectors[index] case final sector?) {
        (bySector[sector] ??= []).add(sample);
      }
    }

    List<SizeSample> largest(
      Iterable<SizeSample> pool,
      double? Function(SizeSample) measure,
    ) =>
        pool.where((sample) => (measure(sample) ?? 0) > 0).toList()
          ..sort((a, b) => measure(b)!.compareTo(measure(a)!));

    // The largest by each measure in turn, until [count] distinct companies
    // are found or every ranking has run out.
    Set<SizeSample> pick(Iterable<SizeSample> pool, int count) {
      final rankings = [
        largest(pool, (s) => s.netIncome),
        largest(pool, (s) => s.operatingCashFlow),
        largest(pool, (s) => s.revenue),
      ];
      final picked = <SizeSample>{};
      for (var depth = 0; picked.length < count; depth++) {
        final reached = rankings.where((ranking) => depth < ranking.length);
        if (reached.isEmpty) break;
        for (final ranking in reached) {
          if (picked.length < count) picked.add(ranking[depth]);
        }
      }
      return picked;
    }

    final overall = pick(samples, _overall);
    final chosen = {...overall};
    for (final pool in bySector.values) {
      chosen.addAll(pick(pool, _perSector));
    }

    return [
      for (final (index, sample) in samples.indexed)
        if (primarySymbol(sample.symbols) case final ticker?)
          _Filer(
            company: Company(
              ticker: ticker,
              cik: sample.cik,
              name: sample.name,
              sic: sample.sic,
              sharesOutstanding: sample.shares,
            ),
            shares: sample.shares,
            sector: sectors[index],
            isCandidate: chosen.contains(sample),
            isOverall: overall.contains(sample),
            netIncome: sample.netIncome ?? 0,
          ),
    ];
  }

  /// The candidates whose price should be asked for again: the overall
  /// ranking's first, then the rest, each largest first so the heads of the
  /// rankings settle soonest.
  List<_Filer> _staleCandidates() {
    final stale = <(_Filer, double)>[];
    for (final filer in _filers) {
      if (!filer.isCandidate || !_isDue(filer)) continue;
      final quote = _prices[filer.company.cik];
      // Unpriced companies rank behind every priced one, by earnings.
      final size = quote == null
          ? filer.netIncome / double.maxFinite
          : quote.pricePerShare * filer.shares;
      stale.add((filer, size));
    }
    stale.sort((a, b) {
      if (a.$1.isOverall != b.$1.isOverall) return a.$1.isOverall ? -1 : 1;
      return b.$2.compareTo(a.$2);
    });
    return [for (final (filer, _) in stale) filer];
  }

  /// Whether [filer]'s price should be asked for, as things stand now.
  bool _isDue(_Filer filer) {
    if (_unanswered.contains(filer.company.cik)) return false;
    final stored = _prices[filer.company.cik];
    // Stored prices keep whole seconds only, so a typed one may read as up to
    // a second older than it is.
    if (stored != null &&
        !stored.isQuoted &&
        stored.asOf.isAfter(
          _roundStartedAt.subtract(const Duration(seconds: 1)),
        )) {
      return false;
    }
    return _isStale(
      stored,
      filer.isOverall ? quoteFreshness : sectorPriceGuard,
      hasBulkPrices: _hasBulkPrices,
    );
  }

  /// Saves a new quote for each of [stale] in turn. The rankings hear of each
  /// one as they do of any other price. Ends early once another load waits.
  Future<void> _refresh(List<_Filer> stale) async {
    for (final (index, filer) in stale.indexed) {
      if (_isDisposed || _isRunQueued) return;
      if (index > 0) await Future<void>.delayed(listQuoteSpacing);
      final wait = _quoteRepo.timeUntilSlot;
      if (wait > Duration.zero) await Future<void>.delayed(wait);
      if (_isDisposed || _isRunQueued) return;
      // A round takes minutes: the reader may have typed this price, or opened
      // this company's report, since it began.
      if (!_isDue(filer)) continue;
      final company = filer.company;
      final before = _prices[company.cik];
      try {
        final quote = await _quoteRepo.quoteFor(company.ticker);
        // Priced by someone else while the answer was on its way.
        if (await _priceRepo.priceFor(company.cik) != before) continue;
        await _priceRepo.save(company.cik, quote);
      } on QuoteException catch (error) {
        _unanswered.add(company.cik);
        logWarning(() => 'Market leader quote ${company.ticker}: $error');
        // A spent budget, a bulk run or no network will refuse the rest too;
        // the stored prices stay up and the next visit tries again.
        if (error.failure == QuoteFailure.rateLimited ||
            error.failure == QuoteFailure.jobRunning ||
            error.failure == QuoteFailure.network) {
          return;
        }
      }
    }
  }

  /// Due a new quote when there is none, or, without the day's closes in
  /// bulk, when it was typed or asked for longer ago than [guard].
  ///
  /// Where the closes are loaded in bulk, no stored price is stale: the next
  /// day's close replaces a quoted one without a quote each, and a typed one
  /// is the reader's own, which the closes and the scan leave alone too.
  static bool _isStale(
    Quote? stored,
    Duration guard, {
    required bool hasBulkPrices,
  }) {
    if (stored == null) return true;
    if (hasBulkPrices) return false;
    if (!stored.isQuoted) return true;
    final asked = stored.fetchedAt ?? stored.asOf;
    return DateTime.now().difference(asked) > guard;
  }

  void _notify() {
    if (!_isDisposed) notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    unawaited(_priceChanges.cancel());
    if (GetIt.I.isRegistered<BulkPriceRefresh>()) {
      _bulkPrices.removeListener(_onBulkPrices);
    }
    super.dispose();
  }
}

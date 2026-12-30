import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:pickstock/data/snapshot/depositary_filers.dart';
import 'package:pickstock/data/snapshot/growth_metric.dart';
import 'package:pickstock/extensions/object_extensions.dart';

part 'app_database.g.dart';

/// Bumped whenever the XBRL extraction changes meaning. Rows written by an
/// older extractor are discarded rather than served, because a stale row is
/// indistinguishable from a correct one once it is in the table.
///
/// 8 reads capital spending under the concepts Verizon, Eli Lilly and the oil
/// and gas producers file it under, finds borrowings through the interest a
/// captive finance arm pays on them, and refuses a cover-page share count
/// that the filer stopped restating years ago.
///
/// 9 reads the whole group's profit alongside the parent's share of it, so a
/// company that owns a slice of its own operations has its cash flow brought
/// down to that slice before it is divided by the parent's share count.
///
/// 10 reads the order book — revenue already under contract — which ASC 606
/// requires and 774 filers report. It is the only figure in the report that
/// looks forwards.
///
/// 11 counts three things the figures were quietly missing: pay handed out in
/// shares, which free cash flow adds back and shareholders still pay for;
/// operating leases, which are a borrowing in all but name and have been on
/// the balance sheet since 2019; and the cash actually returned to owners as
/// dividends and buybacks.
///
/// 12 reads gross profit — tagged, or revenue less the cost of it — for the
/// framework tab's margin question, which asks whether pricing power is
/// holding and needs the margin before overheads to say so. And write-downs,
/// so a margin that took a one-off impairment is not read as one that
/// collapsed.
///
/// 13 takes the larger of contract revenue and total revenue, reads the
/// utilities' revenue concepts, and finds net income for filers that stopped
/// tagging `NetIncomeLoss` — Caterpillar, Mastercard and Booking among them.
///
/// 14 reads the twelve months to the newest 10-Q.
///
/// 15 puts average share counts filed in thousands or millions back into
/// shares.
const int extractorVersion = 15;

/// The setting that records the one-off clean-up of prices quoted under the
/// wrong symbol; see `_discardPricesQuotedPerSymbol`.
const String pricesQuotedPerFilerKey = 'prices.quotedPerFiler';

/// What an ingested table's copy is called while a load fills it.
const String _shadowSuffix = '_next';

/// The starred list is seeded rather than special-cased, so it needs a name
/// before the localisations exist. Renaming it is allowed; it is a list.
const String defaultWatchlistName = 'Favourites';
const int defaultWatchlistColourIndex = 0;

/// Long enough for a descriptive name, short enough to fit a chip.
const int watchlistNameMaxLength = 40;

/// A report's name carries a filter and a date, so it needs more room.
const int reportNameMaxLength = 80;

const String _databaseName = 'pickstock';

/// What a company's latest filed year says about its size, before any share
/// price: enough to pick which companies are worth pricing to find the
/// largest ones. Figures in dollars, `null` where not filed; [symbols] in the
/// order SEC's directory lists them.
///
/// A class and not a record: records are type-checked field by field wherever
/// they pass through a closure, which made choosing among these take 22 to 25 ms
/// instead of 5 to 7, more than a frame.
class SizeSample {
  const SizeSample({
    required this.cik,
    required this.name,
    required this.sic,
    required this.shares,
    required this.revenue,
    required this.netIncome,
    required this.operatingCashFlow,
    required this.symbols,
  });

  final String cik;
  final String name;
  final int? sic;
  final double shares;
  final double? revenue;
  final double? netIncome;
  final double? operatingCashFlow;
  final List<String> symbols;
}

/// One SEC filer.
@DataClassName('CompanyRow')
class Companies extends Table {
  /// Ten-digit, zero-padded Central Index Key.
  TextColumn get cik => text()();
  TextColumn get name => text()();

  /// Standard Industrial Classification code, which is how SEC categorises a
  /// filer. Null where no dataset covering the company was found.
  IntColumn get sic => integer().nullable()();

  /// Shares on the cover of the newest filing, for a market value.
  RealColumn get sharesOutstanding => real().nullable()();

  /// When the filer last put a share count on a cover, whether or not it is
  /// recent enough to use.
  ///
  /// Kept so that a company that stopped filing one can be told from a
  /// company that never filed one. Both leave [sharesOutstanding] null and
  /// both fall back to the diluted average, but only the first has a year to
  /// name — and "it stopped in 2010" is a different thing to be told than "it
  /// does not file one".
  DateTimeColumn get sharesLastFiled => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {cik};
}

/// Ticker symbols, from SEC's directory. A filer often has several, and the
/// bulk company facts archive carries none — its files are named by CIK only.
@DataClassName('TickerRow')
class Tickers extends Table {
  TextColumn get symbol => text()();
  TextColumn get cik => text()();
  TextColumn get name => text()();

  @override
  Set<Column<Object>> get primaryKey => {symbol};
}

/// One fiscal year of figures for one filer, in whole US dollars.
///
/// Every figure is nullable: a company only tags the concepts its own filings
/// use, so any line can legitimately be absent for a year.
@DataClassName('FiscalYearRow')
class FiscalYears extends Table {
  TextColumn get cik => text().references(Companies, #cik)();
  IntColumn get fiscalYear => integer()();
  RealColumn get revenue => real().nullable()();
  RealColumn get netIncome => real().nullable()();
  RealColumn get operatingCashFlow => real().nullable()();
  RealColumn get capitalExpenditure => real().nullable()();
  RealColumn get totalDebt => real().nullable()();
  RealColumn get cash => real().nullable()();
  RealColumn get dilutedShares => real().nullable()();
  RealColumn get operatingIncome => real().nullable()();
  RealColumn get depreciationAmortisation => real().nullable()();
  RealColumn get totalAssets => real().nullable()();
  RealColumn get shareholdersEquity => real().nullable()();

  /// What the year's borrowings cost. Read for its absence: it is how a
  /// company with no debt line is told from one whose debt is filed under a
  /// concept the parser cannot see.
  RealColumn get interestExpense => real().nullable()();

  /// Profit for the whole group, where [netIncome] is the parent's share of
  /// it. The two together say how much of the group the listed shares own,
  /// which is what a group cash flow has to be brought down to before it is
  /// divided by the parent's share count.
  RealColumn get profitLoss => real().nullable()();

  /// Revenue under contract and not yet earned, as at the year end — the
  /// order book. Null for the great majority of filers, which report none.
  RealColumn get backlog => real().nullable()();

  /// What the company paid its staff in shares rather than money.
  RealColumn get shareBasedCompensation => real().nullable()();

  /// Rent committed to and not yet paid. Counted inside [totalDebt] as well:
  /// a lease is a borrowing in all but name.
  RealColumn get operatingLeases => real().nullable()();

  RealColumn get dividendsPaid => real().nullable()();
  RealColumn get buybacks => real().nullable()();

  /// Revenue less the cost of what was sold. Null where the filer tagged
  /// neither the profit nor the cost.
  RealColumn get grossProfit => real().nullable()();

  /// Write-downs charged in the year. Null where the filer tagged none.
  RealColumn get impairment => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {cik, fiscalYear};
}

/// One fiscal quarter of figures for one filer, in whole US dollars.
///
/// Quarterly filings are thinner than annual ones, so nulls are common —
/// cash-flow lines in particular are often filed year-to-date.
@DataClassName('FiscalQuarterRow')
class FiscalQuarters extends Table {
  TextColumn get cik => text().references(Companies, #cik)();
  IntColumn get fiscalYear => integer()();
  IntColumn get quarter => integer()();
  RealColumn get revenue => real().nullable()();
  RealColumn get netIncome => real().nullable()();
  RealColumn get operatingCashFlow => real().nullable()();
  RealColumn get capitalExpenditure => real().nullable()();
  RealColumn get totalDebt => real().nullable()();
  RealColumn get cash => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {cik, fiscalYear, quarter};
}

/// The twelve months to a filer's newest 10-Q, where it is newer than the
/// 10-K. One row per filer, replaced by each ingest and dropped once the
/// annual report catches up.
@DataClassName('TrailingYearRow')
class TrailingYears extends Table {
  TextColumn get cik => text().references(Companies, #cik)();
  DateTimeColumn get periodEnd => dateTime()();
  IntColumn get fiscalYear => integer()();
  IntColumn get quarter => integer()();
  RealColumn get revenue => real().nullable()();
  RealColumn get totalDebt => real().nullable()();
  RealColumn get cash => real().nullable()();
  RealColumn get dilutedShares => real().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {cik};
}

/// The last share price known for a company: a quote from the provider, a
/// day's close from the bulk refresh, or a price the user typed.
///
/// Unlike every other table this is not a cache of the archive: the SEC's
/// filings carry no prices, so nothing an ingest rebuilds could put these
/// back. A typed price is the user's own figure, and a quoted one cost a
/// call from a limited budget, so a schema rebuild must not throw them away.
@DataClassName('SharePriceRow')
class SharePrices extends Table {
  TextColumn get cik => text()();
  RealColumn get pricePerShare => real()();

  /// When the price was true: the exchange timestamp for a quoted price, or
  /// when it was typed for an entered one.
  DateTimeColumn get asOf => dateTime()();

  /// Whether a provider quoted this price. A stale quote and a typed guess are
  /// both prices, and the report must not present them as the same thing.
  BoolColumn get isQuoted => boolean().withDefault(const Constant(false))();

  /// When this machine last asked the provider for the price, which is not
  /// [asOf]: after the close a quote fetched at nine at night still carries
  /// the exchange's four o'clock stamp. What the list's background pricing
  /// reads to leave a company alone for a while after asking about it, across
  /// launches as well as within one. `null` for a typed price.
  DateTimeColumn get fetchedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {cik};
}

/// One finished screen of undervalued companies, kept so a run that took
/// three quarters of an hour is not lost when the app closes.
///
/// User data like [Watchlists]: it cannot be downloaded again, so it sits out a
/// schema rebuild.
@DataClassName('ReportRow')
class Reports extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Renameable, and seeded from whatever the directory was filtered to.
  TextColumn get name => text().withLength(min: 1, max: reportNameMaxLength)();

  DateTimeColumn get createdAt => dateTime()();

  /// How many companies the run looked at, against how many it could value.
  IntColumn get consideredCount => integer()();
  IntColumn get valuedCount => integer()();
}

/// One undervalued company as the report found it.
///
/// The figures are copied rather than referenced: a report is a record of what
/// was true when it ran, and prices move.
@DataClassName('ReportEntryRow')
class ReportEntries extends Table {
  IntColumn get reportId =>
      integer().references(Reports, #id, onDelete: KeyAction.cascade)();
  TextColumn get cik => text()();
  TextColumn get ticker => text()();
  TextColumn get name => text()();
  RealColumn get pricePerShare => real()();
  RealColumn get fairValueLow => real()();
  RealColumn get fairValueHigh => real()();

  /// How far the price would have to rise to reach the bottom of the range.
  RealColumn get upsidePercent => real()();

  @override
  Set<Column<Object>> get primaryKey => {reportId, cik};
}

/// Small choices the app remembers between launches: the theme, and whatever
/// the directory was last filtered and ordered by.
///
/// A key/value table rather than a column per setting, because each new one
/// would otherwise be a migration. User data like [SharePrices], so it sits out
/// a schema rebuild.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// A named list of companies the user is following.
///
/// User data, like [SharePrices] and unlike everything else here, so it sits
/// out a schema rebuild rather than being dropped with the caches.
@DataClassName('WatchlistRow')
class Watchlists extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name =>
      text().withLength(min: 1, max: watchlistNameMaxLength)();

  /// An index into the palette in `ThemeRepo`, not a colour value: the palette
  /// has to change with the theme, so storing an ARGB int would pin a list to
  /// one appearance for ever.
  IntColumn get colourIndex => integer()();

  /// The list every star goes into. Seeded once, cannot be deleted, and sorts
  /// first. Making favourites an ordinary list keeps one mechanism instead of
  /// a flag beside a table that does the same job.
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();
}

/// One company's membership of one list.
@DataClassName('WatchlistEntryRow')
class WatchlistEntries extends Table {
  IntColumn get watchlistId =>
      integer().references(Watchlists, #id, onDelete: KeyAction.cascade)();
  TextColumn get cik => text()();
  DateTimeColumn get addedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {watchlistId, cik};
}

/// One question a model has answered about a company, kept so the answer
/// survives closing the company and closing the app.
///
/// Not derived from the archive, so an ingest leaves it alone: the answers are
/// about companies rather than read out of the filings, and throwing them away
/// with the figures would cost a minute of a local model each to get back.
@DataClassName('ResearchNoteRow')
class ResearchNotes extends Table {
  TextColumn get cik => text()();

  /// Which question, by the enum's own name — the news, or one of the three
  /// tab insights.
  TextColumn get kind => text()();

  DateTimeColumn get generatedAt => dateTime()();

  /// The prose, where the question had any. Null for the news, which is
  /// nothing but its lines.
  TextColumn get body => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {cik, kind};
}

/// One line of a note: a development, or a page an answer was read from.
///
/// The two shapes are near enough the same thing — a label, a link, and
/// sometimes a date — that one table holds both, as the answer that cites its
/// sources and the news that is nothing but sources both want.
@DataClassName('ResearchNoteLineRow')
class ResearchNoteLines extends Table {
  TextColumn get cik => text()();
  TextColumn get kind => text()();

  /// Kept so the order the model gave them in survives the round trip.
  IntColumn get position => integer()();

  TextColumn get label => text()();
  TextColumn get url => text()();

  /// When the development happened, for the news. Null for a cited page.
  DateTimeColumn get happenedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {cik, kind, position};
}

/// A single row recording what the last completed bulk ingest loaded.
@DataClassName('IngestRunRow')
class IngestRuns extends Table {
  IntColumn get id => integer()();
  DateTimeColumn get completedAt => dateTime()();
  IntColumn get companyCount => integer()();
  IntColumn get extractorVersion => integer()();

  /// When SEC last rebuilt the archive this ingest loaded, from the download's
  /// `Last-Modified` header. Compared against a HEAD request to tell whether a
  /// newer archive is out.
  DateTimeColumn get archiveLastModified => dateTime().nullable()();

  /// How long the database half of this ingest took.
  ///
  /// Kept so the next refresh can say how long it will be before the app is
  /// usable again: the archive and the machine are much the same each time, so
  /// last time is a far better answer than a guessed range. Null for a run
  /// recorded before this was measured.
  IntColumn get loadSeconds => integer().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Companies,
    Tickers,
    FiscalYears,
    FiscalQuarters,
    TrailingYears,
    IngestRuns,
    SharePrices,
    Watchlists,
    WatchlistEntries,
    Settings,
    ResearchNotes,
    ResearchNoteLines,
    Reports,
    ReportEntries,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: _databaseName));

  /// Used by tests to run against an in-memory database.
  AppDatabase.forTesting(super.executor);

  /// Bump this whenever a table or column changes — adding a table without it
  /// leaves an existing database on the old schema, and queries against the new
  /// table fail with `no such table`.
  @override
  int get schemaVersion => 21;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      // Every version from 2 on is reachable by additive steps, applied in
      // order for whatever range is being crossed. Worth the care: rebuilding
      // costs a 1.7 GB re-download for columns the app can live without, and
      // matching exact version pairs meant the next bump silently fell through
      // to the rebuild.
      if (from >= 2) {
        if (from < 20) {
          // Created empty: the rows arrive with the next ingest, which the
          // extractor version already insists on.
          logInfo(() => 'Adding trailing_years');
          await migrator.createTable(trailingYears);
        } else if (from < 21) {
          // The quarter's earnings and cash flows were read and never used.
          // Copied across without them, so the quarter's revenue, balance
          // sheet and share count stay valued from until the next ingest.
          logInfo(() => 'Dropping the unused trailing_years flows');
          await migrator.alterTable(TableMigration(trailingYears));
        }
        if (from < 3) {
          logInfo(() => 'Adding ingest_runs.archive_last_modified');
          await migrator.addColumn(ingestRuns, ingestRuns.archiveLastModified);
        }
        if (from < 4) {
          // Added, not populated: sectors appear after the next ingest.
          logInfo(() => 'Adding companies.sic');
          await migrator.addColumn(companies, companies.sic);
        }
        if (from < 5) {
          // Added, not populated: share counts appear after the next ingest.
          logInfo(() => 'Adding share counts and share_prices');
          await migrator.addColumn(companies, companies.sharesOutstanding);
          await migrator.addColumn(fiscalYears, fiscalYears.dilutedShares);
          // Created at today's definition, so the v6 step below is already
          // covered for anything upgrading from before v5.
          await migrator.createTable(sharePrices);
        } else if (from < 6) {
          logInfo(() => 'Teaching share_prices where a price came from');
          await migrator.renameColumn(
            sharePrices,
            'entered_at',
            sharePrices.asOf,
          );
          await migrator.addColumn(sharePrices, sharePrices.isQuoted);
        }
        // From before 5 the table was created above at today's definition,
        // so it already has the column.
        if (from >= 5 && from < 19) {
          logInfo(() => 'Adding share_prices.fetched_at');
          await migrator.addColumn(sharePrices, sharePrices.fetchedAt);
        }
        if (from < 18) {
          // Added, not populated: the figure arrives with the next ingest,
          // which the extractor version already insists on.
          logInfo(() => 'Adding gross profit and impairments');
          try {
            await migrator.addColumn(fiscalYears, fiscalYears.grossProfit);
          } catch (_) {}
          try {
            await migrator.addColumn(fiscalYears, fiscalYears.impairment);
          } catch (_) {}
        }
        if (from < 17) {
          // Added, not populated: the figures arrive with the next ingest,
          // which the extractor version already insists on.
          logInfo(() => 'Adding stock pay, leases and capital returned');
          await migrator.addColumn(
            fiscalYears,
            fiscalYears.shareBasedCompensation,
          );
          await migrator.addColumn(fiscalYears, fiscalYears.operatingLeases);
          await migrator.addColumn(fiscalYears, fiscalYears.dividendsPaid);
          await migrator.addColumn(fiscalYears, fiscalYears.buybacks);
        }
        if (from < 16) {
          // Added, not populated: the figure arrives with the next ingest,
          // which the extractor version already insists on.
          logInfo(() => 'Adding fiscal_years.backlog');
          await migrator.addColumn(fiscalYears, fiscalYears.backlog);
        }
        if (from < 15) {
          logInfo(() => 'Adding research notes');
          await migrator.createTable(researchNotes);
          await migrator.createTable(researchNoteLines);
        }
        if (from < 14) {
          // Added, not populated: the figure arrives with the next ingest,
          // which the extractor version already insists on.
          logInfo(() => 'Adding fiscal_years.profit_loss');
          await migrator.addColumn(fiscalYears, fiscalYears.profitLoss);
        }
        if (from < 13) {
          // Added, not populated: how long a load takes is only known once
          // one has been timed, and until then the app says so.
          logInfo(() => 'Adding ingest_runs.load_seconds');
          await migrator.addColumn(ingestRuns, ingestRuns.loadSeconds);
        }
        if (from < 12) {
          // Added, not populated: the date arrives with the next ingest.
          logInfo(() => 'Adding companies.shares_last_filed');
          await migrator.addColumn(companies, companies.sharesLastFiled);
        }
        if (from < 11) {
          // Added, not populated: the figure arrives with the next ingest,
          // which the extractor version already insists on.
          logInfo(() => 'Adding fiscal_years.interest_expense');
          await migrator.addColumn(fiscalYears, fiscalYears.interestExpense);
        }
        if (from < 10) {
          logInfo(() => 'Adding reports');
          await migrator.createTable(reports);
          await migrator.createTable(reportEntries);
        }
        if (from < 9) {
          logInfo(() => 'Adding settings');
          await migrator.createTable(settings);
        }
        if (from < 8) {
          logInfo(() => 'Adding watchlists');
          await migrator.createTable(watchlists);
          await migrator.createTable(watchlistEntries);
          await _seedDefaultWatchlist();
        }
        if (from < 7) {
          // Added, not populated: these arrive with the next ingest, which the
          // extractor version already insists on.
          logInfo(() => 'Adding margin and capital columns');
          await migrator.addColumn(fiscalYears, fiscalYears.operatingIncome);
          await migrator.addColumn(
            fiscalYears,
            fiscalYears.depreciationAmortisation,
          );
          await migrator.addColumn(fiscalYears, fiscalYears.totalAssets);
          await migrator.addColumn(fiscalYears, fiscalYears.shareholdersEquity);
        }
        return;
      }

      // Otherwise rebuild. Every table is a cache of one downloadable archive,
      // so nothing is lost that cannot be fetched again, and there are no
      // hand-written migrations to get subtly wrong. Dropping `ingest_runs`
      // with the rest is what makes the gate ask for a fresh ingest.
      logInfo(() => 'Rebuilding the database schema, v$from -> v$to');
      for (final entity in allSchemaEntities.toList().reversed) {
        // Prices are not in the archive, and watchlists, settings and reports
        // are the user's own, so none can be downloaded again and they sit
        // out the rebuild. `createAll` below creates only what is missing.
        if (entity == sharePrices ||
            entity == watchlists ||
            entity == watchlistEntries ||
            entity == settings ||
            entity == reports ||
            entity == reportEntries) {
          continue;
        }
        await migrator.drop(entity);
      }
      await migrator.createAll();
      await _seedDefaultWatchlist();
    },
    beforeOpen: (details) async {
      // Foreign keys are off by default in SQLite, and without them deleting a
      // list would leave its entries behind for ever.
      await customStatement('PRAGMA foreign_keys = ON');
      if (details.wasCreated) await _seedDefaultWatchlist();
      // A load the app was closed in the middle of: its half-filled copies
      // are no use to anyone, and the archive it was reading is still staged.
      await dropShadowTables();
      await _discardPricesQuotedPerSymbol();
      // Betas and the Treasury yield an earlier build kept for a required
      // return built per company. Every company is valued at one fixed
      // return now, so the rows are dead weight; cheap enough to run on
      // every open rather than flag.
      await customStatement(
        "DELETE FROM settings WHERE key LIKE 'marketRates.%'",
      );
    },
  );

  /// Forgets, once, the quotes an earlier build fetched under whichever of a
  /// filer's symbols happened to be on screen.
  ///
  /// A price is stored per filer and multiplied by the common share count,
  /// but until the directory named the common share, a tile for a warrant or
  /// a preferred share fetched that instrument's price and kept it as the
  /// company's: Opendoor's `OPENW` warrant, at 3.5 cents, made the company
  /// read as 32,000% undervalued. Only filers with more than one symbol can
  /// have been affected, and only fetched quotes — a typed price is the
  /// reader's own and stays. The next quote replaces what is dropped.
  Future<void> _discardPricesQuotedPerSymbol() async {
    final done =
        await (select(settings)
              ..where((row) => row.key.equals(pricesQuotedPerFilerKey)))
            .getSingleOrNull();
    if (done != null) return;
    await customStatement(
      'DELETE FROM share_prices WHERE is_quoted = 1 AND cik IN ('
      '  SELECT cik FROM tickers GROUP BY cik HAVING COUNT(*) > 1)',
    );
    await saveSetting(pricesQuotedPerFilerKey, 'true');
  }

  /// The years on file for [cik], oldest first.
  Future<List<FiscalYearRow>> yearsFor(String cik) {
    return (select(fiscalYears)
          ..where((row) => row.cik.equals(cik))
          ..orderBy([(row) => OrderingTerm.asc(row.fiscalYear)]))
        .get();
  }

  /// The quarters on file for [cik], oldest first.
  Future<List<FiscalQuarterRow>> quartersFor(String cik) {
    return (select(fiscalQuarters)
          ..where((row) => row.cik.equals(cik))
          ..orderBy([
            (row) => OrderingTerm.asc(row.fiscalYear),
            (row) => OrderingTerm.asc(row.quarter),
          ]))
        .get();
  }

  /// The twelve months to [cik]'s newest 10-Q, or `null` where its 10-K is
  /// as recent.
  Future<TrailingYearRow?> trailingFor(String cik) {
    return (select(
      trailingYears,
    )..where((row) => row.cik.equals(cik))).getSingleOrNull();
  }

  Future<CompanyRow?> companyFor(String cik) {
    return (select(
      companies,
    )..where((row) => row.cik.equals(cik))).getSingleOrNull();
  }

  /// The last completed ingest, or `null` if the database has never been
  /// populated or was written by an incompatible extractor.
  Future<IngestRunRow?> lastIngest() async {
    final run = await select(ingestRuns).getSingleOrNull();
    if (run == null || run.extractorVersion != extractorVersion) return null;
    return run;
  }

  /// Replaces the contents of the database with a freshly ingested set.
  ///
  /// [loadDuration] is how long the database half took, kept so the next
  /// refresh can say how long the app will be out of use.
  Future<void> recordIngest(
    int companyCount, {
    DateTime? archiveLastModified,
    Duration? loadDuration,
  }) {
    return into(ingestRuns).insertOnConflictUpdate(
      IngestRunsCompanion.insert(
        id: const Value(1),
        completedAt: DateTime.now(),
        companyCount: companyCount,
        extractorVersion: extractorVersion,
        archiveLastModified: Value(archiveLastModified),
        loadSeconds: Value(loadDuration?.inSeconds),
      ),
    );
  }

  /// The two ends of a [years]-long window for every company that reports
  /// [metric] at both ends, keyed by CIK.
  ///
  /// Computed in SQL because ranking ten thousand companies means touching
  /// every fiscal year they have on file; pulling those rows into Dart to do
  /// the same arithmetic would move megabytes for two numbers per company.
  Future<Map<String, GrowthSample>> growthSamples({
    required GrowthMetric metric,
    required int years,
    bool unbrokenOnly = false,
  }) async {
    // A constant per metric and per table alias, never anything
    // caller-supplied.
    String valueOf(String alias) => switch (metric) {
      GrowthMetric.revenue => '$alias.revenue',
      GrowthMetric.freeCashFlow =>
        '($alias.operating_cash_flow - $alias.capital_expenditure)',
    };

    // The window ends at the company's latest fiscal year, whether or not it
    // reports this figure — the same year the report headlines. Picking the
    // latest year that happens to have a figure would rank a company on a
    // window its own report cannot corroborate.
    //
    // `rising_steps` counts the year-on-year steps inside the window that went
    // up. An unbroken run needs every step in the window present and every one
    // of them rising, so a gap in the filings breaks the run rather than being
    // read through.
    final rows = await customSelect(
      'WITH latest AS ('
      '  SELECT cik, MAX(fiscal_year) AS end_year FROM fiscal_years'
      '  GROUP BY cik'
      ') '
      'SELECT l.cik AS cik, '
      '  (SELECT ${valueOf('f')} FROM fiscal_years f '
      '     WHERE f.cik = l.cik AND f.fiscal_year = l.end_year) AS end_value, '
      '  (SELECT ${valueOf('f')} FROM fiscal_years f '
      '     WHERE f.cik = l.cik AND f.fiscal_year = l.end_year - ?1) '
      '     AS start_value, '
      '  (SELECT COUNT(*) FROM fiscal_years f '
      '     JOIN fiscal_years p '
      '       ON p.cik = f.cik AND p.fiscal_year = f.fiscal_year - 1 '
      '    WHERE f.cik = l.cik '
      '      AND f.fiscal_year > l.end_year - ?1 '
      '      AND f.fiscal_year <= l.end_year '
      '      AND ${valueOf('f')} IS NOT NULL '
      '      AND ${valueOf('p')} IS NOT NULL '
      '      AND ${valueOf('f')} > ${valueOf('p')}) AS rising_steps '
      'FROM latest l',
      variables: [Variable.withInt(years)],
      readsFrom: {fiscalYears},
    ).get();

    return {
      for (final row in rows)
        row.read<String>('cik'): GrowthSample(
          // A broken run is unrankable under this ordering rather than badly
          // ranked: without a start value no rate can be stated, which is how
          // every other gap in the filings already behaves.
          startValue: unbrokenOnly && row.read<int>('rising_steps') < years
              ? null
              : row.readNullable<double>('start_value'),
          endValue: row.readNullable<double>('end_value'),
          years: years,
        ),
    };
  }

  /// How many times over each company's cash covers its debt, as of its
  /// latest filed year. [double.infinity] for a company that owes nothing.
  ///
  /// Owing nothing is read as: nothing owed on the balance sheet — either a
  /// debt line of zero or no debt line at all, since a company that owes
  /// nothing has nothing to tag — and no interest expense to service any. The
  /// second half is what makes the first half safe. Ford, Berkshire and KKR
  /// report their borrowings under concepts the parser cannot see and would
  /// otherwise all read as debt-free; their interest gives them away, and a
  /// company in that position is left out rather than given a ratio it
  /// cannot be held to.
  ///
  /// A balance sheet has to be there at all (`total_assets`), so a filing
  /// thin enough to say nothing is not read as saying no. A company with debt
  /// and no cash line is left out for the same reason: a missing cash figure
  /// is not a cash figure of zero.
  ///
  /// Two filers still slip through as debt-free — Textron and NVR report both
  /// their debt and their interest only inside dimensioned segment facts,
  /// which the bulk company facts archive does not carry at all.
  ///
  /// The ratio itself is worked out here rather than tested against a
  /// threshold in SQL, so the filter's slider can move without a query per
  /// step: ten thousand doubles held in memory is the cheap side of that.
  Future<Map<String, double>> cashToDebtRatios() async {
    final rows = await customSelect(
      'WITH latest AS ('
      '  SELECT cik, MAX(fiscal_year) AS end_year FROM fiscal_years'
      '  GROUP BY cik'
      ') '
      'SELECT f.cik AS cik, f.cash AS cash, f.total_debt AS debt, '
      '  f.interest_expense AS interest '
      'FROM fiscal_years f '
      'JOIN latest l ON l.cik = f.cik AND l.end_year = f.fiscal_year '
      'WHERE f.total_assets IS NOT NULL',
      readsFrom: {fiscalYears},
    ).get();

    final ratios = <String, double>{};
    for (final row in rows) {
      final debt = row.readNullable<double>('debt') ?? 0;
      final cash = row.readNullable<double>('cash');
      if (debt <= 0) {
        // Interest with no debt to pay it on is debt the parser missed.
        if ((row.readNullable<double>('interest') ?? 0) != 0) continue;
        ratios[row.read<String>('cik')] = double.infinity;
        continue;
      }
      if (cash == null) continue;
      ratios[row.read<String>('cik')] = cash / debt;
    }
    return ratios;
  }

  /// Every company that turned more cash from operations than it spent on
  /// capital equipment in each of its last [years] filed years.
  ///
  /// Both figures have to be on file in every one of those years: free cash
  /// flow is a subtraction, and a filing missing either side says nothing
  /// about the answer. Treating a missing capex as zero would let a company
  /// that never reported it pass the filter on its operating cash flow alone.
  /// A year missing from the filings breaks the run the same way, rather than
  /// being read through — the count has to come to [years] exactly, and the
  /// years are unique per company.
  ///
  /// Computed in SQL for the same reason [growthSamples] is: the answer covers
  /// the whole directory.
  Future<Set<String>> positiveFreeCashFlowCiks({int years = 1}) async {
    final rows = await customSelect(
      'WITH latest AS ('
      '  SELECT cik, MAX(fiscal_year) AS end_year FROM fiscal_years'
      '  GROUP BY cik'
      ') '
      'SELECT f.cik AS cik FROM fiscal_years f '
      'JOIN latest l ON l.cik = f.cik '
      'WHERE f.fiscal_year > l.end_year - ?1 '
      '  AND f.operating_cash_flow IS NOT NULL '
      '  AND f.capital_expenditure IS NOT NULL '
      '  AND f.operating_cash_flow - f.capital_expenditure > 0 '
      'GROUP BY f.cik '
      'HAVING COUNT(*) = ?1',
      variables: [Variable.withInt(years)],
      readsFrom: {fiscalYears},
    ).get();
    return {for (final row in rows) row.read<String>('cik')};
  }

  /// The size of every company that has a share count, a symbol to quote it
  /// under, and a latest fiscal year between [fromYear] and [toYear].
  ///
  /// The share count is the cover's, or where the cover gave none the diluted
  /// count of the newest quarter newer than the annual report, then the
  /// latest year's: the order the valuation itself reads them in, so a filer
  /// that split since its 10-K is not sized in the old shares. The revenue,
  /// earnings and cash flow stay the year's; they only pick which companies
  /// are worth pricing. The year bounds leave out filers that stopped filing
  /// and the odd year typed wrong.
  ///
  /// Filers quoted per depositary share are left out: their count is not of
  /// the share that is priced, so it says nothing about their size.
  Future<List<SizeSample>> sizeSamples({
    required int fromYear,
    required int toYear,
  }) async {
    final rows = await customSelect(
      'WITH latest AS ('
      '  SELECT cik, MAX(fiscal_year) AS year FROM fiscal_years'
      '  WHERE fiscal_year <= ?2 GROUP BY cik'
      ') '
      'SELECT c.cik AS cik, c.name AS name, c.sic AS sic, '
      '  COALESCE(c.shares_outstanding, ty.diluted_shares, f.diluted_shares) '
      '    AS shares, '
      '  f.revenue AS revenue, f.net_income AS net_income, '
      '  f.operating_cash_flow AS operating_cash_flow, '
      // In the order SEC lists them, which puts the common stock first.
      "  (SELECT group_concat(symbol, ' ') FROM ("
      '     SELECT t.symbol FROM tickers t WHERE t.cik = c.cik'
      '     ORDER BY t.rowid)) AS symbols '
      'FROM companies c '
      'JOIN latest l ON l.cik = c.cik '
      'JOIN fiscal_years f ON f.cik = c.cik AND f.fiscal_year = l.year '
      'LEFT JOIN trailing_years ty ON ty.cik = c.cik '
      'WHERE l.year >= ?1 '
      '  AND COALESCE(c.shares_outstanding, ty.diluted_shares, f.diluted_shares)'
      '    > 0',
      variables: [Variable.withInt(fromYear), Variable.withInt(toYear)],
      readsFrom: {companies, fiscalYears, trailingYears, tickers},
    ).get();

    return [
      for (final row in rows)
        if (row.readNullable<String>('symbols') case final symbols?
            when symbols.isNotEmpty &&
                !depositaryFilerCiks.contains(row.read<String>('cik')))
          SizeSample(
            cik: row.read<String>('cik'),
            name: row.read<String>('name'),
            sic: row.readNullable<int>('sic'),
            shares: row.read<double>('shares'),
            revenue: row.readNullable<double>('revenue'),
            netIncome: row.readNullable<double>('net_income'),
            operatingCashFlow: row.readNullable<double>('operating_cash_flow'),
            symbols: symbols.split(' '),
          ),
    ];
  }

  /// The SIC code of every company that has one, keyed by CIK.
  Future<Map<String, int>> sicByCik() async {
    final rows =
        await (selectOnly(companies)
              ..addColumns([companies.cik, companies.sic])
              ..where(companies.sic.isNotNull()))
            .get();
    return {
      for (final row in rows)
        row.read(companies.cik)!: row.read(companies.sic)!,
    };
  }

  /// Every known symbol, in the order SEC lists them.
  ///
  /// SEC's directory puts a filer's common stock before its preferred shares,
  /// notes and warrants, and the ingest writes the rows in that order, so the
  /// row order is the only record of which of a filer's symbols is the one
  /// to quote. Alphabetical order would put JPMorgan's `AMJB` note ahead of
  /// `JPM`.
  Future<List<TickerRow>> allTickers() {
    return (select(
      tickers,
    )..orderBy([(row) => OrderingTerm.asc(row.rowId)])).get();
  }

  /// Creates the starred list once, on a database that has none.
  Future<void> _seedDefaultWatchlist() async {
    final existing = await (select(
      watchlists,
    )..where((row) => row.isDefault.equals(true))).getSingleOrNull();
    if (existing != null) return;
    await into(watchlists).insert(
      WatchlistsCompanion.insert(
        name: defaultWatchlistName,
        colourIndex: defaultWatchlistColourIndex,
        isDefault: const Value(true),
        createdAt: DateTime.now(),
      ),
    );
  }

  /// Every list with the number of companies in it, the starred one first and
  /// the rest oldest first.
  ///
  /// Counted in SQL rather than by reading the membership separately, so the
  /// two cannot disagree.
  Future<List<({WatchlistRow list, int companyCount})>> allWatchlists() {
    final count = watchlistEntries.cik.count();
    final query =
        select(watchlists).join([
            leftOuterJoin(
              watchlistEntries,
              watchlistEntries.watchlistId.equalsExp(watchlists.id),
            ),
          ])
          ..addColumns([count])
          ..groupBy([watchlists.id])
          ..orderBy([
            OrderingTerm.desc(watchlists.isDefault),
            OrderingTerm.asc(watchlists.id),
          ]);

    return query.get().then(
      (rows) => [
        for (final row in rows)
          (list: row.readTable(watchlists), companyCount: row.read(count) ?? 0),
      ],
    );
  }

  /// Which companies are in which list.
  Future<Map<int, Set<String>>> watchlistMembership() async {
    final rows = await select(watchlistEntries).get();
    final membership = <int, Set<String>>{};
    for (final row in rows) {
      (membership[row.watchlistId] ??= <String>{}).add(row.cik);
    }
    return membership;
  }

  Future<int> createWatchlist(String name, int colourIndex) {
    return into(watchlists).insert(
      WatchlistsCompanion.insert(
        name: name,
        colourIndex: colourIndex,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> renameWatchlist(int id, String name, int colourIndex) {
    return (update(watchlists)..where((row) => row.id.equals(id))).write(
      WatchlistsCompanion(name: Value(name), colourIndex: Value(colourIndex)),
    );
  }

  /// Removes a list and, through the cascade, everything in it.
  Future<void> deleteWatchlist(int id) {
    return (delete(watchlists)..where((row) => row.id.equals(id))).go();
  }

  Future<void> addToWatchlist(int watchlistId, String cik) {
    return into(watchlistEntries).insertOnConflictUpdate(
      WatchlistEntriesCompanion.insert(
        watchlistId: watchlistId,
        cik: cik,
        addedAt: DateTime.now(),
      ),
    );
  }

  Future<void> removeFromWatchlist(int watchlistId, String cik) {
    return (delete(watchlistEntries)..where(
          (row) => row.watchlistId.equals(watchlistId) & row.cik.equals(cik),
        ))
        .go();
  }

  /// Every saved report, newest first, without their entries.
  Future<List<ReportRow>> allReports() {
    return (select(
      reports,
    )..orderBy([(row) => OrderingTerm.desc(row.createdAt)])).get();
  }

  /// One report's companies, most undervalued first.
  Future<List<ReportEntryRow>> entriesForReport(int reportId) {
    return (select(reportEntries)
          ..where((row) => row.reportId.equals(reportId))
          ..orderBy([(row) => OrderingTerm.desc(row.upsidePercent)]))
        .get();
  }

  /// Stores a finished run and everything it found, in one transaction: a
  /// report without its entries would look like a run that found nothing.
  ///
  /// Entries replace on conflict rather than failing. A company reached twice
  /// in one run is a bug in the run, not a reason to throw away forty minutes
  /// of work at the moment it finishes.
  Future<int> saveReport({
    required String name,
    required int consideredCount,
    required int valuedCount,
    required List<ReportEntriesCompanion> entries,
  }) {
    return transaction(() async {
      final id = await into(reports).insert(
        ReportsCompanion.insert(
          name: name,
          createdAt: DateTime.now(),
          consideredCount: consideredCount,
          valuedCount: valuedCount,
        ),
      );
      await batch(
        (batch) => batch.insertAll(reportEntries, [
          for (final entry in entries) entry.copyWith(reportId: Value(id)),
        ], mode: InsertMode.insertOrReplace),
      );
      return id;
    });
  }

  Future<void> renameReport(int id, String name) {
    return (update(reports)..where((row) => row.id.equals(id))).write(
      ReportsCompanion(name: Value(name)),
    );
  }

  /// Removes a report and, through the cascade, its entries.
  Future<void> deleteReport(int id) {
    return (delete(reports)..where((row) => row.id.equals(id))).go();
  }

  /// Every remembered setting, as one read at startup.
  Future<Map<String, String>> allSettings() async {
    final rows = await select(settings).get();
    return {for (final row in rows) row.key: row.value};
  }

  Future<void> saveSetting(String key, String value) {
    return into(
      settings,
    ).insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
  }

  Future<void> clearSetting(String key) {
    return (delete(settings)..where((row) => row.key.equals(key))).go();
  }

  /// What a model last said about [cik] for [kind], with its lines in order,
  /// or `null` if it has never been asked.
  Future<(ResearchNoteRow, List<ResearchNoteLineRow>)?> researchNote(
    String cik,
    String kind,
  ) async {
    final note =
        await (select(researchNotes)
              ..where((row) => row.cik.equals(cik) & row.kind.equals(kind)))
            .getSingleOrNull();
    if (note == null) return null;

    final lines =
        await (select(researchNoteLines)
              ..where((row) => row.cik.equals(cik) & row.kind.equals(kind))
              ..orderBy([(row) => OrderingTerm.asc(row.position)]))
            .get();
    return (note, lines);
  }

  /// Every note whose kind starts with [prefix], across all companies, without
  /// their lines: what the list needs to summarise answers in bulk, in one
  /// query rather than one per tile.
  Future<List<ResearchNoteRow>> researchNotesOfKind(String prefix) {
    return (select(
      researchNotes,
    )..where((row) => row.kind.like('$prefix%'))).get();
  }

  /// Replaces whatever was stored for [cik] and [kind].
  Future<void> saveResearchNote({
    required String cik,
    required String kind,
    required DateTime generatedAt,
    String? body,
    required List<({String label, String url, DateTime? happenedAt})> lines,
  }) async {
    await transaction(() async {
      await clearResearchNote(cik, kind);
      await into(researchNotes).insert(
        ResearchNotesCompanion.insert(
          cik: cik,
          kind: kind,
          generatedAt: generatedAt,
          body: Value(body),
        ),
      );
      await batch(
        (batch) => batch.insertAll(researchNoteLines, [
          for (final (index, line) in lines.indexed)
            ResearchNoteLinesCompanion.insert(
              cik: cik,
              kind: kind,
              position: index,
              label: line.label,
              url: line.url,
              happenedAt: Value(line.happenedAt),
            ),
        ]),
      );
    });
  }

  Future<void> clearResearchNote(String cik, String kind) async {
    await (delete(
      researchNoteLines,
    )..where((row) => row.cik.equals(cik) & row.kind.equals(kind))).go();
    await (delete(
      researchNotes,
    )..where((row) => row.cik.equals(cik) & row.kind.equals(kind))).go();
  }

  /// The price last entered for [cik], or `null` if none has been.
  Future<SharePriceRow?> priceFor(String cik) {
    return (select(
      sharePrices,
    )..where((row) => row.cik.equals(cik))).getSingleOrNull();
  }

  /// The last price of every filer that has one.
  Future<List<SharePriceRow>> allPrices() => select(sharePrices).get();

  /// Fires after every write to the stored prices, whoever made it.
  Stream<void> get priceChanges =>
      tableUpdates(TableUpdateQuery.onTable(sharePrices));

  /// Records a price for [cik], replacing any earlier entry.
  Future<void> savePrice(
    String cik, {
    required double pricePerShare,
    required DateTime asOf,
    required bool isQuoted,
    DateTime? fetchedAt,
  }) {
    return into(sharePrices).insertOnConflictUpdate(
      SharePricesCompanion.insert(
        cik: cik,
        pricePerShare: pricePerShare,
        asOf: asOf,
        isQuoted: Value(isQuoted),
        fetchedAt: Value(fetchedAt),
      ),
    );
  }

  /// Records a day's closing prices for many filers at once, replacing what
  /// each had. Which filers to leave alone is the caller's to decide: see
  /// [pricesKeptFrom].
  Future<void> savePrices(List<SharePricesCompanion> rows) async {
    if (rows.isEmpty) return;
    await batch(
      (batch) =>
          batch.insertAll(sharePrices, rows, mode: InsertMode.insertOrReplace),
    );
  }

  /// The filers whose stored price no close from before [when] may replace:
  /// one the reader typed, which is theirs, and a quote stamped at [when] or
  /// later, which is newer than the close — a report opened this morning
  /// quoted a live price, and yesterday's close landing after it would put
  /// the older figure back and stamp it as just asked for.
  Future<Set<String>> pricesKeptFrom(DateTime when) async {
    final rows =
        await (selectOnly(sharePrices)
              ..addColumns([sharePrices.cik])
              ..where(
                sharePrices.isQuoted.equals(false) |
                    sharePrices.asOf.isBiggerOrEqualValue(when),
              ))
            .get();
    return {for (final row in rows) row.read(sharePrices.cik)!};
  }

  /// Forgets the price entered for [cik].
  Future<void> clearPrice(String cik) {
    return (delete(sharePrices)..where((row) => row.cik.equals(cik))).go();
  }

  /// The tables an ingest replaces, parents before children: the order they
  /// are filled and renamed in. Everything else in the database — lists,
  /// notes, prices, settings — belongs to the reader and is never touched.
  List<TableInfo<Table, Object?>> get ingestedTables => [
    tickers,
    companies,
    fiscalYears,
    fiscalQuarters,
    trailingYears,
  ];

  /// What a shadow copy of [table] is called while a load fills it.
  static String shadowNameOf(TableInfo<Table, Object?> table) =>
      '${table.actualTableName}$_shadowSuffix';

  /// Creates an empty copy of every ingested table for a load to fill while
  /// the live ones go on being read.
  ///
  /// Copied from the live tables' own definitions, so a column a migration
  /// added is in the copy without anyone remembering to add it there. The
  /// foreign keys are pointed at the copies too: a company new in this archive
  /// is not in the live `companies`, and checked against it, its years would
  /// be refused.
  ///
  /// The tables carry no indexes beyond their primary keys, which come with
  /// the definition. One added later would have to be made here as well —
  /// a test fails if one appears.
  Future<void> createShadowTables() async {
    await dropShadowTables();
    final names = [for (final table in ingestedTables) table.actualTableName];
    final references = RegExp('REFERENCES "?(${names.join('|')})"?(\\s*\\()');
    for (final table in ingestedTables) {
      final name = table.actualTableName;
      final definition = await customSelect(
        "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = ?",
        variables: [Variable(name)],
      ).getSingle();
      final shadow = definition
          .read<String>('sql')
          .replaceFirst(
            RegExp('^CREATE TABLE (IF NOT EXISTS )?"?$name"?'),
            'CREATE TABLE "${shadowNameOf(table)}"',
          )
          .replaceAllMapped(
            references,
            (match) => 'REFERENCES "${match[1]}$_shadowSuffix"${match[2]}',
          );
      await customStatement(shadow);
    }
  }

  /// Queues [rows] for [table]'s shadow copy, as `insertAll` would for the
  /// table itself.
  ///
  /// By hand because drift's generated inserts name the live table and have
  /// no way to be pointed at another. Each row's values go through drift's
  /// own conversion, so a date is stored exactly as an insert into the live
  /// table would have stored it.
  void insertIntoShadow<T extends Table, D>(
    Batch batch,
    TableInfo<T, D> table,
    Iterable<Insertable<D>> rows,
  ) {
    final context = GenerationContext.fromDb(this);
    final into = shadowNameOf(table);
    for (final row in rows) {
      final columns = row.toColumns(true);
      final names = columns.keys.toList();
      batch.customStatement(
        'INSERT OR REPLACE INTO "$into" '
        '(${names.map((name) => '"$name"').join(', ')}) '
        'VALUES (${List.filled(names.length, '?').join(', ')})',
        [
          for (final name in names)
            switch (columns[name]) {
              final Variable<Object> variable => variable.mapToSimpleValue(
                context,
              ),
              final other => throw ArgumentError(
                'Cannot copy $other into $into',
              ),
            },
        ],
      );
    }
  }

  /// Puts the filled shadow copies in place of the live tables and records
  /// the ingest, in one transaction.
  ///
  /// Readers see the old figures or the new, never a mixture and never none:
  /// SQLite commits the whole swap or none of it. It is a handful of drops
  /// and renames — 80 ms against a full database — so the app's own queries
  /// queue behind it for no time anyone would notice. Renaming
  /// `companies_next` rewrites the children's references to it, so the
  /// foreign keys end up pointing where they always did.
  Future<void> swapInShadowTables({
    required int companyCount,
    DateTime? archiveLastModified,
    Duration? loadDuration,
  }) async {
    await transaction(() async {
      for (final table in ingestedTables.reversed) {
        await customStatement('DROP TABLE "${table.actualTableName}"');
      }
      for (final table in ingestedTables) {
        await customStatement(
          'ALTER TABLE "${shadowNameOf(table)}" '
          'RENAME TO "${table.actualTableName}"',
        );
      }
      await recordIngest(
        companyCount,
        archiveLastModified: archiveLastModified,
        loadDuration: loadDuration,
      );
    });
    // Behind drift's back, so it has to be told: anything watching these
    // tables would otherwise go on showing the rows that were just dropped.
    markTablesUpdated(ingestedTables);
  }

  /// Drops whatever shadow copies exist: a load that failed, or one the app
  /// was closed during.
  Future<void> dropShadowTables() async {
    for (final table in ingestedTables.reversed) {
      await customStatement('DROP TABLE IF EXISTS "${shadowNameOf(table)}"');
    }
  }

  Future<void> clearFinancials() async {
    await delete(trailingYears).go();
    await delete(fiscalQuarters).go();
    await delete(fiscalYears).go();
    await delete(companies).go();
    await delete(tickers).go();
    await delete(ingestRuns).go();
  }
}

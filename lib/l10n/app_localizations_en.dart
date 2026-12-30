// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'PickStock';

  @override
  String get stageDirectoryLabel => 'Ticker directory';

  @override
  String get stageDirectoryDetail => 'Symbols and company names';

  @override
  String get statDownloaded => 'Downloaded';

  @override
  String get statLoaded => 'Filers read';

  @override
  String get statDataSets => 'Data sets';

  @override
  String get statSpeed => 'Speed';

  @override
  String get statRemaining => 'Remaining';

  @override
  String get statPending => '—';

  @override
  String get stageSectorsLabel => 'Industry codes';

  @override
  String get stageSectorsDetail =>
      'A sector for each filer, about 60 MB a quarter';

  @override
  String ingestDataSets(int read, int total) {
    return '$read / $total';
  }

  @override
  String get stageDownloadLabel => 'SEC bulk archive';

  @override
  String get stageDownloadDetail => 'About 1.4 GB, downloaded once';

  @override
  String get stageLoadLabel => 'Local database';

  @override
  String get stageLoadDetail =>
      'Every filer in the archive — most have no ticker';

  @override
  String get ingestPreparing => 'Preparing your data';

  @override
  String ingestBytesOfTotal(String received, String total) {
    return '$received / $total';
  }

  @override
  String ingestRate(String rate) {
    return '$rate/s';
  }

  @override
  String ingestRateCompanies(int rate) {
    final intl.NumberFormat rateNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String rateString = rateNumberFormat.format(rate);

    return '$rateString/s';
  }

  @override
  String ingestRemaining(String duration) {
    return '$duration';
  }

  @override
  String ingestCompaniesOfTotal(int loaded, int total) {
    final intl.NumberFormat loadedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String loadedString = loadedNumberFormat.format(loaded);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$loadedString / $totalString';
  }

  @override
  String durationMinutesSeconds(int minutes, int seconds) {
    return '${minutes}m ${seconds}s';
  }

  @override
  String durationSeconds(int seconds) {
    return '${seconds}s';
  }

  @override
  String get gateChecking => 'Checking local data…';

  @override
  String get gateRequiredTitle => 'Financial data required';

  @override
  String get gateRequiredBody =>
      'PickStock reads ten years of filings from a database on this machine. Download SEC\'s bulk archive once — about 1.4 GB — and everything after that works offline.';

  @override
  String get gateStart => 'Download SEC data';

  @override
  String get gateFailedTitle => 'Download failed';

  @override
  String get gateFailedBody =>
      'The archive could not be fetched. Check your connection and try again.';

  @override
  String get gateRetry => 'Try again';

  @override
  String get gateRefresh => 'Refresh data';

  @override
  String get updateAvailable => 'Update available';

  @override
  String updateAvailableOn(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'SEC rebuilt the archive on $dateString. Download it to refresh your figures.';
  }

  @override
  String get dataAsOfLabel => 'SEC data';

  @override
  String dataAsOfDate(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return '$dateString';
  }

  @override
  String dataAsOfHint(DateTime date) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.yMMMd(localeName);
    final String dateString = dateDateFormat.format(date);

    return 'Your figures come from the archive SEC published on $dateString. PickStock looks for a newer one every time it starts.';
  }

  @override
  String get updateDownloading => 'Fetching…';

  @override
  String updateDownloadingPercent(int percent) {
    return 'Fetching $percent%';
  }

  @override
  String get updateDownloadingHint =>
      'SEC\'s archive is downloading in the background. Carry on using the app — loading it into the database is a separate step, which waits for you to start it.';

  @override
  String updateDownloadedPercent(int percent) {
    return '$percent% downloaded.';
  }

  @override
  String get updateCancelHint =>
      'Stop the download and throw away what has come down. An archive is only usable whole, so there is nothing to resume — starting again starts from the beginning.';

  @override
  String get updateCancelling => 'Stopping…';

  @override
  String get updateCancellingHint =>
      'The download is being stopped. It reads a data set at a time, so it can take a moment to reach a point where it can be left — nothing is written either way.';

  @override
  String get updateReady => 'Finish update';

  @override
  String get updateLoading => 'Loading…';

  @override
  String updateLoadingPercent(int percent) {
    return 'Loading $percent%';
  }

  @override
  String get updateLoadingHint =>
      'The new archive is loading in the background. Carry on using the app: your figures stay as they are until every company is in, then switch over at once.';

  @override
  String updateLoadedPercent(int percent) {
    return '$percent% loaded.';
  }

  @override
  String get updateReadyHint =>
      'The download is complete. Press to load it: it takes a few minutes in the background, and the app stays usable throughout.';

  @override
  String get updateFailed => 'Update failed';

  @override
  String get updateFailedHint =>
      'The update did not finish and nothing was changed — your figures are as they were. Press to try again.';

  @override
  String get ingestWarnLeave => 'This takes a few minutes. Leave the app open.';

  @override
  String napkinCaveatStockPay(String share) {
    return '$share of that spare cash was paid to staff in shares rather than money. No cash left the building, so the cash flow statement adds it back — but the shares were printed, and every holder owns a little less for it. The band above is struck after subtracting it.';
  }

  @override
  String napkinCaveatLeases(String share) {
    return '$share of what this company owes is rent it has committed to rather than money it has borrowed. A long lease is an obligation like a loan, and since 2019 it sits on the balance sheet as one, so it is counted here as debt.';
  }

  @override
  String get sectionCapitalReturned => 'What came back to owners';

  @override
  String get capitalReturnedHint =>
      'Dividends and buybacks together, against the spare cash the company generated. It answers the question the rest of the tab cannot: of what the business earned, how much of it actually reached the people who own it.';

  @override
  String get labelCapitalReturned => 'Returned in the year';

  @override
  String get labelDividends => 'Dividends';

  @override
  String get labelBuybacks => 'Buybacks';

  @override
  String capitalReturnedShare(String share) {
    return '$share of spare cash';
  }

  @override
  String get capitalReturnedNothing => 'None reported';

  @override
  String get capitalReturnedNote => 'Against the year\'s free cash flow';

  @override
  String get sectionOrderBook => 'Order book';

  @override
  String get orderBookHint =>
      'Revenue already under contract and not yet earned, as the company reports it under ASC 606. It is the only figure here that looks forwards — everything else is what has already been earned. Most filers report none.';

  @override
  String get labelOrderBook => 'Under contract';

  @override
  String orderBookAsAt(int year) {
    return 'As at the end of FY$year';
  }

  @override
  String get labelOrderBookYears => 'Years of revenue';

  @override
  String orderBookYears(String years) {
    return '$years years';
  }

  @override
  String get orderBookYearsNote => 'At the latest year\'s rate';

  @override
  String get labelOrderBookChange => 'Book year on year';

  @override
  String get orderBookChangeNote => 'Against the year before';

  @override
  String get orderBookWarning =>
      'The book shrank while revenue did not. Revenue is what has been earned and the book is what has been sold, so the years after this one are being sold more slowly than they are being delivered.';

  @override
  String get insightBusinessTitle => 'What the filings do not say';

  @override
  String get insightBusinessInvitation =>
      'EDGAR publishes no description of a business anywhere — the industry title above is the closest thing on file. A model on this machine can read around and say what this company actually sells, and what has been moving its revenue.';

  @override
  String get insightBusinessAction => 'Describe the business';

  @override
  String get insightInputsTitle => 'Do these figures mean what they appear to?';

  @override
  String get insightInputsInvitation =>
      'The band above is struck from the filing as tagged. A figure can be read correctly and still not mean what it looks like: cash that belongs to outside owners, a profit that is a tax release, a share count from before a split. A model can read the filing and say whether any of that applies here.';

  @override
  String get insightInputsAction => 'Check against the filing';

  @override
  String get insightExpectationsTitle => 'What anyone else expects';

  @override
  String get insightExpectationsInvitation =>
      'The rate above is what this price asks of the company. Whether the company itself expects it is not in the filings — that is guidance, an earnings call, a broker\'s note. A model can find what has been said and set it against the arithmetic.';

  @override
  String get insightExpectationsAction => 'Find what is expected';

  @override
  String get agoJustNow => 'just now';

  @override
  String agoMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String agoHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: 'an hour ago',
    );
    return '$_temp0';
  }

  @override
  String agoDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: 'yesterday',
    );
    return '$_temp0';
  }

  @override
  String agoMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: 'last month',
    );
    return '$_temp0';
  }

  @override
  String agoYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: 'last year',
    );
    return '$_temp0';
  }

  @override
  String noteGeneratedOn(DateTime when) {
    final intl.DateFormat whenDateFormat = intl.DateFormat.yMMMd(localeName);
    final String whenString = whenDateFormat.format(when);

    return 'Read on $whenString. Press to read it again — the web moves, and this did not.';
  }

  @override
  String get noteRegenerate => 'Read it again';

  @override
  String get insightReading => 'Reading…';

  @override
  String get insightReadingHint =>
      'Searching the web and reading what it finds. This takes about a minute.';

  @override
  String get insightSources => 'Sources';

  @override
  String get insightCaveat =>
      'Written by a model from pages it found, not from the filings. Check anything you would act on.';

  @override
  String get eventsTitle => 'Recent developments';

  @override
  String get sourceOpenExternally =>
      'Open in your browser. This pane closes, so the page is not open twice.';

  @override
  String get sourceClose => 'Close this pane';

  @override
  String get sourceUnavailable =>
      'This page cannot be shown here. Use the button above to open it in your browser.';

  @override
  String get eventsFetch => 'Fetch latest news';

  @override
  String get eventsFetchHint =>
      'A model on this machine searches the web and lists the three most recent developments worth an investor\'s attention. It takes about a minute.';

  @override
  String get eventsLoading => 'Reading…';

  @override
  String get eventsLoadingHint =>
      'Searching the web and reading what it finds. This takes about a minute.';

  @override
  String get eventsDoneHint =>
      'Read already. Open the company again to look afresh.';

  @override
  String get eventsEmpty => 'Nothing recent turned up.';

  @override
  String get eventsFailedNoKey => 'No web search set up';

  @override
  String get eventsFailedNoServer => 'Ollama is not running';

  @override
  String get researchFailedModelStalled =>
      'The model stopped responding — restart Ollama';

  @override
  String researchRetryWhenModelAnswers(String reason) {
    return '$reason · tries again when the model answers';
  }

  @override
  String researchRetryAt(String reason, String time) {
    return '$reason · tries again at $time';
  }

  @override
  String get eventsFailedNoModel => 'Model not installed in Ollama';

  @override
  String researchFailedSearchRefusedUntil(String time) {
    return 'Web search limited until $time';
  }

  @override
  String get researchFailedNothingFound => 'Nothing found on the web';

  @override
  String get researchFailedSearchRefused => 'Web search limit reached';

  @override
  String get researchFailedSearchUnavailable => 'Web search not reachable';

  @override
  String get eventsFailedOther => 'The model did not finish';

  @override
  String get researchTitle => 'Background tasks';

  @override
  String get researchMarkAllReadHint => 'Mark all as read';

  @override
  String get researchClearFinishedHint => 'Clear finished and failed tasks';

  @override
  String get researchNewsAction => 'Read recent news';

  @override
  String get researchStatusQueued => 'Waiting its turn';

  @override
  String get researchStatusRunning => 'Searching and reading…';

  @override
  String get researchStatusReady => 'Ready — open it';

  @override
  String get researchCancelHint =>
      'Drop this question. Nothing is kept, and the next one in the line starts.';

  @override
  String get researchDismissHint =>
      'Take this off the list. The answer stays on the company\'s report.';

  @override
  String get researchStatusOpened => 'Opened — open it again';

  @override
  String researchOpenHint(String company) {
    return 'Open $company where the answer landed.';
  }

  @override
  String get researchQueued => 'Queued';

  @override
  String get researchQueuedHint =>
      'Waiting its turn. The model answers one question at a time; the job list in the app bar has the line, and the way out of it.';

  @override
  String get researchJustFetched => 'Just fetched';

  @override
  String get jobsTooltip => 'Reports and running jobs';

  @override
  String get jobsTitle => 'Reports';

  @override
  String get jobsEmptyBody =>
      'Scan the companies you have filtered to find the ones priced below what their filings support.';

  @override
  String jobsStart(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Scan $countString companies';
  }

  @override
  String jobsStartFramework(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Run 7 questions for $countString companies',
      one: 'Run 7 questions for 1 company',
    );
    return '$_temp0';
  }

  @override
  String get jobsFrameworkBody =>
      'Ask the 7 framework questions for each company using the local model.';

  @override
  String get jobsRunningOne => 'A scan is already running.';

  @override
  String jobsProgress(int done, int total) {
    final intl.NumberFormat doneNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String doneString = doneNumberFormat.format(done);
    final intl.NumberFormat totalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String totalString = totalNumberFormat.format(total);

    return '$doneString of $totalString';
  }

  @override
  String jobsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count undervalued',
      one: '1 undervalued',
      zero: 'nothing yet',
    );
    return '$_temp0';
  }

  @override
  String jobsRemaining(String duration) {
    return '$duration left';
  }

  @override
  String get jobsCancel => 'Stop';

  @override
  String jobsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count undervalued',
      one: '1 undervalued',
      zero: 'Nothing undervalued',
    );
    return '$_temp0';
  }

  @override
  String get reportRename => 'Rename';

  @override
  String get reportDelete => 'Delete';

  @override
  String reportDeleteConfirm(String name) {
    return 'Delete “$name”? The companies in it are not affected.';
  }

  @override
  String reportSubtitle(int found, int valued, int considered) {
    final intl.NumberFormat valuedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String valuedString = valuedNumberFormat.format(valued);
    final intl.NumberFormat consideredNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String consideredString = consideredNumberFormat.format(considered);

    String _temp0 = intl.Intl.pluralLogic(
      found,
      locale: localeName,
      other: '$found of',
      one: '1 of',
    );
    return '$_temp0 $valuedString valued, from $consideredString filtered';
  }

  @override
  String get reportEmptyTitle => 'Nothing was undervalued';

  @override
  String get reportEmptyBody =>
      'Every company that could be valued was priced at or above the bottom of its range.';

  @override
  String get reportColumnUpside => 'Upside to low';

  @override
  String get reportColumnPrice => 'Price';

  @override
  String get reportColumnRange => 'Fair range';

  @override
  String reportSkippedNote(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString companies could not be valued and were skipped',
      one: 'One company could not be valued and was skipped',
      zero: '',
    );
    return '$_temp0 — no share count, no revenue, no positive cash stream, or a bank, insurer or REIT, which these figures cannot value.';
  }

  @override
  String get toggleTheme => 'Toggle light / dark theme';

  @override
  String browseSubtitle(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString tickers',
      one: '1 ticker',
    );
    return '$_temp0 in SEC\'s directory';
  }

  @override
  String get sortByName => 'Name (A–Z)';

  @override
  String get sortRevenueGrowth => 'Revenue growth, fastest first';

  @override
  String get sortFreeCashFlowOneYear => 'Free cash flow growth, 1 year';

  @override
  String get sortUpsideToLowDescending => 'Upside to fair low, largest first';

  @override
  String get sortUpsideToLowAscending => 'Upside to fair low, smallest first';

  @override
  String get sortUpsideToHighDescending => 'Upside to fair high, largest first';

  @override
  String get sortUpsideToHighAscending => 'Upside to fair high, smallest first';

  @override
  String get sectorTechnology => 'Tech';

  @override
  String get sectorHealthcare => 'Pharma & health';

  @override
  String get sectorFinancials => 'Finance';

  @override
  String get sectorRealEstate => 'Real estate';

  @override
  String get sectorEnergy => 'Energy';

  @override
  String get sectorUtilities => 'Utilities';

  @override
  String get sectorIndustrials => 'Industrials';

  @override
  String get sectorAutomotive => 'Automotive';

  @override
  String get sectorMaterials => 'Materials';

  @override
  String get sectorConsumer => 'Consumer';

  @override
  String get sectorCommunications => 'Media & telecom';

  @override
  String get sectorTransport => 'Transport';

  @override
  String get companySizeMega => 'Mega cap';

  @override
  String get companySizeLarge => 'Large cap';

  @override
  String get companySizeMid => 'Mid cap';

  @override
  String get companySizeSmall => 'Small cap';

  @override
  String get companySizeMicro => 'Micro cap';

  @override
  String companySizeRangeFrom(String from) {
    return '$from or more';
  }

  @override
  String companySizeRangeBetween(String from, String to) {
    return '$from to $to';
  }

  @override
  String companySizeRangeUpTo(String to) {
    return '$to or less';
  }

  @override
  String get sectorAll => 'All';

  @override
  String sectorNarrowedCount(int selected, int total) {
    return '$selected/$total';
  }

  @override
  String get sectorIndustriesHeader => 'SEC industries';

  @override
  String get sectorIndustriesHint => 'Hold ⇧ to pick several';

  @override
  String get sectorApplySelection => 'Apply selection';

  @override
  String get sectorAllIndustries => 'All industries';

  @override
  String sectorIndustryCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString companies',
      one: '1 company',
    );
    return '$_temp0';
  }

  @override
  String browseIndustriesFilter(String sector, int count) {
    return '$sector, $count industries';
  }

  @override
  String filterYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String get cashToDebtLabel => 'Cash > debt';

  @override
  String cashToDebtChip(String ratio) {
    return 'Cash ≥ $ratio debt';
  }

  @override
  String get cashToDebtHint =>
      'Only companies whose cash covers their borrowings at least this many times over, as of their latest filed year. Companies that owe nothing always pass.';

  @override
  String get cashToDebtAny => 'Any balance sheet';

  @override
  String get cashToDebtHeader => 'Cash covers debt at least';

  @override
  String get cashToDebtMoreThan => 'More cash than debt';

  @override
  String cashToDebtPreset(String ratio) {
    return '$ratio debt';
  }

  @override
  String get cashToDebtCustom => 'Custom';

  @override
  String get browsePositiveCashFlow => 'Cash generative';

  @override
  String get browsePositiveCashFlowHint =>
      'Only companies that turned more cash from operations than they spent on capital equipment, in every one of their latest filed years.';

  @override
  String get cashFilterAny => 'Any cash flow';

  @override
  String get cashFilterHeader => 'Free cash flow positive';

  @override
  String get cashFilterLatestYear => 'Latest year';

  @override
  String cashFilterYearsRunning(int years) {
    return '$years years running';
  }

  @override
  String cashFilterChip(int years) {
    return 'Cash generative $years yrs';
  }

  @override
  String get revenueFilterLabel => 'Revenue growth';

  @override
  String get revenueFilterHint =>
      'Only companies whose revenue grew over the window, ending at their latest filed year. Ranking by revenue growth uses the same window.';

  @override
  String get revenueFilterAny => 'Any revenue trend';

  @override
  String get revenueFilterGrowingHeader => 'Growing on average over';

  @override
  String get revenueFilterRisingHeader => 'Up every year for';

  @override
  String revenueFilterGrowingChip(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years-yr avg',
      one: '1 yr',
    );
    return 'Revenue ↑ $_temp0';
  }

  @override
  String revenueFilterRisingChip(int years) {
    return 'Revenue ↑ $years yrs running';
  }

  @override
  String get browseFilterPlaceholder => 'Filter by symbol or company name';

  @override
  String browseMatchCount(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString matches',
      one: '1 match',
      zero: 'No matches',
    );
    return '$_temp0';
  }

  @override
  String get browseEmptyTitle => 'No matching symbols';

  @override
  String browseEmptyBody(String query) {
    return 'Nothing in EDGAR\'s directory matches \"$query\".';
  }

  @override
  String frameworkGaugeTooltip(int satisfied, int total, int answered) {
    return '$satisfied of $total questions passed · $answered answered';
  }

  @override
  String get verdictFilterLabel => 'Filter by valuation';

  @override
  String verdictFilterClear(String verdict) {
    return '$verdict · press again to show all';
  }

  @override
  String browseValuingMore(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'valuing $countString more…',
      one: 'valuing 1 more…',
    );
    return '$_temp0';
  }

  @override
  String get verdictFilterNoneTitle => 'No matches';

  @override
  String get verdictFilterNoneBody =>
      'No company in this list matches that valuation at current prices.';

  @override
  String get backToList => 'Back to the list';

  @override
  String get idleTitle => 'Select a company';

  @override
  String get idleBody =>
      'Ten years of reported financials, a fair-value range and what the price is asking, sourced directly from SEC filings.';

  @override
  String get idleRecentTitle => 'Recently viewed';

  @override
  String get idleLeadersTitle => 'Largest by market value';

  @override
  String get idleSectorLeadersTitle => 'Largest by sector';

  @override
  String get idleSizeEmpty =>
      'No sector has a company of this size with a known price.';

  @override
  String idleLeadersNote(String date) {
    return 'Share price × shares outstanding. Prices as of $date.';
  }

  @override
  String loadingFetching(String ticker) {
    return 'Fetching XBRL company facts for $ticker…';
  }

  @override
  String get errorTitle => 'Could not build a snapshot';

  @override
  String errorUnknownTicker(String ticker) {
    return 'No SEC filer matches the ticker \"$ticker\".';
  }

  @override
  String errorNoAnnualData(String ticker) {
    return 'SEC EDGAR holds no annual (10-K) cash-flow figures for $ticker.';
  }

  @override
  String get errorNetwork =>
      'Could not reach SEC EDGAR. Check your connection and try again.';

  @override
  String get errorDatabaseEmpty =>
      'No data loaded yet. Download the SEC bulk archive to populate the local database.';

  @override
  String get errorService =>
      'SEC EDGAR returned an unexpected response. Try again in a moment.';

  @override
  String get retry => 'Try again';

  @override
  String get sectionSanityCheck => 'Sanity check';

  @override
  String sectionHighlights(String year) {
    return 'FY$year highlights';
  }

  @override
  String sectionQuarterHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last $count quarters',
      one: 'One quarter',
    );
    return '$_temp0';
  }

  @override
  String sectionHistory(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count-year',
      one: 'One year',
    );
    return '$_temp0 history';
  }

  @override
  String get checkRevenueGrowth => 'Revenue growing?';

  @override
  String get checkProfitable => 'Profitable?';

  @override
  String get checkNetCash => 'More cash than debt?';

  @override
  String get verdictYes => 'Yes';

  @override
  String get verdictNo => 'No';

  @override
  String get verdictUnknown => 'n/a';

  @override
  String detailRevenueGrowing(String percent) {
    return 'Growing $percent year over year';
  }

  @override
  String detailRevenueShrinking(String percent) {
    return 'Shrinking $percent year over year';
  }

  @override
  String detailProfitable(String amount) {
    return 'Net income of $amount';
  }

  @override
  String detailUnprofitable(String amount) {
    return 'Net loss of $amount';
  }

  @override
  String detailNetCash(String amount) {
    return 'Net cash of $amount';
  }

  @override
  String detailNetDebt(String amount) {
    return 'Net debt of $amount';
  }

  @override
  String get detailNotEnoughHistory => 'Not enough filing history';

  @override
  String get detailUnavailable => 'Not reported in these filings';

  @override
  String get labelFiscalYear => 'FY';

  @override
  String get labelPeriod => 'Period';

  @override
  String labelQuarterOfYear(int quarter, int year) {
    return 'Q$quarter FY$year';
  }

  @override
  String get periodAnnual => 'Annual';

  @override
  String get periodQuarterly => 'Quarterly';

  @override
  String get sortByYear => 'Sort by fiscal year';

  @override
  String get sortNewestFirst => 'Newest first';

  @override
  String get sortOldestFirst => 'Oldest first';

  @override
  String get labelRevenue => 'Revenue';

  @override
  String get labelRevenueGrowth => 'Rev YoY';

  @override
  String get labelNetIncome => 'Net income';

  @override
  String get labelFreeCashFlow => 'Free cash flow';

  @override
  String get labelTotalDebt => 'Total debt';

  @override
  String get labelCash => 'Cash';

  @override
  String get labelNetDebt => 'Net debt';

  @override
  String labelCik(String cik) {
    return 'CIK $cik';
  }

  @override
  String labelIndustryAndCik(String industry, String cik) {
    return '$industry · CIK $cik';
  }

  @override
  String get labelNetDebtPosition => 'Net debt';

  @override
  String priorNetDebt(String amount) {
    return 'was net debt of $amount';
  }

  @override
  String priorNetCash(String amount) {
    return 'was net cash of $amount';
  }

  @override
  String priorNetCashUp(String amount) {
    return 'up from net cash of $amount';
  }

  @override
  String priorNetCashDown(String amount) {
    return 'down from net cash of $amount';
  }

  @override
  String priorNetDebtUp(String amount) {
    return 'up from net debt of $amount';
  }

  @override
  String priorNetDebtDown(String amount) {
    return 'down from net debt of $amount';
  }

  @override
  String get labelNetCashPosition => 'Net cash';

  @override
  String get hintRevenue => 'Top-line sales reported on the income statement.';

  @override
  String get hintNetIncome =>
      'Bottom-line profit after every cost, tax and one-off.';

  @override
  String get hintFreeCashFlow =>
      'Operating cash flow minus capital expenditure — the cash the business actually keeps.';

  @override
  String get hintNetDebt =>
      'The gap between what the company owes and what it holds. The heading says which way round it is — Net cash when it holds more than it owes, Net debt when it owes more — so the amount itself carries no sign. What it holds counts treasuries and commercial paper, which settle a debt as readily as cash does.';

  @override
  String deltaVersusPriorYear(String year) {
    return 'vs FY$year';
  }

  @override
  String get tabOverview => 'Overview';

  @override
  String get tabValuation => 'Valuation';

  @override
  String get tabExpectations => 'Expectations';

  @override
  String get settingsTitle => 'PickStock Settings';

  @override
  String get settingsClose => 'Close';

  @override
  String get settingsSecDataTitle => 'SEC data';

  @override
  String get settingsSecDataDescription => 'SEC EDGAR filings stored locally.';

  @override
  String get settingsAutoDownloadLabel => 'Download updates automatically';

  @override
  String get settingsAutoDownloadDescription =>
      'Download new archives in the background when available (~1.4 GB).';

  @override
  String get settingsAutoApplyLabel => 'Apply updates automatically';

  @override
  String get settingsAutoApplyDescription =>
      'Install downloaded updates immediately without confirmation.';

  @override
  String settingsStatusCurrent(String date) {
    return 'Up to date ($date).';
  }

  @override
  String settingsStatusOffered(String date) {
    return 'New archive published on $date. It has not been downloaded.';
  }

  @override
  String get settingsStatusDownloading =>
      'Downloading update in the background…';

  @override
  String settingsStatusDownloadingPercent(int percent) {
    return 'Downloading update in the background: $percent%.';
  }

  @override
  String get settingsStatusCancelling => 'Cancelling download…';

  @override
  String get settingsStatusStaged =>
      'Update downloaded. Ready to load from the app bar.';

  @override
  String get settingsStatusLoading => 'Loading update in the background…';

  @override
  String settingsStatusLoadingPercent(int percent) {
    return 'Loading update in the background: $percent%.';
  }

  @override
  String get settingsStatusFailed => 'Download failed. Retry from the app bar.';

  @override
  String get settingsWebSearchLabel => 'Web search';

  @override
  String get settingsWebSearchHosted =>
      'Hosted search, which has a usage limit.';

  @override
  String get settingsWebSearchNone =>
      'Not set up: the model cannot read the web.';

  @override
  String get settingsWebSearchSwitchHint =>
      'Search on this Mac first. Off goes back to the hosted search.';

  @override
  String get searchSetupLink => 'Set up unlimited search';

  @override
  String get searchSetupTitle => 'Unlimited web search';

  @override
  String get searchSetupIntro =>
      'The hosted web search has a usage limit. A free search server (SearXNG) running on this Mac has none. It takes a few minutes, once.';

  @override
  String get searchSetupDockerTitle => 'Install a container app';

  @override
  String get searchSetupDockerBody =>
      'The search server runs in a container. Install Docker Desktop or OrbStack, open it, and wait until it says it is running. Skip this if you already have one.';

  @override
  String get searchSetupCommandTitle => 'Start the search server';

  @override
  String get searchSetupCommandBody =>
      'Open Terminal (Applications › Utilities), pick your shell, paste this command and press Return. The first run downloads the server, which takes a minute. It restarts on its own with your container app.';

  @override
  String get searchSetupCopy => 'Copy command';

  @override
  String get searchSetupCopied => 'Copied';

  @override
  String get searchSetupConnectTitle => 'Connect';

  @override
  String get searchSetupConnectBody =>
      'PickStock looks for the server every few seconds and switches to it once found.';

  @override
  String get searchSetupCheck => 'Check';

  @override
  String get searchSetupDone => 'Done';

  @override
  String get localSearchChecking => 'Looking for the search server…';

  @override
  String get localSearchConnected => 'Connected: searches run on this Mac';

  @override
  String get localSearchNotRunning => 'Not running: start your container app';

  @override
  String get localSearchJsonDisabled =>
      'Found, but JSON is off: run the command again';

  @override
  String get localSearchNotSearxng => 'Something else answers at this address';

  @override
  String get settingsResearchTitle => 'Research';

  @override
  String get settingsResearchDescription =>
      'Automated analysis using a local language model.';

  @override
  String get settingsAutoFetchBusinessLabel =>
      'Auto-fetch business description';

  @override
  String get settingsAutoFetchBusinessDescription =>
      'Fetch description when opening a company without one.';

  @override
  String get tabFramework => 'Framework';

  @override
  String get frameworkTitle => 'Seven questions';

  @override
  String get frameworkIntro =>
      'A filter that rules a company out fast. Each question is answered from the filings and the web; a single No and you move on, and only seven Yeses earn a place on a watchlist.';

  @override
  String get frameworkRun => 'Run the seven questions';

  @override
  String get frameworkRunHint =>
      'The local model works through all seven in order, from the filings on screen and what it finds on the web — several minutes in all. The job list in the app bar tracks it and brings you back here.';

  @override
  String get frameworkRunAgain => 'Run all again';

  @override
  String get frameworkRunAgainHint =>
      'Ask all seven again. The answers on file stay readable until the new ones land.';

  @override
  String frameworkProgress(int done, int total) {
    return '$done of $total answered';
  }

  @override
  String frameworkAnswering(String question) {
    return 'Answering $question';
  }

  @override
  String get frameworkWaiting => 'Waiting its turn behind another question';

  @override
  String get frameworkUnavailable =>
      'The answers need the local model and a web search key, neither of which is configured. What the filings say is shown under each question all the same.';

  @override
  String get frameworkOutcomeNotStarted => 'Not screened yet';

  @override
  String get frameworkOutcomeNotStartedDetail =>
      'Seven questions, about a minute each. The figures from the filings below are already in; the answers are not.';

  @override
  String get frameworkOutcomeIncomplete => 'Not settled yet';

  @override
  String frameworkOutcomeIncompleteDetail(int yes, int unclear, int open) {
    return '$yes Yes, $unclear unclear and $open still open — no No so far. Only seven Yeses earn a place on a watchlist.';
  }

  @override
  String get frameworkOutcomeMoveOn => 'Move on';

  @override
  String frameworkOutcomeMoveOnDetail(String questions) {
    return 'Fails on $questions. One No is enough — no exceptions, and no \"this time it\'s different\".';
  }

  @override
  String get frameworkOutcomeWatchlist => 'Watchlist candidate';

  @override
  String get frameworkOutcomeWatchlistDetail =>
      'Seven out of seven. It has earned a place on a watchlist.';

  @override
  String get listAnd => 'and';

  @override
  String get frameworkVerdictYes => 'Yes';

  @override
  String get frameworkVerdictNo => 'No';

  @override
  String get frameworkVerdictUnclear => 'Unclear';

  @override
  String get frameworkNotAsked => 'Not asked yet';

  @override
  String frameworkJumpHint(int number, String question) {
    return 'Question $number: $question';
  }

  @override
  String get frameworkLookFor => 'Look for';

  @override
  String get frameworkFromFilings => 'From the filings';

  @override
  String get frameworkEvidence => 'Evidence';

  @override
  String get frameworkFilingsMark => 'Filings';

  @override
  String get frameworkFilingsMarkHint =>
      'Read from the company\'s own SEC filings rather than from the web.';

  @override
  String get frameworkUnsourcedMark => 'Model\'s reading';

  @override
  String get frameworkUnsourcedMarkHint =>
      'No page was cited for this, and it quotes no figure from the filings: it is the model\'s own reading. Weigh it accordingly.';

  @override
  String get frameworkAskOne => 'Ask';

  @override
  String get frameworkAskOneHint =>
      'Put just this question to the local model.';

  @override
  String frameworkFailed(String reason) {
    return 'Not answered: $reason';
  }

  @override
  String get frameworkGrowthTitle => 'Is the business growing?';

  @override
  String get frameworkGrowthLabel => 'Growth';

  @override
  String get frameworkGrowthLookFor =>
      'Revenue over the last three to five years, and whether the latest quarters continue the trend. Flat or declining is a No.';

  @override
  String get frameworkMoatTitle => 'Can they defend their position?';

  @override
  String get frameworkMoatLabel => 'Moat';

  @override
  String get frameworkMoatLookFor =>
      'Network effects, brand power, switching costs. Could a competitor with unlimited capital take its customers within two years?';

  @override
  String get frameworkManagementTitle => 'Is management competent?';

  @override
  String get frameworkManagementLabel => 'Management';

  @override
  String get frameworkManagementLookFor =>
      'Capital allocation, insider buying, and whether it delivers on its promises. A CEO who promises the moon and never delivers is a No.';

  @override
  String get frameworkMarginsTitle => 'Are margins improving or declining?';

  @override
  String get frameworkMarginsLabel => 'Margins';

  @override
  String get frameworkMarginsLookFor =>
      'Gross and operating margin over three or more years. Compressing margins mean more competition or a weakening model.';

  @override
  String get frameworkCashTitle => 'What\'s the cash situation?';

  @override
  String get frameworkCashLabel => 'Cash';

  @override
  String get frameworkCashLookFor =>
      'Operating cash flow, and whether the profit turns into cash. It tells you whether the business is real or accounting.';

  @override
  String get frameworkRiskTitle => 'What\'s the risk?';

  @override
  String get frameworkRiskLabel => 'Risk';

  @override
  String get frameworkRiskLookFor =>
      'Three things that could kill the investment: regulation, competition, the economy, debt. If you cannot name three, you do not understand it well enough.';

  @override
  String get frameworkTimingTitle => 'Is the timing right?';

  @override
  String get frameworkTimingLabel => 'Timing';

  @override
  String get frameworkTimingLookFor =>
      'The price today against the fair range the valuation works out from the filings. Even a great company is a poor investment above it.';

  @override
  String get frameworkLayoutList => 'List view';

  @override
  String get frameworkLayoutListHint =>
      'Show all seven questions and answers in a vertical list';

  @override
  String get frameworkLayoutCarousel => 'Carousel view';

  @override
  String get frameworkLayoutCarouselHint =>
      'Scorecard on top with questions in a horizontal carousel';

  @override
  String get frameworkLayoutVertical => 'Vertical pane view';

  @override
  String get frameworkLayoutVerticalHint =>
      'Seven-questions pane on the left with answers on the right';

  @override
  String get frameworkVerticalExpandedHint =>
      'Show all seven answers as a list';

  @override
  String get frameworkVerticalCollapsed => 'Single answer';

  @override
  String get frameworkVerticalCollapsedHint =>
      'Show only the answer for the selected question';

  @override
  String get frameworkPinHeaderHint =>
      'Keep the seven questions scorecard pinned to the top while scrolling answers';

  @override
  String get frameworkUnpinHeaderHint =>
      'Allow the seven questions scorecard to scroll with answers';

  @override
  String get evidenceRevenue => 'Revenue';

  @override
  String get evidenceRevenueGrowthLatest => 'Latest year';

  @override
  String evidenceRevenueGrowthYears(int years) {
    return 'A year over $years years';
  }

  @override
  String get evidenceGrossMargin => 'Gross margin';

  @override
  String get evidenceOperatingMargin => 'Operating margin';

  @override
  String evidenceOperatingMarginChange(int years) {
    return 'Operating margin over $years years';
  }

  @override
  String get evidenceImpairment => 'Written down this year';

  @override
  String get evidenceOperatingMarginBeforeImpairment =>
      'Operating margin before the write-down';

  @override
  String get evidenceGrossMarginMissing =>
      'Gross profit is not tagged in this company\'s filings; the model reads it from the web.';

  @override
  String get evidenceReturnOnEquity => 'Return on equity';

  @override
  String evidenceShareCountChange(int years) {
    return 'Share count over $years years';
  }

  @override
  String get evidenceShareCount => 'Share count';

  @override
  String get evidenceCapitalReturned => 'Cash returned to owners';

  @override
  String get evidenceStockPay => 'Paid in shares';

  @override
  String get evidenceFreeCashFlow => 'Free cash flow';

  @override
  String get evidenceCashConversion => 'Operating cash flow to profit';

  @override
  String get evidenceNetDebt => 'Net debt';

  @override
  String get evidenceNetCash => 'Net cash';

  @override
  String get evidenceDebtPayback => 'Years of free cash flow to repay';

  @override
  String get evidenceInterestCover => 'Interest cover';

  @override
  String get evidencePrice => 'Price today';

  @override
  String get evidenceFairRange => 'Fair range from the filings';

  @override
  String get evidenceToRangeLow => 'To the bottom of the range';

  @override
  String get evidenceNoPrice =>
      'No price yet. The model looks one up; enter one on the valuation tab to judge it against the filings.';

  @override
  String get evidenceNone =>
      'Nothing in the filings settles this one: it is a question of reading.';

  @override
  String evidenceYearsValue(String years) {
    return '$years yrs';
  }

  @override
  String evidenceTimesValue(String times) {
    return '$times×';
  }

  @override
  String evidencePointsValue(String points) {
    return '$points pts';
  }

  @override
  String evidenceChartHint(int year, String value) {
    return 'FY$year: $value';
  }

  @override
  String get researchFrameworkAction => 'Run the seven questions';

  @override
  String researchFrameworkOneAction(String question) {
    return 'Ask again: $question';
  }

  @override
  String researchStatusStep(int done, int total) {
    return 'Answering $done of $total…';
  }

  @override
  String get sectionValuation => 'Fair value';

  @override
  String get hintSharePrice =>
      'The price one share trades at. Quoted from Finnhub where a key is configured. Click the price to type your own.';

  @override
  String get placeholderSharePrice => '0.00';

  @override
  String get valuationIdle =>
      'Enter the current share price to see how it compares with what the filings say the business earns.';

  @override
  String get footnotePriceSource =>
      'Prices come from Finnhub and are cached until they go stale; typing over one replaces it. Everything else is from the filings.';

  @override
  String get valuationNoShareCount =>
      'No share count is on file for this company, so its value cannot be split per share.';

  @override
  String get valuationDepositaryShare =>
      'The share price is for an American depositary share, which stands for several of the shares its filings count. The ratio is not on file, so its market value and fair value are unknown.';

  @override
  String quoteLive(String time) {
    return 'Live · $time';
  }

  @override
  String quoteStale(String time) {
    return 'Last quote · $time';
  }

  @override
  String get quoteEntered => 'Your price';

  @override
  String get quoteFetching => 'Fetching the price…';

  @override
  String get quoteRefresh => 'Fetch the current price';

  @override
  String get quoteNotConfigured =>
      'No quote service is configured, so the price is yours to enter.';

  @override
  String get quoteNoCoverage =>
      'No quote for this symbol — enter a price to value it.';

  @override
  String get quoteRateLimited =>
      'The minute\'s quote allowance is spent. Try again shortly.';

  @override
  String get quoteNetwork => 'Could not reach the quote service.';

  @override
  String get quoteJobRunning =>
      'A report is using the quote allowance. This price will refresh when it finishes.';

  @override
  String get quoteTimedOut => 'The quote service did not answer in time.';

  @override
  String get quoteService => 'The quote service refused the request.';

  @override
  String get verdictUndervalued => 'Undervalued';

  @override
  String get verdictFairlyValued => 'Fairly valued';

  @override
  String get verdictOvervalued => 'Overvalued';

  @override
  String get verdictNotValuable => 'Cannot be valued';

  @override
  String get verdictNotCovered => 'Not covered';

  @override
  String get detailUndervalued =>
      'The price is more than a third below what these earnings are worth — the margin the shares have to clear before they are called cheap.';

  @override
  String get detailFairlyValued =>
      'The price sits inside the range these earnings support.';

  @override
  String get detailOvervalued =>
      'The price is above the range these earnings support.';

  @override
  String get detailNotValuable =>
      'The company reports neither a profit nor free cash flow, so there is nothing to strike a multiple against.';

  @override
  String get detailNotCovered =>
      'A bank, insurer, lender or REIT. Its borrowing is its raw material and its cash flow swings with its balance sheet, so neither says what it earns — PickStock does not value it.';

  @override
  String get labelRangeLow => 'Range low';

  @override
  String get labelRangeHigh => 'Range high';

  @override
  String get labelPriceToday => 'Price today';

  @override
  String get priceEditorTitle => 'Set the share price';

  @override
  String get priceEditorHint =>
      'Replaces the quoted price until the next refresh.';

  @override
  String get priceEnter => 'Set a price';

  @override
  String get labelMarketCap => 'Market value';

  @override
  String get labelEnterpriseValue => 'Enterprise value';

  @override
  String get labelEarningsPerShare => 'Earnings per share';

  @override
  String valuationBasisLine(
    String low,
    String high,
    String basis,
    String amount,
    int years,
    String shares,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: 'typical of the last $years years',
      one: 'the latest year',
    );
    return '$low× to $high× $basis of $amount — $_temp0 — over $shares shares';
  }

  @override
  String valuationGrowthPremium(
    String flat,
    String discount,
    String premium,
    String growth,
  ) {
    return '$flat years at $discount, $premium more for growing $growth a year';
  }

  @override
  String valuationNoGrowthPremium(String flat, String discount) {
    return '$flat years at $discount, with nothing added for growth';
  }

  @override
  String valuationGrowthDiscount(
    String flat,
    String discount,
    String fewer,
    String decline,
  ) {
    return '$flat years at $discount, $fewer fewer for shrinking $decline a year per share';
  }

  @override
  String valuationMarginLine(String margin) {
    return 'Net cash added, debt beyond three years of cash taken off; the low end then cut by $margin as a margin for error';
  }

  @override
  String get basisFreeCashFlow => 'free cash flow';

  @override
  String get basisEarnings => 'net income';

  @override
  String get sectionExpectations => 'What the price is asking';

  @override
  String get expectationRequired => 'Growth the price requires';

  @override
  String expectationDelivered(int years) {
    return 'Growth delivered over $years years';
  }

  @override
  String expectationPerYear(String percent) {
    return '$percent a year';
  }

  @override
  String expectationBasis(String amount, String margin) {
    return 'Discounting $amount a year — this company\'s median free cash flow margin of $margin, after stock pay, on its latest revenue — over ten years, fading to 2.5%.';
  }

  @override
  String expectationBasisStake(String amount, String margin, String share) {
    return 'Discounting $amount a year — this company\'s median free cash flow margin of $margin, after stock pay, on its latest revenue, brought down to the $share of the business the listed shares own — over ten years, fading to 2.5%.';
  }

  @override
  String expectationNormalised(String reported, String gap) {
    return 'Its latest reported free cash flow was $reported, $gap against that, so the year as filed is not used on its own.';
  }

  @override
  String get expectationSensitivity =>
      'Required growth by the return a buyer wants';

  @override
  String get expectationWorth => 'Worth a share if it repeats its record';

  @override
  String expectationRate(String percent) {
    return '$percent return';
  }

  @override
  String get verdictBelowRecord => 'Asking less than it has delivered';

  @override
  String get verdictInLineWithRecord => 'Asking about what it has delivered';

  @override
  String get verdictBeyondRecord => 'Asking more than it has ever delivered';

  @override
  String get verdictExpectationUnknown =>
      'Not enough history to judge the price';

  @override
  String get detailBelowRecord =>
      'Even a buyer wanting an 11% return needs less growth than this company has managed. Either the market doubts the record repeats, or it has not noticed it.';

  @override
  String get detailInLineWithRecord =>
      'The growth the price requires sits inside what the company has actually produced, so the price is a reasonable reading of the record rather than a bet against it.';

  @override
  String get detailBeyondRecord =>
      'Even a buyer content with a 7% return needs more growth than this company has ever produced. That does not make the price wrong, but it does mean the case for it is not in the filings.';

  @override
  String get detailExpectationUnknown =>
      'Too few years on file, or no positive cash flow to discount.';

  @override
  String get footnoteExpectations =>
      'A discounted cash flow run backwards: the price is taken as given and the growth it implies is solved for, so the guess belongs to the market rather than to PickStock. The figure moves a long way with the return a buyer wants, which is why the whole band is shown.';

  @override
  String get watchlistAll => 'All companies';

  @override
  String get watchlistFilterLabel => 'List';

  @override
  String watchlistCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count companies',
      one: '1 company',
      zero: 'empty',
    );
    return '$_temp0';
  }

  @override
  String get watchlistNew => 'New list';

  @override
  String get watchlistEdit => 'Edit list';

  @override
  String get watchlistDelete => 'Delete list';

  @override
  String watchlistDeleteConfirm(String name) {
    return 'Delete “$name”? The companies in it are not affected.';
  }

  @override
  String get watchlistNamePlaceholder => 'Semiconductors, Dividend payers…';

  @override
  String get watchlistNameLabel => 'Name';

  @override
  String get watchlistColourLabel => 'Colour';

  @override
  String get watchlistSave => 'Save';

  @override
  String get watchlistCancel => 'Cancel';

  @override
  String get watchlistCreate => 'Create';

  @override
  String get watchlistNoMatchesTitle => 'Nothing in this list';

  @override
  String watchlistNoMatchesBody(String name) {
    return 'Open a company and add it to “$name”.';
  }

  @override
  String get watchlistStarAdd => 'Add to favourites';

  @override
  String get watchlistStarRemove => 'Remove from favourites';

  @override
  String get watchlistAddTo => 'Add to a list';

  @override
  String watchlistInLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count lists',
      one: 'In 1 list',
    );
    return '$_temp0';
  }

  @override
  String get watchlistNotInAny => 'Not in any list';

  @override
  String get napkinTitle => 'How this was worked out';

  @override
  String get napkinSubtitle =>
      'The whole calculation, in the order it happens.';

  @override
  String get napkinStep1Title => 'Buying the whole company';

  @override
  String napkinStep1Body(String price, String shares, String marketCap) {
    return 'A share costs $price. There are $shares of them, so buying every share costs $marketCap. That is what the market says the company is worth.';
  }

  @override
  String get napkinStep2Title => 'What you get for it';

  @override
  String napkinStep2Body(String revenue, String freeCashFlow) {
    return 'In its latest year the company took in $revenue and, after every bill including new equipment and the shares it paid its staff with, kept $freeCashFlow. That is one year\'s spare cash — what it earns annually, not a pile it has saved up.';
  }

  @override
  String napkinStep2BodyTypical(
    String revenue,
    String freeCashFlow,
    int years,
  ) {
    return 'In a typical year the company takes in $revenue and, after every bill including new equipment and the shares it pays its staff with, keeps $freeCashFlow. Typical means its middle year of the last $years on that measure, applied to what it sells today — so one unusual year, a tax bill or a building spree, cannot set the price. It earns this annually; it is not a pile it has saved up.';
  }

  @override
  String get napkinStep3TitleDebt =>
      'It owes money, and that is already counted';

  @override
  String get napkinStep3TitleCash => 'It holds spare cash';

  @override
  String napkinStep3BodyDebt(String netDebt, String freeCashFlow) {
    return 'The company owes $netDebt more than it holds. Its lenders are paid before the owners are, and that interest already came out of the $freeCashFlow above — so the cash figure is what is left for you after the debt has taken its cut.';
  }

  @override
  String napkinStep3BodyCash(String netCash, String freeCashFlow) {
    return 'The company holds $netCash more than it owes, so nothing is being siphoned off to lenders. The whole $freeCashFlow above belongs to the owners — and so does the $netCash, which is added to what the company is worth below.';
  }

  @override
  String get napkinStep3TitleExcess => 'It owes more than it can carry';

  @override
  String napkinStep3BodyExcess(
    String netDebt,
    String years,
    String freeCashFlow,
    String carried,
    String excess,
  ) {
    return 'The company owes $netDebt more than it holds — $years years of the $freeCashFlow it keeps. Its lenders are paid first and that interest already came out of the cash above, so up to $carried years\' worth is debt a business simply carries. The $excess beyond that is the lenders\' claim on the business itself, and comes off what it is worth below.';
  }

  @override
  String get napkinStep3TitleUnknown => 'What it owes is not on file';

  @override
  String napkinStep3BodyUnknown(String freeCashFlow) {
    return 'The filings carry no usable figure for its cash and debt, so nothing is added for cash or taken off for debt below. Any interest it pays already came out of the $freeCashFlow above, but debt beyond what that cash can carry would go unseen — check the balance sheet before trusting the range.';
  }

  @override
  String get napkinStep4Title => 'How many years of cash is that?';

  @override
  String napkinStep4Body(String marketCap, String freeCashFlow, String years) {
    return '$marketCap to buy every share, ÷ $freeCashFlow earned each year = $years years to get your money back, if the company never grows. The same question as asking how many years\' rent a flat costs.';
  }

  @override
  String get napkinStep5Title => 'How many years is fair?';

  @override
  String napkinStep5BodyFlat(String discount, String flat) {
    return 'Wanting $discount a year back, a business going nowhere is worth about $flat years of its cash — that is simply what those years add up to once each one is discounted. This one is not growing, so it gets no more than that.';
  }

  @override
  String napkinStep5BodyGrowing(
    String discount,
    String flat,
    String growth,
    String years,
    String low,
    String high,
  ) {
    return 'Wanting $discount a year back, a business going nowhere is worth about $flat years of its cash. This one grew $growth per share in its middle year of the last $years — the median, so one exceptional year cannot set the price, and per share, so revenue bought with newly printed shares does not count. Next year\'s cash should be bigger than this year\'s, so it is worth more: $low to $high years, the range being what a point either side of $discount does to the answer.';
  }

  @override
  String napkinStep5BodyShrinking(
    String discount,
    String flat,
    String decline,
    String years,
    String low,
    String high,
  ) {
    return 'Wanting $discount a year back, a business going nowhere is worth about $flat years of its cash. This one shrank $decline per share in its middle year of the last $years, so next year\'s cash is expected to be smaller than this year\'s and it is worth less: $low to $high years, the range being what a point either side of $discount does to the answer.';
  }

  @override
  String get napkinStep6Title => 'So what is the company worth?';

  @override
  String napkinStep6Body(
    String low,
    String high,
    String basis,
    String valueLow,
    String valueHigh,
  ) {
    return '$low to $high years of $basis is $valueLow to $valueHigh.';
  }

  @override
  String napkinStep6PlusCash(
    String netCash,
    String equityLow,
    String equityHigh,
  ) {
    return 'Add the $netCash it holds: $equityLow to $equityHigh for the whole company.';
  }

  @override
  String napkinStep6LessDebt(
    String excess,
    String equityLow,
    String equityHigh,
  ) {
    return 'Take off the $excess of debt beyond what it can carry: $equityLow to $equityHigh for the whole company.';
  }

  @override
  String get napkinStep6AsIs => 'That is what the whole company is worth.';

  @override
  String get napkinStep7Title => 'So what is a share worth?';

  @override
  String napkinStep7Body(
    String shares,
    String lowBefore,
    String rangeHigh,
    String margin,
    String rangeLow,
  ) {
    return 'Divide by $shares shares: $lowBefore to $rangeHigh. The bottom is then cut by $margin, to $rangeLow, in case any figure above is wrong — the stream, the growth, the return or the share count — and a price has to clear that before the shares are called cheap.';
  }

  @override
  String get napkinStep8Title => 'And the answer';

  @override
  String napkinStep8BodyUnder(String price, String rangeLow, String rangeHigh) {
    return 'You are paying $price, below the $rangeLow–$rangeHigh the earnings support, margin and all. That is the cheap side.';
  }

  @override
  String napkinStep8BodyFair(String price, String rangeLow, String rangeHigh) {
    return 'You are paying $price, inside the $rangeLow–$rangeHigh the earnings support. That is a normal price.';
  }

  @override
  String napkinStep8BodyOver(String price, String rangeLow, String rangeHigh) {
    return 'You are paying $price, above the $rangeLow–$rangeHigh the earnings support. You are paying for growth that has not happened yet.';
  }

  @override
  String get targetsTitle => 'What a share is worth if the record repeats';

  @override
  String get targetsBear => 'Bear';

  @override
  String get targetsNeutral => 'Neutral';

  @override
  String get targetsBull => 'Bull';

  @override
  String targetsGrowthAssumed(String growth) {
    return '$growth a year assumed';
  }

  @override
  String get targetsHowTitle => 'How these are worked out';

  @override
  String get targetsHowStep1Title => 'A year of cash to start from';

  @override
  String targetsHowStep1Sales(String revenue) {
    return 'In its latest fiscal year it sold $revenue.';
  }

  @override
  String targetsHowStep1SalesQuarter(String date, String revenue) {
    return 'In the twelve months to $date it sold $revenue.';
  }

  @override
  String targetsHowStep1Margin(String margin, String flow) {
    return 'Over the years on file it has turned $margin of what it sells into spare cash after paying its staff in shares, so the sum starts from $flow — its own typical conversion, not one unusual year.';
  }

  @override
  String targetsHowStep1MarginStake(
    String margin,
    String groupFlow,
    String share,
    String flow,
  ) {
    return 'Over the years on file it has turned $margin of what it sells into spare cash after paying its staff in shares, or $groupFlow a year — its own typical conversion, not one unusual year. Only $share of the business belongs to the listed shares, so the sum starts from their $flow of it.';
  }

  @override
  String get targetsHowStep2Title => 'Three rates it has actually managed';

  @override
  String targetsHowStep2Body(
    String rates,
    String years,
    String bear,
    String neutral,
    String bull,
  ) {
    return 'Its revenue grew $rates in the $years years on file. Its worst year gives the bear case at $bear, its middle year the neutral at $neutral, and its best year the bull at $bull. Nothing here is forecast — these are years it has already had.';
  }

  @override
  String get targetsHowStep3Title => 'Ten years of it, then the long run';

  @override
  String targetsHowStep3Body(String terminal, String discount, String tenYear) {
    return 'Each rate is grown out for ten years, fading to $terminal a year by the end — nothing outgrows the economy for ever. Every year\'s cash is then discounted at $discount, because money you get later is worth less than money you have now: a dollar arriving in ten years counts as $tenYear today. The years after that are valued as one lump on the same terms.';
  }

  @override
  String get targetsHowStep4Title => 'Split across the shares';

  @override
  String targetsHowStep4Body(
    String shares,
    String bear,
    String neutral,
    String bull,
  ) {
    return 'That total, divided by $shares shares, is what one share is worth under each reading: $bear bear, $neutral neutral, $bull bull.';
  }

  @override
  String targetsRateAssumed(String rate) {
    return 'Discounted at $rate, the same for every company';
  }

  @override
  String get targetsRateWhat =>
      'What a buyer should want back each year for holding this share rather than a government bond.';

  @override
  String get targetsRateAssumedWhy =>
      'The same for every company, on purpose. A return built from the share\'s own beta measures how its price has swung, not what the business is worth: the betas on file ran from 0.08 to 6.75 and decided the verdict more than the company did. Nine per cent is roughly what equities have returned over long stretches, and the band below shows what other returns would ask.';

  @override
  String get napkinCaveatTitle => 'Worth knowing';

  @override
  String napkinCaveatBuilding(String ratio) {
    return 'It spent $ratio× more on equipment than wore out, so last year\'s leftover cash on its own would understate what the business normally makes. The typical-year figure above allows for it.';
  }

  @override
  String napkinCaveatBuildingEarnings(String ratio) {
    return 'It spent $ratio× more on equipment than wore out. That spending is much of why it keeps no spare cash, and profit only charges the part that wore out, so the profit above is a stream the spending has not yet had to pay for.';
  }

  @override
  String napkinCaveatMargin(String points) {
    return 'Its profit margin is $points points below its own ten-year normal, so the sales growth above is being won at a lower profit.';
  }

  @override
  String napkinCaveatGrowthCapped(String actual, String credited) {
    return 'Its middle year grew $actual per share, but no business compounds like that for a decade, so only $credited a year is paid for.';
  }

  @override
  String filingsGrowing(String rate) {
    return 'Revenue grew $rate a year over the last three years, and the latest year kept rising.';
  }

  @override
  String filingsNotGrowing(String rate) {
    return 'Revenue grew $rate a year over the last three years: flat or shrinking once inflation is taken off.';
  }

  @override
  String filingsReversing(String rate, String latest) {
    return 'Revenue grew only $rate a year over three years, and the latest year fell $latest.';
  }

  @override
  String filingsDipInRise(String rate, String latest) {
    return 'Revenue grew $rate a year over three years but fell $latest in the latest: a dip or a turn, which the filings cannot say.';
  }

  @override
  String filingsMarginsHolding(String points) {
    return 'Margins moved $points points over three years: holding or rising.';
  }

  @override
  String filingsMarginsFalling(String points) {
    return 'Margins fell $points points over three years.';
  }

  @override
  String filingsMarginsSlipping(String points) {
    return 'Margins slipped $points points over three years: not yet a fall, no longer holding.';
  }

  @override
  String filingsCashBacked(String ratio) {
    return 'Cash from operations was $ratio× profit over three years, positive every year, with cash to spare after investment.';
  }

  @override
  String get filingsCashPositive =>
      'Cash from operations was positive every year for three years, with cash to spare after investment, though the company reports no profit.';

  @override
  String get filingsCashBurning =>
      'It spent more cash than it made over the last three years.';

  @override
  String filingsProfitNotCash(String ratio) {
    return 'Cash from operations was only $ratio× profit over three years: the profit is not arriving as cash.';
  }

  @override
  String get filingsCashUneven =>
      'Cash from operations was positive overall but not every year, or short of profit: too uneven to settle.';

  @override
  String filingsDebtBeyondCash(String years, String multiple) {
    return 'Its net debt would take $years years of typical spare cash to clear, and is $multiple× its operating profit before depreciation: more than the business can carry.';
  }

  @override
  String get filingsDebtWithoutEarnings =>
      'It owes more than it holds, with neither operating profit nor spare cash to pay it from.';

  @override
  String filingsInterestUncovered(String cover) {
    return 'Operating profit covers its interest only $cover×, and there is no spare cash to make up the rest.';
  }

  @override
  String filingsBelowRange(String price, String low, String high) {
    return 'At $price it is below the $low to $high the filings support.';
  }

  @override
  String filingsAboveRange(String price, String low, String high) {
    return 'At $price it is above the $low to $high the filings support.';
  }

  @override
  String filingsInRange(String price, String low, String high) {
    return 'At $price it sits within the $low to $high the filings support: not cheap enough to be the moment.';
  }

  @override
  String get filingsCannotValue =>
      'PickStock cannot value it from the filings, so there is no range to time a purchase against.';

  @override
  String get filingsNoPrice =>
      'There is no share price yet to time a purchase by.';

  @override
  String get frameworkModelNotes => 'The model\'s research';

  @override
  String get filingsSettled => 'From the filings';

  @override
  String get filingsSettledHint =>
      'Settled by a rule over the company\'s own figures, not by the model. The model\'s research, where it has been asked, is below as notes.';

  @override
  String filingsModelDisagrees(String verdict) {
    return 'The model\'s reading of its research was $verdict.';
  }

  @override
  String get filingsTimingNotAsked =>
      'Timing is read from the price against the range the filings support, so the model is not asked it.';

  @override
  String get napkinCaveatEarnings =>
      'It generates no spare cash, so this uses accounting profit instead — a weaker measure, because profit is an opinion and cash is a fact.';

  @override
  String napkinCaveatOutsideOwners(String share) {
    return 'Only $share of this business belongs to the listed shares; the rest is held by owners outside the company. The cash above is the whole group\'s brought down to that share, because the share count beside it counts the listed shares alone.';
  }

  @override
  String get napkinCaveatShareCount =>
      'It files no current share count, so the number above is the average across the fiscal year that its earnings are reported against. Every figure here is struck against it, so read them as approximate.';

  @override
  String napkinCaveatShareCountStale(String year) {
    return 'It last filed a share count in $year, so the number above is the average across the fiscal year that its earnings are reported against. Every figure here is struck against it, so read them as approximate.';
  }

  @override
  String get napkinCaveatShareCountQuarter =>
      'It files no current share count, so the number above is the diluted average from its latest quarterly report, the divisor its earnings are reported against. Every figure here is struck against it, so read them as approximate.';

  @override
  String napkinCaveatShareCountQuarterStale(String year) {
    return 'It last filed a share count in $year, so the number above is the diluted average from its latest quarterly report, the divisor its earnings are reported against. Every figure here is struck against it, so read them as approximate.';
  }

  @override
  String napkinCaveatQuarter(String date, String figures) {
    return 'Read from the latest quarterly report, to $date, because the annual report is older: $figures. The typical margin is still read across full years.';
  }

  @override
  String get napkinQuarterSales =>
      'the sales, for the twelve months to that date';

  @override
  String get napkinQuarterCashAndDebt => 'the cash and debt';

  @override
  String get napkinQuarterShareCount => 'the share count';

  @override
  String napkinListOfTwo(String first, String second) {
    return '$first and $second';
  }

  @override
  String napkinListOfThree(String first, String second, String third) {
    return '$first, $second and $third';
  }

  @override
  String get labelPriceEarnings => 'P/E';

  @override
  String get labelPriceToFreeCashFlow => 'P/FCF';

  @override
  String get labelFreeCashFlowYield => 'FCF yield';

  @override
  String get labelGrowthAdjusted => 'PEG';

  @override
  String get labelPriceToSales => 'P/S';

  @override
  String get hintPriceEarnings =>
      'Price divided by earnings per share: years of current profit the price costs. Blank at a loss, where the ratio means nothing.';

  @override
  String get hintPriceToFreeCashFlow =>
      'Years of spare cash the shares cost. Market value, not enterprise value, because this cash flow is already after interest.';

  @override
  String get hintFreeCashFlowYield =>
      'Free cash flow as a percentage of market value — what an owner earns at this price before any growth. Higher is cheaper.';

  @override
  String get hintGrowthAdjusted =>
      'The earnings multiple divided by the annual revenue growth rate. Under 1 means the growth more than covers the multiple.';

  @override
  String get hintPriceToSales =>
      'Market value over revenue. The fallback when a company has no profit to divide by, and worth little on its own.';

  @override
  String footnoteValuation(String low, String high, String basis) {
    return 'The fair range is a heuristic: $low–$high times the $basis the business typically keeps, at a 9% required return, paying for the growth each share has typically had. Net cash is added and debt beyond three years of cash flow taken off; the rest of the debt is already paid for out of the cash flow, which is after interest. The low end is a third below the arithmetic. It is a frame for the price, not a target.';
  }

  @override
  String get footnoteNegatives =>
      'Cash includes short-term investments. Net debt is negative when a company holds more of it than it owes.';

  @override
  String get footnoteSource =>
      'Source: SEC EDGAR XBRL company facts. Figures in USD millions. A sanity check on the shape of the numbers — not investment advice.';

  @override
  String get footnoteQuarters =>
      'Fourth-quarter income and cash-flow figures are derived by subtracting the first three quarters from the full year; balance-sheet figures are as filed.';
}

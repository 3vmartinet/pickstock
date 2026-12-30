import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'PickStock'**
  String get appTitle;

  /// No description provided for @stageDirectoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Ticker directory'**
  String get stageDirectoryLabel;

  /// No description provided for @stageDirectoryDetail.
  ///
  /// In en, this message translates to:
  /// **'Symbols and company names'**
  String get stageDirectoryDetail;

  /// No description provided for @statDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get statDownloaded;

  /// No description provided for @statLoaded.
  ///
  /// In en, this message translates to:
  /// **'Filers read'**
  String get statLoaded;

  /// No description provided for @statDataSets.
  ///
  /// In en, this message translates to:
  /// **'Data sets'**
  String get statDataSets;

  /// No description provided for @statSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get statSpeed;

  /// No description provided for @statRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get statRemaining;

  /// No description provided for @statPending.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get statPending;

  /// No description provided for @stageSectorsLabel.
  ///
  /// In en, this message translates to:
  /// **'Industry codes'**
  String get stageSectorsLabel;

  /// No description provided for @stageSectorsDetail.
  ///
  /// In en, this message translates to:
  /// **'A sector for each filer, about 60 MB a quarter'**
  String get stageSectorsDetail;

  /// No description provided for @ingestDataSets.
  ///
  /// In en, this message translates to:
  /// **'{read} / {total}'**
  String ingestDataSets(int read, int total);

  /// No description provided for @stageDownloadLabel.
  ///
  /// In en, this message translates to:
  /// **'SEC bulk archive'**
  String get stageDownloadLabel;

  /// No description provided for @stageDownloadDetail.
  ///
  /// In en, this message translates to:
  /// **'About 1.4 GB, downloaded once'**
  String get stageDownloadDetail;

  /// No description provided for @stageLoadLabel.
  ///
  /// In en, this message translates to:
  /// **'Local database'**
  String get stageLoadLabel;

  /// No description provided for @stageLoadDetail.
  ///
  /// In en, this message translates to:
  /// **'Every filer in the archive — most have no ticker'**
  String get stageLoadDetail;

  /// No description provided for @ingestPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your data'**
  String get ingestPreparing;

  /// No description provided for @ingestBytesOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{received} / {total}'**
  String ingestBytesOfTotal(String received, String total);

  /// No description provided for @ingestRate.
  ///
  /// In en, this message translates to:
  /// **'{rate}/s'**
  String ingestRate(String rate);

  /// No description provided for @ingestRateCompanies.
  ///
  /// In en, this message translates to:
  /// **'{rate}/s'**
  String ingestRateCompanies(int rate);

  /// No description provided for @ingestRemaining.
  ///
  /// In en, this message translates to:
  /// **'{duration}'**
  String ingestRemaining(String duration);

  /// No description provided for @ingestCompaniesOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{loaded} / {total}'**
  String ingestCompaniesOfTotal(int loaded, int total);

  /// No description provided for @durationMinutesSeconds.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m {seconds}s'**
  String durationMinutesSeconds(int minutes, int seconds);

  /// No description provided for @durationSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String durationSeconds(int seconds);

  /// No description provided for @gateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking local data…'**
  String get gateChecking;

  /// No description provided for @gateRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial data required'**
  String get gateRequiredTitle;

  /// No description provided for @gateRequiredBody.
  ///
  /// In en, this message translates to:
  /// **'PickStock reads ten years of filings from a database on this machine. Download SEC\'s bulk archive once — about 1.4 GB — and everything after that works offline.'**
  String get gateRequiredBody;

  /// No description provided for @gateStart.
  ///
  /// In en, this message translates to:
  /// **'Download SEC data'**
  String get gateStart;

  /// No description provided for @gateFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get gateFailedTitle;

  /// No description provided for @gateFailedBody.
  ///
  /// In en, this message translates to:
  /// **'The archive could not be fetched. Check your connection and try again.'**
  String get gateFailedBody;

  /// No description provided for @gateRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get gateRetry;

  /// No description provided for @gateRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh data'**
  String get gateRefresh;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get updateAvailable;

  /// No description provided for @updateAvailableOn.
  ///
  /// In en, this message translates to:
  /// **'SEC rebuilt the archive on {date}. Download it to refresh your figures.'**
  String updateAvailableOn(DateTime date);

  /// No description provided for @dataAsOfLabel.
  ///
  /// In en, this message translates to:
  /// **'SEC data'**
  String get dataAsOfLabel;

  /// No description provided for @dataAsOfDate.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String dataAsOfDate(DateTime date);

  /// No description provided for @dataAsOfHint.
  ///
  /// In en, this message translates to:
  /// **'Your figures come from the archive SEC published on {date}. PickStock looks for a newer one every time it starts.'**
  String dataAsOfHint(DateTime date);

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Fetching…'**
  String get updateDownloading;

  /// No description provided for @updateDownloadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Fetching {percent}%'**
  String updateDownloadingPercent(int percent);

  /// No description provided for @updateDownloadingHint.
  ///
  /// In en, this message translates to:
  /// **'SEC\'s archive is downloading in the background. Carry on using the app — loading it into the database is a separate step, which waits for you to start it.'**
  String get updateDownloadingHint;

  /// No description provided for @updateDownloadedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% downloaded.'**
  String updateDownloadedPercent(int percent);

  /// No description provided for @updateCancelHint.
  ///
  /// In en, this message translates to:
  /// **'Stop the download and throw away what has come down. An archive is only usable whole, so there is nothing to resume — starting again starts from the beginning.'**
  String get updateCancelHint;

  /// No description provided for @updateCancelling.
  ///
  /// In en, this message translates to:
  /// **'Stopping…'**
  String get updateCancelling;

  /// No description provided for @updateCancellingHint.
  ///
  /// In en, this message translates to:
  /// **'The download is being stopped. It reads a data set at a time, so it can take a moment to reach a point where it can be left — nothing is written either way.'**
  String get updateCancellingHint;

  /// No description provided for @updateReady.
  ///
  /// In en, this message translates to:
  /// **'Finish update'**
  String get updateReady;

  /// No description provided for @updateLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get updateLoading;

  /// No description provided for @updateLoadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Loading {percent}%'**
  String updateLoadingPercent(int percent);

  /// No description provided for @updateLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'The new archive is loading in the background. Carry on using the app: your figures stay as they are until every company is in, then switch over at once.'**
  String get updateLoadingHint;

  /// No description provided for @updateLoadedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% loaded.'**
  String updateLoadedPercent(int percent);

  /// No description provided for @updateReadyHint.
  ///
  /// In en, this message translates to:
  /// **'The download is complete. Press to load it: it takes a few minutes in the background, and the app stays usable throughout.'**
  String get updateReadyHint;

  /// No description provided for @updateFailed.
  ///
  /// In en, this message translates to:
  /// **'Update failed'**
  String get updateFailed;

  /// No description provided for @updateFailedHint.
  ///
  /// In en, this message translates to:
  /// **'The update did not finish and nothing was changed — your figures are as they were. Press to try again.'**
  String get updateFailedHint;

  /// No description provided for @ingestWarnLeave.
  ///
  /// In en, this message translates to:
  /// **'This takes a few minutes. Leave the app open.'**
  String get ingestWarnLeave;

  /// No description provided for @napkinCaveatStockPay.
  ///
  /// In en, this message translates to:
  /// **'{share} of that spare cash was paid to staff in shares rather than money. No cash left the building, so the cash flow statement adds it back — but the shares were printed, and every holder owns a little less for it. The band above is struck after subtracting it.'**
  String napkinCaveatStockPay(String share);

  /// No description provided for @napkinCaveatLeases.
  ///
  /// In en, this message translates to:
  /// **'{share} of what this company owes is rent it has committed to rather than money it has borrowed. A long lease is an obligation like a loan, and since 2019 it sits on the balance sheet as one, so it is counted here as debt.'**
  String napkinCaveatLeases(String share);

  /// No description provided for @sectionCapitalReturned.
  ///
  /// In en, this message translates to:
  /// **'What came back to owners'**
  String get sectionCapitalReturned;

  /// No description provided for @capitalReturnedHint.
  ///
  /// In en, this message translates to:
  /// **'Dividends and buybacks together, against the spare cash the company generated. It answers the question the rest of the tab cannot: of what the business earned, how much of it actually reached the people who own it.'**
  String get capitalReturnedHint;

  /// No description provided for @labelCapitalReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned in the year'**
  String get labelCapitalReturned;

  /// No description provided for @labelDividends.
  ///
  /// In en, this message translates to:
  /// **'Dividends'**
  String get labelDividends;

  /// No description provided for @labelBuybacks.
  ///
  /// In en, this message translates to:
  /// **'Buybacks'**
  String get labelBuybacks;

  /// No description provided for @capitalReturnedShare.
  ///
  /// In en, this message translates to:
  /// **'{share} of spare cash'**
  String capitalReturnedShare(String share);

  /// No description provided for @capitalReturnedNothing.
  ///
  /// In en, this message translates to:
  /// **'None reported'**
  String get capitalReturnedNothing;

  /// No description provided for @capitalReturnedNote.
  ///
  /// In en, this message translates to:
  /// **'Against the year\'s free cash flow'**
  String get capitalReturnedNote;

  /// No description provided for @sectionOrderBook.
  ///
  /// In en, this message translates to:
  /// **'Order book'**
  String get sectionOrderBook;

  /// No description provided for @orderBookHint.
  ///
  /// In en, this message translates to:
  /// **'Revenue already under contract and not yet earned, as the company reports it under ASC 606. It is the only figure here that looks forwards — everything else is what has already been earned. Most filers report none.'**
  String get orderBookHint;

  /// No description provided for @labelOrderBook.
  ///
  /// In en, this message translates to:
  /// **'Under contract'**
  String get labelOrderBook;

  /// No description provided for @orderBookAsAt.
  ///
  /// In en, this message translates to:
  /// **'As at the end of FY{year}'**
  String orderBookAsAt(int year);

  /// No description provided for @labelOrderBookYears.
  ///
  /// In en, this message translates to:
  /// **'Years of revenue'**
  String get labelOrderBookYears;

  /// No description provided for @orderBookYears.
  ///
  /// In en, this message translates to:
  /// **'{years} years'**
  String orderBookYears(String years);

  /// No description provided for @orderBookYearsNote.
  ///
  /// In en, this message translates to:
  /// **'At the latest year\'s rate'**
  String get orderBookYearsNote;

  /// No description provided for @labelOrderBookChange.
  ///
  /// In en, this message translates to:
  /// **'Book year on year'**
  String get labelOrderBookChange;

  /// No description provided for @orderBookChangeNote.
  ///
  /// In en, this message translates to:
  /// **'Against the year before'**
  String get orderBookChangeNote;

  /// No description provided for @orderBookWarning.
  ///
  /// In en, this message translates to:
  /// **'The book shrank while revenue did not. Revenue is what has been earned and the book is what has been sold, so the years after this one are being sold more slowly than they are being delivered.'**
  String get orderBookWarning;

  /// No description provided for @insightBusinessTitle.
  ///
  /// In en, this message translates to:
  /// **'What the filings do not say'**
  String get insightBusinessTitle;

  /// No description provided for @insightBusinessInvitation.
  ///
  /// In en, this message translates to:
  /// **'EDGAR publishes no description of a business anywhere — the industry title above is the closest thing on file. A model on this machine can read around and say what this company actually sells, and what has been moving its revenue.'**
  String get insightBusinessInvitation;

  /// No description provided for @insightBusinessAction.
  ///
  /// In en, this message translates to:
  /// **'Describe the business'**
  String get insightBusinessAction;

  /// No description provided for @insightInputsTitle.
  ///
  /// In en, this message translates to:
  /// **'Do these figures mean what they appear to?'**
  String get insightInputsTitle;

  /// No description provided for @insightInputsInvitation.
  ///
  /// In en, this message translates to:
  /// **'The band above is struck from the filing as tagged. A figure can be read correctly and still not mean what it looks like: cash that belongs to outside owners, a profit that is a tax release, a share count from before a split. A model can read the filing and say whether any of that applies here.'**
  String get insightInputsInvitation;

  /// No description provided for @insightInputsAction.
  ///
  /// In en, this message translates to:
  /// **'Check against the filing'**
  String get insightInputsAction;

  /// No description provided for @insightExpectationsTitle.
  ///
  /// In en, this message translates to:
  /// **'What anyone else expects'**
  String get insightExpectationsTitle;

  /// No description provided for @insightExpectationsInvitation.
  ///
  /// In en, this message translates to:
  /// **'The rate above is what this price asks of the company. Whether the company itself expects it is not in the filings — that is guidance, an earnings call, a broker\'s note. A model can find what has been said and set it against the arithmetic.'**
  String get insightExpectationsInvitation;

  /// No description provided for @insightExpectationsAction.
  ///
  /// In en, this message translates to:
  /// **'Find what is expected'**
  String get insightExpectationsAction;

  /// No description provided for @agoJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get agoJustNow;

  /// No description provided for @agoMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 min ago} other{{count} min ago}}'**
  String agoMinutes(int count);

  /// No description provided for @agoHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{an hour ago} other{{count} hours ago}}'**
  String agoHours(int count);

  /// No description provided for @agoDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{yesterday} other{{count} days ago}}'**
  String agoDays(int count);

  /// No description provided for @agoMonths.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{last month} other{{count} months ago}}'**
  String agoMonths(int count);

  /// No description provided for @agoYears.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{last year} other{{count} years ago}}'**
  String agoYears(int count);

  /// No description provided for @noteGeneratedOn.
  ///
  /// In en, this message translates to:
  /// **'Read on {when}. Press to read it again — the web moves, and this did not.'**
  String noteGeneratedOn(DateTime when);

  /// No description provided for @noteRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Read it again'**
  String get noteRegenerate;

  /// No description provided for @insightReading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get insightReading;

  /// No description provided for @insightReadingHint.
  ///
  /// In en, this message translates to:
  /// **'Searching the web and reading what it finds. This takes about a minute.'**
  String get insightReadingHint;

  /// No description provided for @insightSources.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get insightSources;

  /// No description provided for @insightCaveat.
  ///
  /// In en, this message translates to:
  /// **'Written by a model from pages it found, not from the filings. Check anything you would act on.'**
  String get insightCaveat;

  /// No description provided for @eventsTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent developments'**
  String get eventsTitle;

  /// No description provided for @sourceOpenExternally.
  ///
  /// In en, this message translates to:
  /// **'Open in your browser. This pane closes, so the page is not open twice.'**
  String get sourceOpenExternally;

  /// No description provided for @sourceClose.
  ///
  /// In en, this message translates to:
  /// **'Close this pane'**
  String get sourceClose;

  /// No description provided for @sourceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This page cannot be shown here. Use the button above to open it in your browser.'**
  String get sourceUnavailable;

  /// No description provided for @eventsFetch.
  ///
  /// In en, this message translates to:
  /// **'Fetch latest news'**
  String get eventsFetch;

  /// No description provided for @eventsFetchHint.
  ///
  /// In en, this message translates to:
  /// **'A model on this machine searches the web and lists the three most recent developments worth an investor\'s attention. It takes about a minute.'**
  String get eventsFetchHint;

  /// No description provided for @eventsLoading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get eventsLoading;

  /// No description provided for @eventsLoadingHint.
  ///
  /// In en, this message translates to:
  /// **'Searching the web and reading what it finds. This takes about a minute.'**
  String get eventsLoadingHint;

  /// No description provided for @eventsDoneHint.
  ///
  /// In en, this message translates to:
  /// **'Read already. Open the company again to look afresh.'**
  String get eventsDoneHint;

  /// No description provided for @eventsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing recent turned up.'**
  String get eventsEmpty;

  /// No description provided for @eventsFailedNoKey.
  ///
  /// In en, this message translates to:
  /// **'No web search set up'**
  String get eventsFailedNoKey;

  /// No description provided for @eventsFailedNoServer.
  ///
  /// In en, this message translates to:
  /// **'Ollama is not running'**
  String get eventsFailedNoServer;

  /// No description provided for @researchFailedModelStalled.
  ///
  /// In en, this message translates to:
  /// **'The model stopped responding — restart Ollama'**
  String get researchFailedModelStalled;

  /// No description provided for @researchRetryWhenModelAnswers.
  ///
  /// In en, this message translates to:
  /// **'{reason} · tries again when the model answers'**
  String researchRetryWhenModelAnswers(String reason);

  /// No description provided for @researchRetryAt.
  ///
  /// In en, this message translates to:
  /// **'{reason} · tries again at {time}'**
  String researchRetryAt(String reason, String time);

  /// No description provided for @eventsFailedNoModel.
  ///
  /// In en, this message translates to:
  /// **'Model not installed in Ollama'**
  String get eventsFailedNoModel;

  /// No description provided for @researchFailedSearchRefusedUntil.
  ///
  /// In en, this message translates to:
  /// **'Web search limited until {time}'**
  String researchFailedSearchRefusedUntil(String time);

  /// No description provided for @researchFailedNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found on the web'**
  String get researchFailedNothingFound;

  /// No description provided for @researchFailedSearchRefused.
  ///
  /// In en, this message translates to:
  /// **'Web search limit reached'**
  String get researchFailedSearchRefused;

  /// No description provided for @researchFailedSearchUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Web search not reachable'**
  String get researchFailedSearchUnavailable;

  /// No description provided for @eventsFailedOther.
  ///
  /// In en, this message translates to:
  /// **'The model did not finish'**
  String get eventsFailedOther;

  /// No description provided for @researchTitle.
  ///
  /// In en, this message translates to:
  /// **'Background tasks'**
  String get researchTitle;

  /// No description provided for @researchMarkAllReadHint.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get researchMarkAllReadHint;

  /// No description provided for @researchClearFinishedHint.
  ///
  /// In en, this message translates to:
  /// **'Clear finished and failed tasks'**
  String get researchClearFinishedHint;

  /// No description provided for @researchNewsAction.
  ///
  /// In en, this message translates to:
  /// **'Read recent news'**
  String get researchNewsAction;

  /// No description provided for @researchStatusQueued.
  ///
  /// In en, this message translates to:
  /// **'Waiting its turn'**
  String get researchStatusQueued;

  /// No description provided for @researchStatusRunning.
  ///
  /// In en, this message translates to:
  /// **'Searching and reading…'**
  String get researchStatusRunning;

  /// No description provided for @researchStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready — open it'**
  String get researchStatusReady;

  /// No description provided for @researchCancelHint.
  ///
  /// In en, this message translates to:
  /// **'Drop this question. Nothing is kept, and the next one in the line starts.'**
  String get researchCancelHint;

  /// No description provided for @researchDismissHint.
  ///
  /// In en, this message translates to:
  /// **'Take this off the list. The answer stays on the company\'s report.'**
  String get researchDismissHint;

  /// No description provided for @researchStatusOpened.
  ///
  /// In en, this message translates to:
  /// **'Opened — open it again'**
  String get researchStatusOpened;

  /// No description provided for @researchOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Open {company} where the answer landed.'**
  String researchOpenHint(String company);

  /// No description provided for @researchQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get researchQueued;

  /// No description provided for @researchQueuedHint.
  ///
  /// In en, this message translates to:
  /// **'Waiting its turn. The model answers one question at a time; the job list in the app bar has the line, and the way out of it.'**
  String get researchQueuedHint;

  /// No description provided for @researchJustFetched.
  ///
  /// In en, this message translates to:
  /// **'Just fetched'**
  String get researchJustFetched;

  /// No description provided for @jobsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reports and running jobs'**
  String get jobsTooltip;

  /// No description provided for @jobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get jobsTitle;

  /// No description provided for @jobsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Scan the companies you have filtered to find the ones priced below what their filings support.'**
  String get jobsEmptyBody;

  /// No description provided for @jobsStart.
  ///
  /// In en, this message translates to:
  /// **'Scan {count} companies'**
  String jobsStart(int count);

  /// No description provided for @jobsStartFramework.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Run 7 questions for 1 company} other{Run 7 questions for {count} companies}}'**
  String jobsStartFramework(int count);

  /// No description provided for @jobsFrameworkBody.
  ///
  /// In en, this message translates to:
  /// **'Ask the 7 framework questions for each company using the local model.'**
  String get jobsFrameworkBody;

  /// No description provided for @jobsRunningOne.
  ///
  /// In en, this message translates to:
  /// **'A scan is already running.'**
  String get jobsRunningOne;

  /// No description provided for @jobsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String jobsProgress(int done, int total);

  /// No description provided for @jobsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{nothing yet} =1{1 undervalued} other{{count} undervalued}}'**
  String jobsFound(int count);

  /// No description provided for @jobsRemaining.
  ///
  /// In en, this message translates to:
  /// **'{duration} left'**
  String jobsRemaining(String duration);

  /// No description provided for @jobsCancel.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get jobsCancel;

  /// No description provided for @jobsDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing undervalued} =1{1 undervalued} other{{count} undervalued}}'**
  String jobsDone(int count);

  /// No description provided for @reportRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get reportRename;

  /// No description provided for @reportDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get reportDelete;

  /// No description provided for @reportDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”? The companies in it are not affected.'**
  String reportDeleteConfirm(String name);

  /// No description provided for @reportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{found, plural, =1{1 of} other{{found} of}} {valued} valued, from {considered} filtered'**
  String reportSubtitle(int found, int valued, int considered);

  /// No description provided for @reportEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing was undervalued'**
  String get reportEmptyTitle;

  /// No description provided for @reportEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every company that could be valued was priced at or above the bottom of its range.'**
  String get reportEmptyBody;

  /// No description provided for @reportColumnUpside.
  ///
  /// In en, this message translates to:
  /// **'Upside to low'**
  String get reportColumnUpside;

  /// No description provided for @reportColumnPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get reportColumnPrice;

  /// No description provided for @reportColumnRange.
  ///
  /// In en, this message translates to:
  /// **'Fair range'**
  String get reportColumnRange;

  /// No description provided for @reportSkippedNote.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{} =1{One company could not be valued and was skipped} other{{count} companies could not be valued and were skipped}} — no share count, no revenue, no positive cash stream, or a bank, insurer or REIT, which these figures cannot value.'**
  String reportSkippedNote(int count);

  /// No description provided for @toggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle light / dark theme'**
  String get toggleTheme;

  /// No description provided for @browseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ticker} other{{count} tickers}} in SEC\'s directory'**
  String browseSubtitle(int count);

  /// No description provided for @sortByName.
  ///
  /// In en, this message translates to:
  /// **'Name (A–Z)'**
  String get sortByName;

  /// No description provided for @sortRevenueGrowth.
  ///
  /// In en, this message translates to:
  /// **'Revenue growth, fastest first'**
  String get sortRevenueGrowth;

  /// No description provided for @sortFreeCashFlowOneYear.
  ///
  /// In en, this message translates to:
  /// **'Free cash flow growth, 1 year'**
  String get sortFreeCashFlowOneYear;

  /// No description provided for @sortUpsideToLowDescending.
  ///
  /// In en, this message translates to:
  /// **'Upside to fair low, largest first'**
  String get sortUpsideToLowDescending;

  /// No description provided for @sortUpsideToLowAscending.
  ///
  /// In en, this message translates to:
  /// **'Upside to fair low, smallest first'**
  String get sortUpsideToLowAscending;

  /// No description provided for @sortUpsideToHighDescending.
  ///
  /// In en, this message translates to:
  /// **'Upside to fair high, largest first'**
  String get sortUpsideToHighDescending;

  /// No description provided for @sortUpsideToHighAscending.
  ///
  /// In en, this message translates to:
  /// **'Upside to fair high, smallest first'**
  String get sortUpsideToHighAscending;

  /// No description provided for @sectorTechnology.
  ///
  /// In en, this message translates to:
  /// **'Tech'**
  String get sectorTechnology;

  /// No description provided for @sectorHealthcare.
  ///
  /// In en, this message translates to:
  /// **'Pharma & health'**
  String get sectorHealthcare;

  /// No description provided for @sectorFinancials.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get sectorFinancials;

  /// No description provided for @sectorRealEstate.
  ///
  /// In en, this message translates to:
  /// **'Real estate'**
  String get sectorRealEstate;

  /// No description provided for @sectorEnergy.
  ///
  /// In en, this message translates to:
  /// **'Energy'**
  String get sectorEnergy;

  /// No description provided for @sectorUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get sectorUtilities;

  /// No description provided for @sectorIndustrials.
  ///
  /// In en, this message translates to:
  /// **'Industrials'**
  String get sectorIndustrials;

  /// No description provided for @sectorAutomotive.
  ///
  /// In en, this message translates to:
  /// **'Automotive'**
  String get sectorAutomotive;

  /// No description provided for @sectorMaterials.
  ///
  /// In en, this message translates to:
  /// **'Materials'**
  String get sectorMaterials;

  /// No description provided for @sectorConsumer.
  ///
  /// In en, this message translates to:
  /// **'Consumer'**
  String get sectorConsumer;

  /// No description provided for @sectorCommunications.
  ///
  /// In en, this message translates to:
  /// **'Media & telecom'**
  String get sectorCommunications;

  /// No description provided for @sectorTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get sectorTransport;

  /// No description provided for @companySizeMega.
  ///
  /// In en, this message translates to:
  /// **'Mega cap'**
  String get companySizeMega;

  /// No description provided for @companySizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large cap'**
  String get companySizeLarge;

  /// No description provided for @companySizeMid.
  ///
  /// In en, this message translates to:
  /// **'Mid cap'**
  String get companySizeMid;

  /// No description provided for @companySizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small cap'**
  String get companySizeSmall;

  /// No description provided for @companySizeMicro.
  ///
  /// In en, this message translates to:
  /// **'Micro cap'**
  String get companySizeMicro;

  /// No description provided for @companySizeRangeFrom.
  ///
  /// In en, this message translates to:
  /// **'{from} or more'**
  String companySizeRangeFrom(String from);

  /// No description provided for @companySizeRangeBetween.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}'**
  String companySizeRangeBetween(String from, String to);

  /// No description provided for @companySizeRangeUpTo.
  ///
  /// In en, this message translates to:
  /// **'{to} or less'**
  String companySizeRangeUpTo(String to);

  /// No description provided for @sectorAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get sectorAll;

  /// No description provided for @sectorNarrowedCount.
  ///
  /// In en, this message translates to:
  /// **'{selected}/{total}'**
  String sectorNarrowedCount(int selected, int total);

  /// No description provided for @sectorIndustriesHeader.
  ///
  /// In en, this message translates to:
  /// **'SEC industries'**
  String get sectorIndustriesHeader;

  /// No description provided for @sectorIndustriesHint.
  ///
  /// In en, this message translates to:
  /// **'Hold ⇧ to pick several'**
  String get sectorIndustriesHint;

  /// No description provided for @sectorApplySelection.
  ///
  /// In en, this message translates to:
  /// **'Apply selection'**
  String get sectorApplySelection;

  /// No description provided for @sectorAllIndustries.
  ///
  /// In en, this message translates to:
  /// **'All industries'**
  String get sectorAllIndustries;

  /// No description provided for @sectorIndustryCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 company} other{{count} companies}}'**
  String sectorIndustryCount(int count);

  /// No description provided for @browseIndustriesFilter.
  ///
  /// In en, this message translates to:
  /// **'{sector}, {count} industries'**
  String browseIndustriesFilter(String sector, int count);

  /// No description provided for @filterYears.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =1{1 year} other{{years} years}}'**
  String filterYears(int years);

  /// No description provided for @cashToDebtLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash > debt'**
  String get cashToDebtLabel;

  /// No description provided for @cashToDebtChip.
  ///
  /// In en, this message translates to:
  /// **'Cash ≥ {ratio} debt'**
  String cashToDebtChip(String ratio);

  /// No description provided for @cashToDebtHint.
  ///
  /// In en, this message translates to:
  /// **'Only companies whose cash covers their borrowings at least this many times over, as of their latest filed year. Companies that owe nothing always pass.'**
  String get cashToDebtHint;

  /// No description provided for @cashToDebtAny.
  ///
  /// In en, this message translates to:
  /// **'Any balance sheet'**
  String get cashToDebtAny;

  /// No description provided for @cashToDebtHeader.
  ///
  /// In en, this message translates to:
  /// **'Cash covers debt at least'**
  String get cashToDebtHeader;

  /// No description provided for @cashToDebtMoreThan.
  ///
  /// In en, this message translates to:
  /// **'More cash than debt'**
  String get cashToDebtMoreThan;

  /// No description provided for @cashToDebtPreset.
  ///
  /// In en, this message translates to:
  /// **'{ratio} debt'**
  String cashToDebtPreset(String ratio);

  /// No description provided for @cashToDebtCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get cashToDebtCustom;

  /// No description provided for @browsePositiveCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash generative'**
  String get browsePositiveCashFlow;

  /// No description provided for @browsePositiveCashFlowHint.
  ///
  /// In en, this message translates to:
  /// **'Only companies that turned more cash from operations than they spent on capital equipment, in every one of their latest filed years.'**
  String get browsePositiveCashFlowHint;

  /// No description provided for @cashFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Any cash flow'**
  String get cashFilterAny;

  /// No description provided for @cashFilterHeader.
  ///
  /// In en, this message translates to:
  /// **'Free cash flow positive'**
  String get cashFilterHeader;

  /// No description provided for @cashFilterLatestYear.
  ///
  /// In en, this message translates to:
  /// **'Latest year'**
  String get cashFilterLatestYear;

  /// No description provided for @cashFilterYearsRunning.
  ///
  /// In en, this message translates to:
  /// **'{years} years running'**
  String cashFilterYearsRunning(int years);

  /// No description provided for @cashFilterChip.
  ///
  /// In en, this message translates to:
  /// **'Cash generative {years} yrs'**
  String cashFilterChip(int years);

  /// No description provided for @revenueFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Revenue growth'**
  String get revenueFilterLabel;

  /// No description provided for @revenueFilterHint.
  ///
  /// In en, this message translates to:
  /// **'Only companies whose revenue grew over the window, ending at their latest filed year. Ranking by revenue growth uses the same window.'**
  String get revenueFilterHint;

  /// No description provided for @revenueFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Any revenue trend'**
  String get revenueFilterAny;

  /// No description provided for @revenueFilterGrowingHeader.
  ///
  /// In en, this message translates to:
  /// **'Growing on average over'**
  String get revenueFilterGrowingHeader;

  /// No description provided for @revenueFilterRisingHeader.
  ///
  /// In en, this message translates to:
  /// **'Up every year for'**
  String get revenueFilterRisingHeader;

  /// No description provided for @revenueFilterGrowingChip.
  ///
  /// In en, this message translates to:
  /// **'Revenue ↑ {years, plural, =1{1 yr} other{{years}-yr avg}}'**
  String revenueFilterGrowingChip(int years);

  /// No description provided for @revenueFilterRisingChip.
  ///
  /// In en, this message translates to:
  /// **'Revenue ↑ {years} yrs running'**
  String revenueFilterRisingChip(int years);

  /// No description provided for @browseFilterPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Filter by symbol or company name'**
  String get browseFilterPlaceholder;

  /// No description provided for @browseMatchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No matches} =1{1 match} other{{count} matches}}'**
  String browseMatchCount(int count);

  /// No description provided for @browseEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No matching symbols'**
  String get browseEmptyTitle;

  /// No description provided for @browseEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing in EDGAR\'s directory matches \"{query}\".'**
  String browseEmptyBody(String query);

  /// No description provided for @frameworkGaugeTooltip.
  ///
  /// In en, this message translates to:
  /// **'{satisfied} of {total} questions passed · {answered} answered'**
  String frameworkGaugeTooltip(int satisfied, int total, int answered);

  /// No description provided for @verdictFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter by valuation'**
  String get verdictFilterLabel;

  /// No description provided for @verdictFilterClear.
  ///
  /// In en, this message translates to:
  /// **'{verdict} · press again to show all'**
  String verdictFilterClear(String verdict);

  /// No description provided for @browseValuingMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{valuing 1 more…} other{valuing {count} more…}}'**
  String browseValuingMore(int count);

  /// No description provided for @verdictFilterNoneTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get verdictFilterNoneTitle;

  /// No description provided for @verdictFilterNoneBody.
  ///
  /// In en, this message translates to:
  /// **'No company in this list matches that valuation at current prices.'**
  String get verdictFilterNoneBody;

  /// No description provided for @backToList.
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get backToList;

  /// No description provided for @idleTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a company'**
  String get idleTitle;

  /// No description provided for @idleBody.
  ///
  /// In en, this message translates to:
  /// **'Ten years of reported financials, a fair-value range and what the price is asking, sourced directly from SEC filings.'**
  String get idleBody;

  /// No description provided for @idleRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get idleRecentTitle;

  /// No description provided for @idleLeadersTitle.
  ///
  /// In en, this message translates to:
  /// **'Largest by market value'**
  String get idleLeadersTitle;

  /// No description provided for @idleSectorLeadersTitle.
  ///
  /// In en, this message translates to:
  /// **'Largest by sector'**
  String get idleSectorLeadersTitle;

  /// No description provided for @idleSizeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No sector has a company of this size with a known price.'**
  String get idleSizeEmpty;

  /// No description provided for @idleLeadersNote.
  ///
  /// In en, this message translates to:
  /// **'Share price × shares outstanding. Prices as of {date}.'**
  String idleLeadersNote(String date);

  /// No description provided for @loadingFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching XBRL company facts for {ticker}…'**
  String loadingFetching(String ticker);

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not build a snapshot'**
  String get errorTitle;

  /// No description provided for @errorUnknownTicker.
  ///
  /// In en, this message translates to:
  /// **'No SEC filer matches the ticker \"{ticker}\".'**
  String errorUnknownTicker(String ticker);

  /// No description provided for @errorNoAnnualData.
  ///
  /// In en, this message translates to:
  /// **'SEC EDGAR holds no annual (10-K) cash-flow figures for {ticker}.'**
  String errorNoAnnualData(String ticker);

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach SEC EDGAR. Check your connection and try again.'**
  String get errorNetwork;

  /// No description provided for @errorDatabaseEmpty.
  ///
  /// In en, this message translates to:
  /// **'No data loaded yet. Download the SEC bulk archive to populate the local database.'**
  String get errorDatabaseEmpty;

  /// No description provided for @errorService.
  ///
  /// In en, this message translates to:
  /// **'SEC EDGAR returned an unexpected response. Try again in a moment.'**
  String get errorService;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @sectionSanityCheck.
  ///
  /// In en, this message translates to:
  /// **'Sanity check'**
  String get sectionSanityCheck;

  /// No description provided for @sectionHighlights.
  ///
  /// In en, this message translates to:
  /// **'FY{year} highlights'**
  String sectionHighlights(String year);

  /// No description provided for @sectionQuarterHistory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One quarter} other{Last {count} quarters}}'**
  String sectionQuarterHistory(int count);

  /// No description provided for @sectionHistory.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{One year} other{{count}-year}} history'**
  String sectionHistory(int count);

  /// No description provided for @checkRevenueGrowth.
  ///
  /// In en, this message translates to:
  /// **'Revenue growing?'**
  String get checkRevenueGrowth;

  /// No description provided for @checkProfitable.
  ///
  /// In en, this message translates to:
  /// **'Profitable?'**
  String get checkProfitable;

  /// No description provided for @checkNetCash.
  ///
  /// In en, this message translates to:
  /// **'More cash than debt?'**
  String get checkNetCash;

  /// No description provided for @verdictYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get verdictYes;

  /// No description provided for @verdictNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get verdictNo;

  /// No description provided for @verdictUnknown.
  ///
  /// In en, this message translates to:
  /// **'n/a'**
  String get verdictUnknown;

  /// No description provided for @detailRevenueGrowing.
  ///
  /// In en, this message translates to:
  /// **'Growing {percent} year over year'**
  String detailRevenueGrowing(String percent);

  /// No description provided for @detailRevenueShrinking.
  ///
  /// In en, this message translates to:
  /// **'Shrinking {percent} year over year'**
  String detailRevenueShrinking(String percent);

  /// No description provided for @detailProfitable.
  ///
  /// In en, this message translates to:
  /// **'Net income of {amount}'**
  String detailProfitable(String amount);

  /// No description provided for @detailUnprofitable.
  ///
  /// In en, this message translates to:
  /// **'Net loss of {amount}'**
  String detailUnprofitable(String amount);

  /// No description provided for @detailNetCash.
  ///
  /// In en, this message translates to:
  /// **'Net cash of {amount}'**
  String detailNetCash(String amount);

  /// No description provided for @detailNetDebt.
  ///
  /// In en, this message translates to:
  /// **'Net debt of {amount}'**
  String detailNetDebt(String amount);

  /// No description provided for @detailNotEnoughHistory.
  ///
  /// In en, this message translates to:
  /// **'Not enough filing history'**
  String get detailNotEnoughHistory;

  /// No description provided for @detailUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not reported in these filings'**
  String get detailUnavailable;

  /// No description provided for @labelFiscalYear.
  ///
  /// In en, this message translates to:
  /// **'FY'**
  String get labelFiscalYear;

  /// No description provided for @labelPeriod.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get labelPeriod;

  /// No description provided for @labelQuarterOfYear.
  ///
  /// In en, this message translates to:
  /// **'Q{quarter} FY{year}'**
  String labelQuarterOfYear(int quarter, int year);

  /// No description provided for @periodAnnual.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get periodAnnual;

  /// No description provided for @periodQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get periodQuarterly;

  /// No description provided for @sortByYear.
  ///
  /// In en, this message translates to:
  /// **'Sort by fiscal year'**
  String get sortByYear;

  /// No description provided for @sortNewestFirst.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get sortNewestFirst;

  /// No description provided for @sortOldestFirst.
  ///
  /// In en, this message translates to:
  /// **'Oldest first'**
  String get sortOldestFirst;

  /// No description provided for @labelRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get labelRevenue;

  /// No description provided for @labelRevenueGrowth.
  ///
  /// In en, this message translates to:
  /// **'Rev YoY'**
  String get labelRevenueGrowth;

  /// No description provided for @labelNetIncome.
  ///
  /// In en, this message translates to:
  /// **'Net income'**
  String get labelNetIncome;

  /// No description provided for @labelFreeCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Free cash flow'**
  String get labelFreeCashFlow;

  /// No description provided for @labelTotalDebt.
  ///
  /// In en, this message translates to:
  /// **'Total debt'**
  String get labelTotalDebt;

  /// No description provided for @labelCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get labelCash;

  /// No description provided for @labelNetDebt.
  ///
  /// In en, this message translates to:
  /// **'Net debt'**
  String get labelNetDebt;

  /// No description provided for @labelCik.
  ///
  /// In en, this message translates to:
  /// **'CIK {cik}'**
  String labelCik(String cik);

  /// No description provided for @labelIndustryAndCik.
  ///
  /// In en, this message translates to:
  /// **'{industry} · CIK {cik}'**
  String labelIndustryAndCik(String industry, String cik);

  /// No description provided for @labelNetDebtPosition.
  ///
  /// In en, this message translates to:
  /// **'Net debt'**
  String get labelNetDebtPosition;

  /// No description provided for @priorNetDebt.
  ///
  /// In en, this message translates to:
  /// **'was net debt of {amount}'**
  String priorNetDebt(String amount);

  /// No description provided for @priorNetCash.
  ///
  /// In en, this message translates to:
  /// **'was net cash of {amount}'**
  String priorNetCash(String amount);

  /// No description provided for @priorNetCashUp.
  ///
  /// In en, this message translates to:
  /// **'up from net cash of {amount}'**
  String priorNetCashUp(String amount);

  /// No description provided for @priorNetCashDown.
  ///
  /// In en, this message translates to:
  /// **'down from net cash of {amount}'**
  String priorNetCashDown(String amount);

  /// No description provided for @priorNetDebtUp.
  ///
  /// In en, this message translates to:
  /// **'up from net debt of {amount}'**
  String priorNetDebtUp(String amount);

  /// No description provided for @priorNetDebtDown.
  ///
  /// In en, this message translates to:
  /// **'down from net debt of {amount}'**
  String priorNetDebtDown(String amount);

  /// No description provided for @labelNetCashPosition.
  ///
  /// In en, this message translates to:
  /// **'Net cash'**
  String get labelNetCashPosition;

  /// No description provided for @hintRevenue.
  ///
  /// In en, this message translates to:
  /// **'Top-line sales reported on the income statement.'**
  String get hintRevenue;

  /// No description provided for @hintNetIncome.
  ///
  /// In en, this message translates to:
  /// **'Bottom-line profit after every cost, tax and one-off.'**
  String get hintNetIncome;

  /// No description provided for @hintFreeCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Operating cash flow minus capital expenditure — the cash the business actually keeps.'**
  String get hintFreeCashFlow;

  /// No description provided for @hintNetDebt.
  ///
  /// In en, this message translates to:
  /// **'The gap between what the company owes and what it holds. The heading says which way round it is — Net cash when it holds more than it owes, Net debt when it owes more — so the amount itself carries no sign. What it holds counts treasuries and commercial paper, which settle a debt as readily as cash does.'**
  String get hintNetDebt;

  /// No description provided for @deltaVersusPriorYear.
  ///
  /// In en, this message translates to:
  /// **'vs FY{year}'**
  String deltaVersusPriorYear(String year);

  /// No description provided for @tabOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get tabOverview;

  /// No description provided for @tabValuation.
  ///
  /// In en, this message translates to:
  /// **'Valuation'**
  String get tabValuation;

  /// No description provided for @tabExpectations.
  ///
  /// In en, this message translates to:
  /// **'Expectations'**
  String get tabExpectations;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'PickStock Settings'**
  String get settingsTitle;

  /// No description provided for @settingsClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get settingsClose;

  /// No description provided for @settingsSecDataTitle.
  ///
  /// In en, this message translates to:
  /// **'SEC data'**
  String get settingsSecDataTitle;

  /// No description provided for @settingsSecDataDescription.
  ///
  /// In en, this message translates to:
  /// **'SEC EDGAR filings stored locally.'**
  String get settingsSecDataDescription;

  /// No description provided for @settingsAutoDownloadLabel.
  ///
  /// In en, this message translates to:
  /// **'Download updates automatically'**
  String get settingsAutoDownloadLabel;

  /// No description provided for @settingsAutoDownloadDescription.
  ///
  /// In en, this message translates to:
  /// **'Download new archives in the background when available (~1.4 GB).'**
  String get settingsAutoDownloadDescription;

  /// No description provided for @settingsAutoApplyLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply updates automatically'**
  String get settingsAutoApplyLabel;

  /// No description provided for @settingsAutoApplyDescription.
  ///
  /// In en, this message translates to:
  /// **'Install downloaded updates immediately without confirmation.'**
  String get settingsAutoApplyDescription;

  /// No description provided for @settingsStatusCurrent.
  ///
  /// In en, this message translates to:
  /// **'Up to date ({date}).'**
  String settingsStatusCurrent(String date);

  /// No description provided for @settingsStatusOffered.
  ///
  /// In en, this message translates to:
  /// **'New archive published on {date}. It has not been downloaded.'**
  String settingsStatusOffered(String date);

  /// No description provided for @settingsStatusDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading update in the background…'**
  String get settingsStatusDownloading;

  /// No description provided for @settingsStatusDownloadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Downloading update in the background: {percent}%.'**
  String settingsStatusDownloadingPercent(int percent);

  /// No description provided for @settingsStatusCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling download…'**
  String get settingsStatusCancelling;

  /// No description provided for @settingsStatusStaged.
  ///
  /// In en, this message translates to:
  /// **'Update downloaded. Ready to load from the app bar.'**
  String get settingsStatusStaged;

  /// No description provided for @settingsStatusLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading update in the background…'**
  String get settingsStatusLoading;

  /// No description provided for @settingsStatusLoadingPercent.
  ///
  /// In en, this message translates to:
  /// **'Loading update in the background: {percent}%.'**
  String settingsStatusLoadingPercent(int percent);

  /// No description provided for @settingsStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Retry from the app bar.'**
  String get settingsStatusFailed;

  /// No description provided for @settingsWebSearchLabel.
  ///
  /// In en, this message translates to:
  /// **'Web search'**
  String get settingsWebSearchLabel;

  /// No description provided for @settingsWebSearchHosted.
  ///
  /// In en, this message translates to:
  /// **'Hosted search, which has a usage limit.'**
  String get settingsWebSearchHosted;

  /// No description provided for @settingsWebSearchNone.
  ///
  /// In en, this message translates to:
  /// **'Not set up: the model cannot read the web.'**
  String get settingsWebSearchNone;

  /// No description provided for @settingsWebSearchSwitchHint.
  ///
  /// In en, this message translates to:
  /// **'Search on this Mac first. Off goes back to the hosted search.'**
  String get settingsWebSearchSwitchHint;

  /// No description provided for @searchSetupLink.
  ///
  /// In en, this message translates to:
  /// **'Set up unlimited search'**
  String get searchSetupLink;

  /// No description provided for @searchSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Unlimited web search'**
  String get searchSetupTitle;

  /// No description provided for @searchSetupIntro.
  ///
  /// In en, this message translates to:
  /// **'The hosted web search has a usage limit. A free search server (SearXNG) running on this Mac has none. It takes a few minutes, once.'**
  String get searchSetupIntro;

  /// No description provided for @searchSetupDockerTitle.
  ///
  /// In en, this message translates to:
  /// **'Install a container app'**
  String get searchSetupDockerTitle;

  /// No description provided for @searchSetupDockerBody.
  ///
  /// In en, this message translates to:
  /// **'The search server runs in a container. Install Docker Desktop or OrbStack, open it, and wait until it says it is running. Skip this if you already have one.'**
  String get searchSetupDockerBody;

  /// No description provided for @searchSetupCommandTitle.
  ///
  /// In en, this message translates to:
  /// **'Start the search server'**
  String get searchSetupCommandTitle;

  /// No description provided for @searchSetupCommandBody.
  ///
  /// In en, this message translates to:
  /// **'Open Terminal (Applications › Utilities), pick your shell, paste this command and press Return. The first run downloads the server, which takes a minute. It restarts on its own with your container app.'**
  String get searchSetupCommandBody;

  /// No description provided for @searchSetupCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy command'**
  String get searchSetupCopy;

  /// No description provided for @searchSetupCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get searchSetupCopied;

  /// No description provided for @searchSetupConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get searchSetupConnectTitle;

  /// No description provided for @searchSetupConnectBody.
  ///
  /// In en, this message translates to:
  /// **'PickStock looks for the server every few seconds and switches to it once found.'**
  String get searchSetupConnectBody;

  /// No description provided for @searchSetupCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get searchSetupCheck;

  /// No description provided for @searchSetupDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get searchSetupDone;

  /// No description provided for @localSearchChecking.
  ///
  /// In en, this message translates to:
  /// **'Looking for the search server…'**
  String get localSearchChecking;

  /// No description provided for @localSearchConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected: searches run on this Mac'**
  String get localSearchConnected;

  /// No description provided for @localSearchNotRunning.
  ///
  /// In en, this message translates to:
  /// **'Not running: start your container app'**
  String get localSearchNotRunning;

  /// No description provided for @localSearchJsonDisabled.
  ///
  /// In en, this message translates to:
  /// **'Found, but JSON is off: run the command again'**
  String get localSearchJsonDisabled;

  /// No description provided for @localSearchNotSearxng.
  ///
  /// In en, this message translates to:
  /// **'Something else answers at this address'**
  String get localSearchNotSearxng;

  /// No description provided for @settingsResearchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get settingsResearchTitle;

  /// No description provided for @settingsResearchDescription.
  ///
  /// In en, this message translates to:
  /// **'Automated analysis using a local language model.'**
  String get settingsResearchDescription;

  /// No description provided for @settingsAutoFetchBusinessLabel.
  ///
  /// In en, this message translates to:
  /// **'Auto-fetch business description'**
  String get settingsAutoFetchBusinessLabel;

  /// No description provided for @settingsAutoFetchBusinessDescription.
  ///
  /// In en, this message translates to:
  /// **'Fetch description when opening a company without one.'**
  String get settingsAutoFetchBusinessDescription;

  /// No description provided for @tabFramework.
  ///
  /// In en, this message translates to:
  /// **'Framework'**
  String get tabFramework;

  /// No description provided for @frameworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Seven questions'**
  String get frameworkTitle;

  /// No description provided for @frameworkIntro.
  ///
  /// In en, this message translates to:
  /// **'A filter that rules a company out fast. Each question is answered from the filings and the web; a single No and you move on, and only seven Yeses earn a place on a watchlist.'**
  String get frameworkIntro;

  /// No description provided for @frameworkRun.
  ///
  /// In en, this message translates to:
  /// **'Run the seven questions'**
  String get frameworkRun;

  /// No description provided for @frameworkRunHint.
  ///
  /// In en, this message translates to:
  /// **'The local model works through all seven in order, from the filings on screen and what it finds on the web — several minutes in all. The job list in the app bar tracks it and brings you back here.'**
  String get frameworkRunHint;

  /// No description provided for @frameworkRunAgain.
  ///
  /// In en, this message translates to:
  /// **'Run all again'**
  String get frameworkRunAgain;

  /// No description provided for @frameworkRunAgainHint.
  ///
  /// In en, this message translates to:
  /// **'Ask all seven again. The answers on file stay readable until the new ones land.'**
  String get frameworkRunAgainHint;

  /// No description provided for @frameworkProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} answered'**
  String frameworkProgress(int done, int total);

  /// No description provided for @frameworkAnswering.
  ///
  /// In en, this message translates to:
  /// **'Answering {question}'**
  String frameworkAnswering(String question);

  /// No description provided for @frameworkWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting its turn behind another question'**
  String get frameworkWaiting;

  /// No description provided for @frameworkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The answers need the local model and a web search key, neither of which is configured. What the filings say is shown under each question all the same.'**
  String get frameworkUnavailable;

  /// No description provided for @frameworkOutcomeNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Not screened yet'**
  String get frameworkOutcomeNotStarted;

  /// No description provided for @frameworkOutcomeNotStartedDetail.
  ///
  /// In en, this message translates to:
  /// **'Seven questions, about a minute each. The figures from the filings below are already in; the answers are not.'**
  String get frameworkOutcomeNotStartedDetail;

  /// No description provided for @frameworkOutcomeIncomplete.
  ///
  /// In en, this message translates to:
  /// **'Not settled yet'**
  String get frameworkOutcomeIncomplete;

  /// No description provided for @frameworkOutcomeIncompleteDetail.
  ///
  /// In en, this message translates to:
  /// **'{yes} Yes, {unclear} unclear and {open} still open — no No so far. Only seven Yeses earn a place on a watchlist.'**
  String frameworkOutcomeIncompleteDetail(int yes, int unclear, int open);

  /// No description provided for @frameworkOutcomeMoveOn.
  ///
  /// In en, this message translates to:
  /// **'Move on'**
  String get frameworkOutcomeMoveOn;

  /// No description provided for @frameworkOutcomeMoveOnDetail.
  ///
  /// In en, this message translates to:
  /// **'Fails on {questions}. One No is enough — no exceptions, and no \"this time it\'s different\".'**
  String frameworkOutcomeMoveOnDetail(String questions);

  /// No description provided for @frameworkOutcomeWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist candidate'**
  String get frameworkOutcomeWatchlist;

  /// No description provided for @frameworkOutcomeWatchlistDetail.
  ///
  /// In en, this message translates to:
  /// **'Seven out of seven. It has earned a place on a watchlist.'**
  String get frameworkOutcomeWatchlistDetail;

  /// No description provided for @listAnd.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get listAnd;

  /// No description provided for @frameworkVerdictYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get frameworkVerdictYes;

  /// No description provided for @frameworkVerdictNo.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get frameworkVerdictNo;

  /// No description provided for @frameworkVerdictUnclear.
  ///
  /// In en, this message translates to:
  /// **'Unclear'**
  String get frameworkVerdictUnclear;

  /// No description provided for @frameworkNotAsked.
  ///
  /// In en, this message translates to:
  /// **'Not asked yet'**
  String get frameworkNotAsked;

  /// No description provided for @frameworkJumpHint.
  ///
  /// In en, this message translates to:
  /// **'Question {number}: {question}'**
  String frameworkJumpHint(int number, String question);

  /// No description provided for @frameworkLookFor.
  ///
  /// In en, this message translates to:
  /// **'Look for'**
  String get frameworkLookFor;

  /// No description provided for @frameworkFromFilings.
  ///
  /// In en, this message translates to:
  /// **'From the filings'**
  String get frameworkFromFilings;

  /// No description provided for @frameworkEvidence.
  ///
  /// In en, this message translates to:
  /// **'Evidence'**
  String get frameworkEvidence;

  /// No description provided for @frameworkFilingsMark.
  ///
  /// In en, this message translates to:
  /// **'Filings'**
  String get frameworkFilingsMark;

  /// No description provided for @frameworkFilingsMarkHint.
  ///
  /// In en, this message translates to:
  /// **'Read from the company\'s own SEC filings rather than from the web.'**
  String get frameworkFilingsMarkHint;

  /// No description provided for @frameworkUnsourcedMark.
  ///
  /// In en, this message translates to:
  /// **'Model\'s reading'**
  String get frameworkUnsourcedMark;

  /// No description provided for @frameworkUnsourcedMarkHint.
  ///
  /// In en, this message translates to:
  /// **'No page was cited for this, and it quotes no figure from the filings: it is the model\'s own reading. Weigh it accordingly.'**
  String get frameworkUnsourcedMarkHint;

  /// No description provided for @frameworkAskOne.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get frameworkAskOne;

  /// No description provided for @frameworkAskOneHint.
  ///
  /// In en, this message translates to:
  /// **'Put just this question to the local model.'**
  String get frameworkAskOneHint;

  /// No description provided for @frameworkFailed.
  ///
  /// In en, this message translates to:
  /// **'Not answered: {reason}'**
  String frameworkFailed(String reason);

  /// No description provided for @frameworkGrowthTitle.
  ///
  /// In en, this message translates to:
  /// **'Is the business growing?'**
  String get frameworkGrowthTitle;

  /// No description provided for @frameworkGrowthLabel.
  ///
  /// In en, this message translates to:
  /// **'Growth'**
  String get frameworkGrowthLabel;

  /// No description provided for @frameworkGrowthLookFor.
  ///
  /// In en, this message translates to:
  /// **'Revenue over the last three to five years, and whether the latest quarters continue the trend. Flat or declining is a No.'**
  String get frameworkGrowthLookFor;

  /// No description provided for @frameworkMoatTitle.
  ///
  /// In en, this message translates to:
  /// **'Can they defend their position?'**
  String get frameworkMoatTitle;

  /// No description provided for @frameworkMoatLabel.
  ///
  /// In en, this message translates to:
  /// **'Moat'**
  String get frameworkMoatLabel;

  /// No description provided for @frameworkMoatLookFor.
  ///
  /// In en, this message translates to:
  /// **'Network effects, brand power, switching costs. Could a competitor with unlimited capital take its customers within two years?'**
  String get frameworkMoatLookFor;

  /// No description provided for @frameworkManagementTitle.
  ///
  /// In en, this message translates to:
  /// **'Is management competent?'**
  String get frameworkManagementTitle;

  /// No description provided for @frameworkManagementLabel.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get frameworkManagementLabel;

  /// No description provided for @frameworkManagementLookFor.
  ///
  /// In en, this message translates to:
  /// **'Capital allocation, insider buying, and whether it delivers on its promises. A CEO who promises the moon and never delivers is a No.'**
  String get frameworkManagementLookFor;

  /// No description provided for @frameworkMarginsTitle.
  ///
  /// In en, this message translates to:
  /// **'Are margins improving or declining?'**
  String get frameworkMarginsTitle;

  /// No description provided for @frameworkMarginsLabel.
  ///
  /// In en, this message translates to:
  /// **'Margins'**
  String get frameworkMarginsLabel;

  /// No description provided for @frameworkMarginsLookFor.
  ///
  /// In en, this message translates to:
  /// **'Gross and operating margin over three or more years. Compressing margins mean more competition or a weakening model.'**
  String get frameworkMarginsLookFor;

  /// No description provided for @frameworkCashTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s the cash situation?'**
  String get frameworkCashTitle;

  /// No description provided for @frameworkCashLabel.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get frameworkCashLabel;

  /// No description provided for @frameworkCashLookFor.
  ///
  /// In en, this message translates to:
  /// **'Operating cash flow, and whether the profit turns into cash. It tells you whether the business is real or accounting.'**
  String get frameworkCashLookFor;

  /// No description provided for @frameworkRiskTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s the risk?'**
  String get frameworkRiskTitle;

  /// No description provided for @frameworkRiskLabel.
  ///
  /// In en, this message translates to:
  /// **'Risk'**
  String get frameworkRiskLabel;

  /// No description provided for @frameworkRiskLookFor.
  ///
  /// In en, this message translates to:
  /// **'Three things that could kill the investment: regulation, competition, the economy, debt. If you cannot name three, you do not understand it well enough.'**
  String get frameworkRiskLookFor;

  /// No description provided for @frameworkTimingTitle.
  ///
  /// In en, this message translates to:
  /// **'Is the timing right?'**
  String get frameworkTimingTitle;

  /// No description provided for @frameworkTimingLabel.
  ///
  /// In en, this message translates to:
  /// **'Timing'**
  String get frameworkTimingLabel;

  /// No description provided for @frameworkTimingLookFor.
  ///
  /// In en, this message translates to:
  /// **'The price today against the fair range the valuation works out from the filings. Even a great company is a poor investment above it.'**
  String get frameworkTimingLookFor;

  /// No description provided for @frameworkLayoutList.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get frameworkLayoutList;

  /// No description provided for @frameworkLayoutListHint.
  ///
  /// In en, this message translates to:
  /// **'Show all seven questions and answers in a vertical list'**
  String get frameworkLayoutListHint;

  /// No description provided for @frameworkLayoutCarousel.
  ///
  /// In en, this message translates to:
  /// **'Carousel view'**
  String get frameworkLayoutCarousel;

  /// No description provided for @frameworkLayoutCarouselHint.
  ///
  /// In en, this message translates to:
  /// **'Scorecard on top with questions in a horizontal carousel'**
  String get frameworkLayoutCarouselHint;

  /// No description provided for @frameworkLayoutVertical.
  ///
  /// In en, this message translates to:
  /// **'Vertical pane view'**
  String get frameworkLayoutVertical;

  /// No description provided for @frameworkLayoutVerticalHint.
  ///
  /// In en, this message translates to:
  /// **'Seven-questions pane on the left with answers on the right'**
  String get frameworkLayoutVerticalHint;

  /// No description provided for @frameworkVerticalExpandedHint.
  ///
  /// In en, this message translates to:
  /// **'Show all seven answers as a list'**
  String get frameworkVerticalExpandedHint;

  /// No description provided for @frameworkVerticalCollapsed.
  ///
  /// In en, this message translates to:
  /// **'Single answer'**
  String get frameworkVerticalCollapsed;

  /// No description provided for @frameworkVerticalCollapsedHint.
  ///
  /// In en, this message translates to:
  /// **'Show only the answer for the selected question'**
  String get frameworkVerticalCollapsedHint;

  /// No description provided for @frameworkPinHeaderHint.
  ///
  /// In en, this message translates to:
  /// **'Keep the seven questions scorecard pinned to the top while scrolling answers'**
  String get frameworkPinHeaderHint;

  /// No description provided for @frameworkUnpinHeaderHint.
  ///
  /// In en, this message translates to:
  /// **'Allow the seven questions scorecard to scroll with answers'**
  String get frameworkUnpinHeaderHint;

  /// No description provided for @evidenceRevenue.
  ///
  /// In en, this message translates to:
  /// **'Revenue'**
  String get evidenceRevenue;

  /// No description provided for @evidenceRevenueGrowthLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest year'**
  String get evidenceRevenueGrowthLatest;

  /// No description provided for @evidenceRevenueGrowthYears.
  ///
  /// In en, this message translates to:
  /// **'A year over {years} years'**
  String evidenceRevenueGrowthYears(int years);

  /// No description provided for @evidenceGrossMargin.
  ///
  /// In en, this message translates to:
  /// **'Gross margin'**
  String get evidenceGrossMargin;

  /// No description provided for @evidenceOperatingMargin.
  ///
  /// In en, this message translates to:
  /// **'Operating margin'**
  String get evidenceOperatingMargin;

  /// No description provided for @evidenceOperatingMarginChange.
  ///
  /// In en, this message translates to:
  /// **'Operating margin over {years} years'**
  String evidenceOperatingMarginChange(int years);

  /// No description provided for @evidenceImpairment.
  ///
  /// In en, this message translates to:
  /// **'Written down this year'**
  String get evidenceImpairment;

  /// No description provided for @evidenceOperatingMarginBeforeImpairment.
  ///
  /// In en, this message translates to:
  /// **'Operating margin before the write-down'**
  String get evidenceOperatingMarginBeforeImpairment;

  /// No description provided for @evidenceGrossMarginMissing.
  ///
  /// In en, this message translates to:
  /// **'Gross profit is not tagged in this company\'s filings; the model reads it from the web.'**
  String get evidenceGrossMarginMissing;

  /// No description provided for @evidenceReturnOnEquity.
  ///
  /// In en, this message translates to:
  /// **'Return on equity'**
  String get evidenceReturnOnEquity;

  /// No description provided for @evidenceShareCountChange.
  ///
  /// In en, this message translates to:
  /// **'Share count over {years} years'**
  String evidenceShareCountChange(int years);

  /// No description provided for @evidenceShareCount.
  ///
  /// In en, this message translates to:
  /// **'Share count'**
  String get evidenceShareCount;

  /// No description provided for @evidenceCapitalReturned.
  ///
  /// In en, this message translates to:
  /// **'Cash returned to owners'**
  String get evidenceCapitalReturned;

  /// No description provided for @evidenceStockPay.
  ///
  /// In en, this message translates to:
  /// **'Paid in shares'**
  String get evidenceStockPay;

  /// No description provided for @evidenceFreeCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Free cash flow'**
  String get evidenceFreeCashFlow;

  /// No description provided for @evidenceCashConversion.
  ///
  /// In en, this message translates to:
  /// **'Operating cash flow to profit'**
  String get evidenceCashConversion;

  /// No description provided for @evidenceNetDebt.
  ///
  /// In en, this message translates to:
  /// **'Net debt'**
  String get evidenceNetDebt;

  /// No description provided for @evidenceNetCash.
  ///
  /// In en, this message translates to:
  /// **'Net cash'**
  String get evidenceNetCash;

  /// No description provided for @evidenceDebtPayback.
  ///
  /// In en, this message translates to:
  /// **'Years of free cash flow to repay'**
  String get evidenceDebtPayback;

  /// No description provided for @evidenceInterestCover.
  ///
  /// In en, this message translates to:
  /// **'Interest cover'**
  String get evidenceInterestCover;

  /// No description provided for @evidencePrice.
  ///
  /// In en, this message translates to:
  /// **'Price today'**
  String get evidencePrice;

  /// No description provided for @evidenceFairRange.
  ///
  /// In en, this message translates to:
  /// **'Fair range from the filings'**
  String get evidenceFairRange;

  /// No description provided for @evidenceToRangeLow.
  ///
  /// In en, this message translates to:
  /// **'To the bottom of the range'**
  String get evidenceToRangeLow;

  /// No description provided for @evidenceNoPrice.
  ///
  /// In en, this message translates to:
  /// **'No price yet. The model looks one up; enter one on the valuation tab to judge it against the filings.'**
  String get evidenceNoPrice;

  /// No description provided for @evidenceNone.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the filings settles this one: it is a question of reading.'**
  String get evidenceNone;

  /// No description provided for @evidenceYearsValue.
  ///
  /// In en, this message translates to:
  /// **'{years} yrs'**
  String evidenceYearsValue(String years);

  /// No description provided for @evidenceTimesValue.
  ///
  /// In en, this message translates to:
  /// **'{times}×'**
  String evidenceTimesValue(String times);

  /// No description provided for @evidencePointsValue.
  ///
  /// In en, this message translates to:
  /// **'{points} pts'**
  String evidencePointsValue(String points);

  /// No description provided for @evidenceChartHint.
  ///
  /// In en, this message translates to:
  /// **'FY{year}: {value}'**
  String evidenceChartHint(int year, String value);

  /// No description provided for @researchFrameworkAction.
  ///
  /// In en, this message translates to:
  /// **'Run the seven questions'**
  String get researchFrameworkAction;

  /// No description provided for @researchFrameworkOneAction.
  ///
  /// In en, this message translates to:
  /// **'Ask again: {question}'**
  String researchFrameworkOneAction(String question);

  /// No description provided for @researchStatusStep.
  ///
  /// In en, this message translates to:
  /// **'Answering {done} of {total}…'**
  String researchStatusStep(int done, int total);

  /// No description provided for @sectionValuation.
  ///
  /// In en, this message translates to:
  /// **'Fair value'**
  String get sectionValuation;

  /// No description provided for @hintSharePrice.
  ///
  /// In en, this message translates to:
  /// **'The price one share trades at. Quoted from Finnhub where a key is configured. Click the price to type your own.'**
  String get hintSharePrice;

  /// No description provided for @placeholderSharePrice.
  ///
  /// In en, this message translates to:
  /// **'0.00'**
  String get placeholderSharePrice;

  /// No description provided for @valuationIdle.
  ///
  /// In en, this message translates to:
  /// **'Enter the current share price to see how it compares with what the filings say the business earns.'**
  String get valuationIdle;

  /// No description provided for @footnotePriceSource.
  ///
  /// In en, this message translates to:
  /// **'Prices come from Finnhub and are cached until they go stale; typing over one replaces it. Everything else is from the filings.'**
  String get footnotePriceSource;

  /// No description provided for @valuationNoShareCount.
  ///
  /// In en, this message translates to:
  /// **'No share count is on file for this company, so its value cannot be split per share.'**
  String get valuationNoShareCount;

  /// No description provided for @valuationDepositaryShare.
  ///
  /// In en, this message translates to:
  /// **'The share price is for an American depositary share, which stands for several of the shares its filings count. The ratio is not on file, so its market value and fair value are unknown.'**
  String get valuationDepositaryShare;

  /// No description provided for @quoteLive.
  ///
  /// In en, this message translates to:
  /// **'Live · {time}'**
  String quoteLive(String time);

  /// No description provided for @quoteStale.
  ///
  /// In en, this message translates to:
  /// **'Last quote · {time}'**
  String quoteStale(String time);

  /// No description provided for @quoteEntered.
  ///
  /// In en, this message translates to:
  /// **'Your price'**
  String get quoteEntered;

  /// No description provided for @quoteFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching the price…'**
  String get quoteFetching;

  /// No description provided for @quoteRefresh.
  ///
  /// In en, this message translates to:
  /// **'Fetch the current price'**
  String get quoteRefresh;

  /// No description provided for @quoteNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'No quote service is configured, so the price is yours to enter.'**
  String get quoteNotConfigured;

  /// No description provided for @quoteNoCoverage.
  ///
  /// In en, this message translates to:
  /// **'No quote for this symbol — enter a price to value it.'**
  String get quoteNoCoverage;

  /// No description provided for @quoteRateLimited.
  ///
  /// In en, this message translates to:
  /// **'The minute\'s quote allowance is spent. Try again shortly.'**
  String get quoteRateLimited;

  /// No description provided for @quoteNetwork.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the quote service.'**
  String get quoteNetwork;

  /// No description provided for @quoteJobRunning.
  ///
  /// In en, this message translates to:
  /// **'A report is using the quote allowance. This price will refresh when it finishes.'**
  String get quoteJobRunning;

  /// No description provided for @quoteTimedOut.
  ///
  /// In en, this message translates to:
  /// **'The quote service did not answer in time.'**
  String get quoteTimedOut;

  /// No description provided for @quoteService.
  ///
  /// In en, this message translates to:
  /// **'The quote service refused the request.'**
  String get quoteService;

  /// No description provided for @verdictUndervalued.
  ///
  /// In en, this message translates to:
  /// **'Undervalued'**
  String get verdictUndervalued;

  /// No description provided for @verdictFairlyValued.
  ///
  /// In en, this message translates to:
  /// **'Fairly valued'**
  String get verdictFairlyValued;

  /// No description provided for @verdictOvervalued.
  ///
  /// In en, this message translates to:
  /// **'Overvalued'**
  String get verdictOvervalued;

  /// No description provided for @verdictNotValuable.
  ///
  /// In en, this message translates to:
  /// **'Cannot be valued'**
  String get verdictNotValuable;

  /// No description provided for @verdictNotCovered.
  ///
  /// In en, this message translates to:
  /// **'Not covered'**
  String get verdictNotCovered;

  /// No description provided for @detailUndervalued.
  ///
  /// In en, this message translates to:
  /// **'The price is more than a third below what these earnings are worth — the margin the shares have to clear before they are called cheap.'**
  String get detailUndervalued;

  /// No description provided for @detailFairlyValued.
  ///
  /// In en, this message translates to:
  /// **'The price sits inside the range these earnings support.'**
  String get detailFairlyValued;

  /// No description provided for @detailOvervalued.
  ///
  /// In en, this message translates to:
  /// **'The price is above the range these earnings support.'**
  String get detailOvervalued;

  /// No description provided for @detailNotValuable.
  ///
  /// In en, this message translates to:
  /// **'The company reports neither a profit nor free cash flow, so there is nothing to strike a multiple against.'**
  String get detailNotValuable;

  /// No description provided for @detailNotCovered.
  ///
  /// In en, this message translates to:
  /// **'A bank, insurer, lender or REIT. Its borrowing is its raw material and its cash flow swings with its balance sheet, so neither says what it earns — PickStock does not value it.'**
  String get detailNotCovered;

  /// No description provided for @labelRangeLow.
  ///
  /// In en, this message translates to:
  /// **'Range low'**
  String get labelRangeLow;

  /// No description provided for @labelRangeHigh.
  ///
  /// In en, this message translates to:
  /// **'Range high'**
  String get labelRangeHigh;

  /// No description provided for @labelPriceToday.
  ///
  /// In en, this message translates to:
  /// **'Price today'**
  String get labelPriceToday;

  /// No description provided for @priceEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the share price'**
  String get priceEditorTitle;

  /// No description provided for @priceEditorHint.
  ///
  /// In en, this message translates to:
  /// **'Replaces the quoted price until the next refresh.'**
  String get priceEditorHint;

  /// No description provided for @priceEnter.
  ///
  /// In en, this message translates to:
  /// **'Set a price'**
  String get priceEnter;

  /// No description provided for @labelMarketCap.
  ///
  /// In en, this message translates to:
  /// **'Market value'**
  String get labelMarketCap;

  /// No description provided for @labelEnterpriseValue.
  ///
  /// In en, this message translates to:
  /// **'Enterprise value'**
  String get labelEnterpriseValue;

  /// No description provided for @labelEarningsPerShare.
  ///
  /// In en, this message translates to:
  /// **'Earnings per share'**
  String get labelEarningsPerShare;

  /// No description provided for @valuationBasisLine.
  ///
  /// In en, this message translates to:
  /// **'{low}× to {high}× {basis} of {amount} — {years, plural, =1{the latest year} other{typical of the last {years} years}} — over {shares} shares'**
  String valuationBasisLine(
    String low,
    String high,
    String basis,
    String amount,
    int years,
    String shares,
  );

  /// No description provided for @valuationGrowthPremium.
  ///
  /// In en, this message translates to:
  /// **'{flat} years at {discount}, {premium} more for growing {growth} a year'**
  String valuationGrowthPremium(
    String flat,
    String discount,
    String premium,
    String growth,
  );

  /// No description provided for @valuationNoGrowthPremium.
  ///
  /// In en, this message translates to:
  /// **'{flat} years at {discount}, with nothing added for growth'**
  String valuationNoGrowthPremium(String flat, String discount);

  /// No description provided for @valuationGrowthDiscount.
  ///
  /// In en, this message translates to:
  /// **'{flat} years at {discount}, {fewer} fewer for shrinking {decline} a year per share'**
  String valuationGrowthDiscount(
    String flat,
    String discount,
    String fewer,
    String decline,
  );

  /// No description provided for @valuationMarginLine.
  ///
  /// In en, this message translates to:
  /// **'Net cash added, debt beyond three years of cash taken off; the low end then cut by {margin} as a margin for error'**
  String valuationMarginLine(String margin);

  /// No description provided for @basisFreeCashFlow.
  ///
  /// In en, this message translates to:
  /// **'free cash flow'**
  String get basisFreeCashFlow;

  /// No description provided for @basisEarnings.
  ///
  /// In en, this message translates to:
  /// **'net income'**
  String get basisEarnings;

  /// No description provided for @sectionExpectations.
  ///
  /// In en, this message translates to:
  /// **'What the price is asking'**
  String get sectionExpectations;

  /// No description provided for @expectationRequired.
  ///
  /// In en, this message translates to:
  /// **'Growth the price requires'**
  String get expectationRequired;

  /// No description provided for @expectationDelivered.
  ///
  /// In en, this message translates to:
  /// **'Growth delivered over {years} years'**
  String expectationDelivered(int years);

  /// No description provided for @expectationPerYear.
  ///
  /// In en, this message translates to:
  /// **'{percent} a year'**
  String expectationPerYear(String percent);

  /// No description provided for @expectationBasis.
  ///
  /// In en, this message translates to:
  /// **'Discounting {amount} a year — this company\'s median free cash flow margin of {margin}, after stock pay, on its latest revenue — over ten years, fading to 2.5%.'**
  String expectationBasis(String amount, String margin);

  /// No description provided for @expectationBasisStake.
  ///
  /// In en, this message translates to:
  /// **'Discounting {amount} a year — this company\'s median free cash flow margin of {margin}, after stock pay, on its latest revenue, brought down to the {share} of the business the listed shares own — over ten years, fading to 2.5%.'**
  String expectationBasisStake(String amount, String margin, String share);

  /// No description provided for @expectationNormalised.
  ///
  /// In en, this message translates to:
  /// **'Its latest reported free cash flow was {reported}, {gap} against that, so the year as filed is not used on its own.'**
  String expectationNormalised(String reported, String gap);

  /// No description provided for @expectationSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Required growth by the return a buyer wants'**
  String get expectationSensitivity;

  /// No description provided for @expectationWorth.
  ///
  /// In en, this message translates to:
  /// **'Worth a share if it repeats its record'**
  String get expectationWorth;

  /// No description provided for @expectationRate.
  ///
  /// In en, this message translates to:
  /// **'{percent} return'**
  String expectationRate(String percent);

  /// No description provided for @verdictBelowRecord.
  ///
  /// In en, this message translates to:
  /// **'Asking less than it has delivered'**
  String get verdictBelowRecord;

  /// No description provided for @verdictInLineWithRecord.
  ///
  /// In en, this message translates to:
  /// **'Asking about what it has delivered'**
  String get verdictInLineWithRecord;

  /// No description provided for @verdictBeyondRecord.
  ///
  /// In en, this message translates to:
  /// **'Asking more than it has ever delivered'**
  String get verdictBeyondRecord;

  /// No description provided for @verdictExpectationUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not enough history to judge the price'**
  String get verdictExpectationUnknown;

  /// No description provided for @detailBelowRecord.
  ///
  /// In en, this message translates to:
  /// **'Even a buyer wanting an 11% return needs less growth than this company has managed. Either the market doubts the record repeats, or it has not noticed it.'**
  String get detailBelowRecord;

  /// No description provided for @detailInLineWithRecord.
  ///
  /// In en, this message translates to:
  /// **'The growth the price requires sits inside what the company has actually produced, so the price is a reasonable reading of the record rather than a bet against it.'**
  String get detailInLineWithRecord;

  /// No description provided for @detailBeyondRecord.
  ///
  /// In en, this message translates to:
  /// **'Even a buyer content with a 7% return needs more growth than this company has ever produced. That does not make the price wrong, but it does mean the case for it is not in the filings.'**
  String get detailBeyondRecord;

  /// No description provided for @detailExpectationUnknown.
  ///
  /// In en, this message translates to:
  /// **'Too few years on file, or no positive cash flow to discount.'**
  String get detailExpectationUnknown;

  /// No description provided for @footnoteExpectations.
  ///
  /// In en, this message translates to:
  /// **'A discounted cash flow run backwards: the price is taken as given and the growth it implies is solved for, so the guess belongs to the market rather than to PickStock. The figure moves a long way with the return a buyer wants, which is why the whole band is shown.'**
  String get footnoteExpectations;

  /// No description provided for @watchlistAll.
  ///
  /// In en, this message translates to:
  /// **'All companies'**
  String get watchlistAll;

  /// No description provided for @watchlistFilterLabel.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get watchlistFilterLabel;

  /// No description provided for @watchlistCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{empty} =1{1 company} other{{count} companies}}'**
  String watchlistCount(int count);

  /// No description provided for @watchlistNew.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get watchlistNew;

  /// No description provided for @watchlistEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit list'**
  String get watchlistEdit;

  /// No description provided for @watchlistDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete list'**
  String get watchlistDelete;

  /// No description provided for @watchlistDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”? The companies in it are not affected.'**
  String watchlistDeleteConfirm(String name);

  /// No description provided for @watchlistNamePlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Semiconductors, Dividend payers…'**
  String get watchlistNamePlaceholder;

  /// No description provided for @watchlistNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get watchlistNameLabel;

  /// No description provided for @watchlistColourLabel.
  ///
  /// In en, this message translates to:
  /// **'Colour'**
  String get watchlistColourLabel;

  /// No description provided for @watchlistSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get watchlistSave;

  /// No description provided for @watchlistCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get watchlistCancel;

  /// No description provided for @watchlistCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get watchlistCreate;

  /// No description provided for @watchlistNoMatchesTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing in this list'**
  String get watchlistNoMatchesTitle;

  /// No description provided for @watchlistNoMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Open a company and add it to “{name}”.'**
  String watchlistNoMatchesBody(String name);

  /// No description provided for @watchlistStarAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to favourites'**
  String get watchlistStarAdd;

  /// No description provided for @watchlistStarRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get watchlistStarRemove;

  /// No description provided for @watchlistAddTo.
  ///
  /// In en, this message translates to:
  /// **'Add to a list'**
  String get watchlistAddTo;

  /// No description provided for @watchlistInLists.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{In 1 list} other{In {count} lists}}'**
  String watchlistInLists(int count);

  /// No description provided for @watchlistNotInAny.
  ///
  /// In en, this message translates to:
  /// **'Not in any list'**
  String get watchlistNotInAny;

  /// No description provided for @napkinTitle.
  ///
  /// In en, this message translates to:
  /// **'How this was worked out'**
  String get napkinTitle;

  /// No description provided for @napkinSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The whole calculation, in the order it happens.'**
  String get napkinSubtitle;

  /// No description provided for @napkinStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Buying the whole company'**
  String get napkinStep1Title;

  /// No description provided for @napkinStep1Body.
  ///
  /// In en, this message translates to:
  /// **'A share costs {price}. There are {shares} of them, so buying every share costs {marketCap}. That is what the market says the company is worth.'**
  String napkinStep1Body(String price, String shares, String marketCap);

  /// No description provided for @napkinStep2Title.
  ///
  /// In en, this message translates to:
  /// **'What you get for it'**
  String get napkinStep2Title;

  /// No description provided for @napkinStep2Body.
  ///
  /// In en, this message translates to:
  /// **'In its latest year the company took in {revenue} and, after every bill including new equipment and the shares it paid its staff with, kept {freeCashFlow}. That is one year\'s spare cash — what it earns annually, not a pile it has saved up.'**
  String napkinStep2Body(String revenue, String freeCashFlow);

  /// No description provided for @napkinStep2BodyTypical.
  ///
  /// In en, this message translates to:
  /// **'In a typical year the company takes in {revenue} and, after every bill including new equipment and the shares it pays its staff with, keeps {freeCashFlow}. Typical means its middle year of the last {years} on that measure, applied to what it sells today — so one unusual year, a tax bill or a building spree, cannot set the price. It earns this annually; it is not a pile it has saved up.'**
  String napkinStep2BodyTypical(String revenue, String freeCashFlow, int years);

  /// No description provided for @napkinStep3TitleDebt.
  ///
  /// In en, this message translates to:
  /// **'It owes money, and that is already counted'**
  String get napkinStep3TitleDebt;

  /// No description provided for @napkinStep3TitleCash.
  ///
  /// In en, this message translates to:
  /// **'It holds spare cash'**
  String get napkinStep3TitleCash;

  /// No description provided for @napkinStep3BodyDebt.
  ///
  /// In en, this message translates to:
  /// **'The company owes {netDebt} more than it holds. Its lenders are paid before the owners are, and that interest already came out of the {freeCashFlow} above — so the cash figure is what is left for you after the debt has taken its cut.'**
  String napkinStep3BodyDebt(String netDebt, String freeCashFlow);

  /// No description provided for @napkinStep3BodyCash.
  ///
  /// In en, this message translates to:
  /// **'The company holds {netCash} more than it owes, so nothing is being siphoned off to lenders. The whole {freeCashFlow} above belongs to the owners — and so does the {netCash}, which is added to what the company is worth below.'**
  String napkinStep3BodyCash(String netCash, String freeCashFlow);

  /// No description provided for @napkinStep3TitleExcess.
  ///
  /// In en, this message translates to:
  /// **'It owes more than it can carry'**
  String get napkinStep3TitleExcess;

  /// No description provided for @napkinStep3BodyExcess.
  ///
  /// In en, this message translates to:
  /// **'The company owes {netDebt} more than it holds — {years} years of the {freeCashFlow} it keeps. Its lenders are paid first and that interest already came out of the cash above, so up to {carried} years\' worth is debt a business simply carries. The {excess} beyond that is the lenders\' claim on the business itself, and comes off what it is worth below.'**
  String napkinStep3BodyExcess(
    String netDebt,
    String years,
    String freeCashFlow,
    String carried,
    String excess,
  );

  /// No description provided for @napkinStep3TitleUnknown.
  ///
  /// In en, this message translates to:
  /// **'What it owes is not on file'**
  String get napkinStep3TitleUnknown;

  /// No description provided for @napkinStep3BodyUnknown.
  ///
  /// In en, this message translates to:
  /// **'The filings carry no usable figure for its cash and debt, so nothing is added for cash or taken off for debt below. Any interest it pays already came out of the {freeCashFlow} above, but debt beyond what that cash can carry would go unseen — check the balance sheet before trusting the range.'**
  String napkinStep3BodyUnknown(String freeCashFlow);

  /// No description provided for @napkinStep4Title.
  ///
  /// In en, this message translates to:
  /// **'How many years of cash is that?'**
  String get napkinStep4Title;

  /// No description provided for @napkinStep4Body.
  ///
  /// In en, this message translates to:
  /// **'{marketCap} to buy every share, ÷ {freeCashFlow} earned each year = {years} years to get your money back, if the company never grows. The same question as asking how many years\' rent a flat costs.'**
  String napkinStep4Body(String marketCap, String freeCashFlow, String years);

  /// No description provided for @napkinStep5Title.
  ///
  /// In en, this message translates to:
  /// **'How many years is fair?'**
  String get napkinStep5Title;

  /// No description provided for @napkinStep5BodyFlat.
  ///
  /// In en, this message translates to:
  /// **'Wanting {discount} a year back, a business going nowhere is worth about {flat} years of its cash — that is simply what those years add up to once each one is discounted. This one is not growing, so it gets no more than that.'**
  String napkinStep5BodyFlat(String discount, String flat);

  /// No description provided for @napkinStep5BodyGrowing.
  ///
  /// In en, this message translates to:
  /// **'Wanting {discount} a year back, a business going nowhere is worth about {flat} years of its cash. This one grew {growth} per share in its middle year of the last {years} — the median, so one exceptional year cannot set the price, and per share, so revenue bought with newly printed shares does not count. Next year\'s cash should be bigger than this year\'s, so it is worth more: {low} to {high} years, the range being what a point either side of {discount} does to the answer.'**
  String napkinStep5BodyGrowing(
    String discount,
    String flat,
    String growth,
    String years,
    String low,
    String high,
  );

  /// No description provided for @napkinStep5BodyShrinking.
  ///
  /// In en, this message translates to:
  /// **'Wanting {discount} a year back, a business going nowhere is worth about {flat} years of its cash. This one shrank {decline} per share in its middle year of the last {years}, so next year\'s cash is expected to be smaller than this year\'s and it is worth less: {low} to {high} years, the range being what a point either side of {discount} does to the answer.'**
  String napkinStep5BodyShrinking(
    String discount,
    String flat,
    String decline,
    String years,
    String low,
    String high,
  );

  /// No description provided for @napkinStep6Title.
  ///
  /// In en, this message translates to:
  /// **'So what is the company worth?'**
  String get napkinStep6Title;

  /// No description provided for @napkinStep6Body.
  ///
  /// In en, this message translates to:
  /// **'{low} to {high} years of {basis} is {valueLow} to {valueHigh}.'**
  String napkinStep6Body(
    String low,
    String high,
    String basis,
    String valueLow,
    String valueHigh,
  );

  /// No description provided for @napkinStep6PlusCash.
  ///
  /// In en, this message translates to:
  /// **'Add the {netCash} it holds: {equityLow} to {equityHigh} for the whole company.'**
  String napkinStep6PlusCash(
    String netCash,
    String equityLow,
    String equityHigh,
  );

  /// No description provided for @napkinStep6LessDebt.
  ///
  /// In en, this message translates to:
  /// **'Take off the {excess} of debt beyond what it can carry: {equityLow} to {equityHigh} for the whole company.'**
  String napkinStep6LessDebt(
    String excess,
    String equityLow,
    String equityHigh,
  );

  /// No description provided for @napkinStep6AsIs.
  ///
  /// In en, this message translates to:
  /// **'That is what the whole company is worth.'**
  String get napkinStep6AsIs;

  /// No description provided for @napkinStep7Title.
  ///
  /// In en, this message translates to:
  /// **'So what is a share worth?'**
  String get napkinStep7Title;

  /// No description provided for @napkinStep7Body.
  ///
  /// In en, this message translates to:
  /// **'Divide by {shares} shares: {lowBefore} to {rangeHigh}. The bottom is then cut by {margin}, to {rangeLow}, in case any figure above is wrong — the stream, the growth, the return or the share count — and a price has to clear that before the shares are called cheap.'**
  String napkinStep7Body(
    String shares,
    String lowBefore,
    String rangeHigh,
    String margin,
    String rangeLow,
  );

  /// No description provided for @napkinStep8Title.
  ///
  /// In en, this message translates to:
  /// **'And the answer'**
  String get napkinStep8Title;

  /// No description provided for @napkinStep8BodyUnder.
  ///
  /// In en, this message translates to:
  /// **'You are paying {price}, below the {rangeLow}–{rangeHigh} the earnings support, margin and all. That is the cheap side.'**
  String napkinStep8BodyUnder(String price, String rangeLow, String rangeHigh);

  /// No description provided for @napkinStep8BodyFair.
  ///
  /// In en, this message translates to:
  /// **'You are paying {price}, inside the {rangeLow}–{rangeHigh} the earnings support. That is a normal price.'**
  String napkinStep8BodyFair(String price, String rangeLow, String rangeHigh);

  /// No description provided for @napkinStep8BodyOver.
  ///
  /// In en, this message translates to:
  /// **'You are paying {price}, above the {rangeLow}–{rangeHigh} the earnings support. You are paying for growth that has not happened yet.'**
  String napkinStep8BodyOver(String price, String rangeLow, String rangeHigh);

  /// No description provided for @targetsTitle.
  ///
  /// In en, this message translates to:
  /// **'What a share is worth if the record repeats'**
  String get targetsTitle;

  /// No description provided for @targetsBear.
  ///
  /// In en, this message translates to:
  /// **'Bear'**
  String get targetsBear;

  /// No description provided for @targetsNeutral.
  ///
  /// In en, this message translates to:
  /// **'Neutral'**
  String get targetsNeutral;

  /// No description provided for @targetsBull.
  ///
  /// In en, this message translates to:
  /// **'Bull'**
  String get targetsBull;

  /// No description provided for @targetsGrowthAssumed.
  ///
  /// In en, this message translates to:
  /// **'{growth} a year assumed'**
  String targetsGrowthAssumed(String growth);

  /// No description provided for @targetsHowTitle.
  ///
  /// In en, this message translates to:
  /// **'How these are worked out'**
  String get targetsHowTitle;

  /// No description provided for @targetsHowStep1Title.
  ///
  /// In en, this message translates to:
  /// **'A year of cash to start from'**
  String get targetsHowStep1Title;

  /// No description provided for @targetsHowStep1Sales.
  ///
  /// In en, this message translates to:
  /// **'In its latest fiscal year it sold {revenue}.'**
  String targetsHowStep1Sales(String revenue);

  /// No description provided for @targetsHowStep1SalesQuarter.
  ///
  /// In en, this message translates to:
  /// **'In the twelve months to {date} it sold {revenue}.'**
  String targetsHowStep1SalesQuarter(String date, String revenue);

  /// No description provided for @targetsHowStep1Margin.
  ///
  /// In en, this message translates to:
  /// **'Over the years on file it has turned {margin} of what it sells into spare cash after paying its staff in shares, so the sum starts from {flow} — its own typical conversion, not one unusual year.'**
  String targetsHowStep1Margin(String margin, String flow);

  /// No description provided for @targetsHowStep1MarginStake.
  ///
  /// In en, this message translates to:
  /// **'Over the years on file it has turned {margin} of what it sells into spare cash after paying its staff in shares, or {groupFlow} a year — its own typical conversion, not one unusual year. Only {share} of the business belongs to the listed shares, so the sum starts from their {flow} of it.'**
  String targetsHowStep1MarginStake(
    String margin,
    String groupFlow,
    String share,
    String flow,
  );

  /// No description provided for @targetsHowStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Three rates it has actually managed'**
  String get targetsHowStep2Title;

  /// No description provided for @targetsHowStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Its revenue grew {rates} in the {years} years on file. Its worst year gives the bear case at {bear}, its middle year the neutral at {neutral}, and its best year the bull at {bull}. Nothing here is forecast — these are years it has already had.'**
  String targetsHowStep2Body(
    String rates,
    String years,
    String bear,
    String neutral,
    String bull,
  );

  /// No description provided for @targetsHowStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Ten years of it, then the long run'**
  String get targetsHowStep3Title;

  /// No description provided for @targetsHowStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Each rate is grown out for ten years, fading to {terminal} a year by the end — nothing outgrows the economy for ever. Every year\'s cash is then discounted at {discount}, because money you get later is worth less than money you have now: a dollar arriving in ten years counts as {tenYear} today. The years after that are valued as one lump on the same terms.'**
  String targetsHowStep3Body(String terminal, String discount, String tenYear);

  /// No description provided for @targetsHowStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Split across the shares'**
  String get targetsHowStep4Title;

  /// No description provided for @targetsHowStep4Body.
  ///
  /// In en, this message translates to:
  /// **'That total, divided by {shares} shares, is what one share is worth under each reading: {bear} bear, {neutral} neutral, {bull} bull.'**
  String targetsHowStep4Body(
    String shares,
    String bear,
    String neutral,
    String bull,
  );

  /// No description provided for @targetsRateAssumed.
  ///
  /// In en, this message translates to:
  /// **'Discounted at {rate}, the same for every company'**
  String targetsRateAssumed(String rate);

  /// No description provided for @targetsRateWhat.
  ///
  /// In en, this message translates to:
  /// **'What a buyer should want back each year for holding this share rather than a government bond.'**
  String get targetsRateWhat;

  /// No description provided for @targetsRateAssumedWhy.
  ///
  /// In en, this message translates to:
  /// **'The same for every company, on purpose. A return built from the share\'s own beta measures how its price has swung, not what the business is worth: the betas on file ran from 0.08 to 6.75 and decided the verdict more than the company did. Nine per cent is roughly what equities have returned over long stretches, and the band below shows what other returns would ask.'**
  String get targetsRateAssumedWhy;

  /// No description provided for @napkinCaveatTitle.
  ///
  /// In en, this message translates to:
  /// **'Worth knowing'**
  String get napkinCaveatTitle;

  /// No description provided for @napkinCaveatBuilding.
  ///
  /// In en, this message translates to:
  /// **'It spent {ratio}× more on equipment than wore out, so last year\'s leftover cash on its own would understate what the business normally makes. The typical-year figure above allows for it.'**
  String napkinCaveatBuilding(String ratio);

  /// No description provided for @napkinCaveatBuildingEarnings.
  ///
  /// In en, this message translates to:
  /// **'It spent {ratio}× more on equipment than wore out. That spending is much of why it keeps no spare cash, and profit only charges the part that wore out, so the profit above is a stream the spending has not yet had to pay for.'**
  String napkinCaveatBuildingEarnings(String ratio);

  /// No description provided for @napkinCaveatMargin.
  ///
  /// In en, this message translates to:
  /// **'Its profit margin is {points} points below its own ten-year normal, so the sales growth above is being won at a lower profit.'**
  String napkinCaveatMargin(String points);

  /// No description provided for @napkinCaveatGrowthCapped.
  ///
  /// In en, this message translates to:
  /// **'Its middle year grew {actual} per share, but no business compounds like that for a decade, so only {credited} a year is paid for.'**
  String napkinCaveatGrowthCapped(String actual, String credited);

  /// No description provided for @filingsGrowing.
  ///
  /// In en, this message translates to:
  /// **'Revenue grew {rate} a year over the last three years, and the latest year kept rising.'**
  String filingsGrowing(String rate);

  /// No description provided for @filingsNotGrowing.
  ///
  /// In en, this message translates to:
  /// **'Revenue grew {rate} a year over the last three years: flat or shrinking once inflation is taken off.'**
  String filingsNotGrowing(String rate);

  /// No description provided for @filingsReversing.
  ///
  /// In en, this message translates to:
  /// **'Revenue grew only {rate} a year over three years, and the latest year fell {latest}.'**
  String filingsReversing(String rate, String latest);

  /// No description provided for @filingsDipInRise.
  ///
  /// In en, this message translates to:
  /// **'Revenue grew {rate} a year over three years but fell {latest} in the latest: a dip or a turn, which the filings cannot say.'**
  String filingsDipInRise(String rate, String latest);

  /// No description provided for @filingsMarginsHolding.
  ///
  /// In en, this message translates to:
  /// **'Margins moved {points} points over three years: holding or rising.'**
  String filingsMarginsHolding(String points);

  /// No description provided for @filingsMarginsFalling.
  ///
  /// In en, this message translates to:
  /// **'Margins fell {points} points over three years.'**
  String filingsMarginsFalling(String points);

  /// No description provided for @filingsMarginsSlipping.
  ///
  /// In en, this message translates to:
  /// **'Margins slipped {points} points over three years: not yet a fall, no longer holding.'**
  String filingsMarginsSlipping(String points);

  /// No description provided for @filingsCashBacked.
  ///
  /// In en, this message translates to:
  /// **'Cash from operations was {ratio}× profit over three years, positive every year, with cash to spare after investment.'**
  String filingsCashBacked(String ratio);

  /// No description provided for @filingsCashPositive.
  ///
  /// In en, this message translates to:
  /// **'Cash from operations was positive every year for three years, with cash to spare after investment, though the company reports no profit.'**
  String get filingsCashPositive;

  /// No description provided for @filingsCashBurning.
  ///
  /// In en, this message translates to:
  /// **'It spent more cash than it made over the last three years.'**
  String get filingsCashBurning;

  /// No description provided for @filingsProfitNotCash.
  ///
  /// In en, this message translates to:
  /// **'Cash from operations was only {ratio}× profit over three years: the profit is not arriving as cash.'**
  String filingsProfitNotCash(String ratio);

  /// No description provided for @filingsCashUneven.
  ///
  /// In en, this message translates to:
  /// **'Cash from operations was positive overall but not every year, or short of profit: too uneven to settle.'**
  String get filingsCashUneven;

  /// No description provided for @filingsDebtBeyondCash.
  ///
  /// In en, this message translates to:
  /// **'Its net debt would take {years} years of typical spare cash to clear, and is {multiple}× its operating profit before depreciation: more than the business can carry.'**
  String filingsDebtBeyondCash(String years, String multiple);

  /// No description provided for @filingsDebtWithoutEarnings.
  ///
  /// In en, this message translates to:
  /// **'It owes more than it holds, with neither operating profit nor spare cash to pay it from.'**
  String get filingsDebtWithoutEarnings;

  /// No description provided for @filingsInterestUncovered.
  ///
  /// In en, this message translates to:
  /// **'Operating profit covers its interest only {cover}×, and there is no spare cash to make up the rest.'**
  String filingsInterestUncovered(String cover);

  /// No description provided for @filingsBelowRange.
  ///
  /// In en, this message translates to:
  /// **'At {price} it is below the {low} to {high} the filings support.'**
  String filingsBelowRange(String price, String low, String high);

  /// No description provided for @filingsAboveRange.
  ///
  /// In en, this message translates to:
  /// **'At {price} it is above the {low} to {high} the filings support.'**
  String filingsAboveRange(String price, String low, String high);

  /// No description provided for @filingsInRange.
  ///
  /// In en, this message translates to:
  /// **'At {price} it sits within the {low} to {high} the filings support: not cheap enough to be the moment.'**
  String filingsInRange(String price, String low, String high);

  /// No description provided for @filingsCannotValue.
  ///
  /// In en, this message translates to:
  /// **'PickStock cannot value it from the filings, so there is no range to time a purchase against.'**
  String get filingsCannotValue;

  /// No description provided for @filingsNoPrice.
  ///
  /// In en, this message translates to:
  /// **'There is no share price yet to time a purchase by.'**
  String get filingsNoPrice;

  /// No description provided for @frameworkModelNotes.
  ///
  /// In en, this message translates to:
  /// **'The model\'s research'**
  String get frameworkModelNotes;

  /// No description provided for @filingsSettled.
  ///
  /// In en, this message translates to:
  /// **'From the filings'**
  String get filingsSettled;

  /// No description provided for @filingsSettledHint.
  ///
  /// In en, this message translates to:
  /// **'Settled by a rule over the company\'s own figures, not by the model. The model\'s research, where it has been asked, is below as notes.'**
  String get filingsSettledHint;

  /// No description provided for @filingsModelDisagrees.
  ///
  /// In en, this message translates to:
  /// **'The model\'s reading of its research was {verdict}.'**
  String filingsModelDisagrees(String verdict);

  /// No description provided for @filingsTimingNotAsked.
  ///
  /// In en, this message translates to:
  /// **'Timing is read from the price against the range the filings support, so the model is not asked it.'**
  String get filingsTimingNotAsked;

  /// No description provided for @napkinCaveatEarnings.
  ///
  /// In en, this message translates to:
  /// **'It generates no spare cash, so this uses accounting profit instead — a weaker measure, because profit is an opinion and cash is a fact.'**
  String get napkinCaveatEarnings;

  /// No description provided for @napkinCaveatOutsideOwners.
  ///
  /// In en, this message translates to:
  /// **'Only {share} of this business belongs to the listed shares; the rest is held by owners outside the company. The cash above is the whole group\'s brought down to that share, because the share count beside it counts the listed shares alone.'**
  String napkinCaveatOutsideOwners(String share);

  /// No description provided for @napkinCaveatShareCount.
  ///
  /// In en, this message translates to:
  /// **'It files no current share count, so the number above is the average across the fiscal year that its earnings are reported against. Every figure here is struck against it, so read them as approximate.'**
  String get napkinCaveatShareCount;

  /// No description provided for @napkinCaveatShareCountStale.
  ///
  /// In en, this message translates to:
  /// **'It last filed a share count in {year}, so the number above is the average across the fiscal year that its earnings are reported against. Every figure here is struck against it, so read them as approximate.'**
  String napkinCaveatShareCountStale(String year);

  /// No description provided for @napkinCaveatShareCountQuarter.
  ///
  /// In en, this message translates to:
  /// **'It files no current share count, so the number above is the diluted average from its latest quarterly report, the divisor its earnings are reported against. Every figure here is struck against it, so read them as approximate.'**
  String get napkinCaveatShareCountQuarter;

  /// No description provided for @napkinCaveatShareCountQuarterStale.
  ///
  /// In en, this message translates to:
  /// **'It last filed a share count in {year}, so the number above is the diluted average from its latest quarterly report, the divisor its earnings are reported against. Every figure here is struck against it, so read them as approximate.'**
  String napkinCaveatShareCountQuarterStale(String year);

  /// No description provided for @napkinCaveatQuarter.
  ///
  /// In en, this message translates to:
  /// **'Read from the latest quarterly report, to {date}, because the annual report is older: {figures}. The typical margin is still read across full years.'**
  String napkinCaveatQuarter(String date, String figures);

  /// No description provided for @napkinQuarterSales.
  ///
  /// In en, this message translates to:
  /// **'the sales, for the twelve months to that date'**
  String get napkinQuarterSales;

  /// No description provided for @napkinQuarterCashAndDebt.
  ///
  /// In en, this message translates to:
  /// **'the cash and debt'**
  String get napkinQuarterCashAndDebt;

  /// No description provided for @napkinQuarterShareCount.
  ///
  /// In en, this message translates to:
  /// **'the share count'**
  String get napkinQuarterShareCount;

  /// No description provided for @napkinListOfTwo.
  ///
  /// In en, this message translates to:
  /// **'{first} and {second}'**
  String napkinListOfTwo(String first, String second);

  /// No description provided for @napkinListOfThree.
  ///
  /// In en, this message translates to:
  /// **'{first}, {second} and {third}'**
  String napkinListOfThree(String first, String second, String third);

  /// No description provided for @labelPriceEarnings.
  ///
  /// In en, this message translates to:
  /// **'P/E'**
  String get labelPriceEarnings;

  /// No description provided for @labelPriceToFreeCashFlow.
  ///
  /// In en, this message translates to:
  /// **'P/FCF'**
  String get labelPriceToFreeCashFlow;

  /// No description provided for @labelFreeCashFlowYield.
  ///
  /// In en, this message translates to:
  /// **'FCF yield'**
  String get labelFreeCashFlowYield;

  /// No description provided for @labelGrowthAdjusted.
  ///
  /// In en, this message translates to:
  /// **'PEG'**
  String get labelGrowthAdjusted;

  /// No description provided for @labelPriceToSales.
  ///
  /// In en, this message translates to:
  /// **'P/S'**
  String get labelPriceToSales;

  /// No description provided for @hintPriceEarnings.
  ///
  /// In en, this message translates to:
  /// **'Price divided by earnings per share: years of current profit the price costs. Blank at a loss, where the ratio means nothing.'**
  String get hintPriceEarnings;

  /// No description provided for @hintPriceToFreeCashFlow.
  ///
  /// In en, this message translates to:
  /// **'Years of spare cash the shares cost. Market value, not enterprise value, because this cash flow is already after interest.'**
  String get hintPriceToFreeCashFlow;

  /// No description provided for @hintFreeCashFlowYield.
  ///
  /// In en, this message translates to:
  /// **'Free cash flow as a percentage of market value — what an owner earns at this price before any growth. Higher is cheaper.'**
  String get hintFreeCashFlowYield;

  /// No description provided for @hintGrowthAdjusted.
  ///
  /// In en, this message translates to:
  /// **'The earnings multiple divided by the annual revenue growth rate. Under 1 means the growth more than covers the multiple.'**
  String get hintGrowthAdjusted;

  /// No description provided for @hintPriceToSales.
  ///
  /// In en, this message translates to:
  /// **'Market value over revenue. The fallback when a company has no profit to divide by, and worth little on its own.'**
  String get hintPriceToSales;

  /// No description provided for @footnoteValuation.
  ///
  /// In en, this message translates to:
  /// **'The fair range is a heuristic: {low}–{high} times the {basis} the business typically keeps, at a 9% required return, paying for the growth each share has typically had. Net cash is added and debt beyond three years of cash flow taken off; the rest of the debt is already paid for out of the cash flow, which is after interest. The low end is a third below the arithmetic. It is a frame for the price, not a target.'**
  String footnoteValuation(String low, String high, String basis);

  /// No description provided for @footnoteNegatives.
  ///
  /// In en, this message translates to:
  /// **'Cash includes short-term investments. Net debt is negative when a company holds more of it than it owes.'**
  String get footnoteNegatives;

  /// No description provided for @footnoteSource.
  ///
  /// In en, this message translates to:
  /// **'Source: SEC EDGAR XBRL company facts. Figures in USD millions. A sanity check on the shape of the numbers — not investment advice.'**
  String get footnoteSource;

  /// No description provided for @footnoteQuarters.
  ///
  /// In en, this message translates to:
  /// **'Fourth-quarter income and cash-flow figures are derived by subtracting the first three quarters from the full year; balance-sheet figures are as filed.'**
  String get footnoteQuarters;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

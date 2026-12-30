import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:pickstock/data/snapshot/company.dart';
import 'package:pickstock/data/snapshot/financial_snapshot.dart';
import 'package:pickstock/data/snapshot/history_period.dart';
import 'package:pickstock/data/snapshot/period_figures.dart';
import 'package:pickstock/data/research/company_event.dart';
import 'package:pickstock/data/research/company_insight.dart';
import 'package:pickstock/data/research/framework_layout.dart';
import 'package:pickstock/data/research/filings_check.dart';
import 'package:pickstock/data/research/framework_question.dart';
import 'package:pickstock/data/research/framework_score.dart';
import 'package:pickstock/data/snapshot/report_tab.dart';
import 'package:pickstock/data/snapshot/fiscal_year_figures.dart';
import 'package:pickstock/data/quote/quote.dart';
import 'package:pickstock/data/valuation/growth_expectation.dart';
import 'package:pickstock/data/valuation/valuation.dart';
import 'package:pickstock/extensions/object_extensions.dart';
import 'package:pickstock/repo/price_repo.dart';
import 'package:pickstock/repo/research/framework_prompts.dart';
import 'package:pickstock/repo/research/ollama_repo.dart';
import 'package:pickstock/repo/research/research_note_repo.dart';
import 'package:pickstock/repo/research/web_search_repo.dart';
import 'package:pickstock/repo/quote/quote_repo.dart';
import 'package:pickstock/repo/sec/sec_repo.dart';
import 'package:pickstock/repo/sec/ticker_directory_repo.dart';
import 'package:pickstock/repo/settings/settings_repo.dart';
import 'package:pickstock/data/research/research_task.dart';
import 'package:pickstock/ui/report/research_queue.dart';
import 'package:pickstock/ui/snapshot/snapshot_state.dart';

SecRepo get _secRepo => GetIt.I.get<SecRepo>();
TickerDirectoryRepo get _directory => GetIt.I.get<TickerDirectoryRepo>();
PriceRepo get _priceRepo => GetIt.I.get<PriceRepo>();
QuoteRepo get _quoteRepo => GetIt.I.get<QuoteRepo>();
OllamaRepo get _researchRepo => GetIt.I.get<OllamaRepo>();
ResearchNoteRepo get _noteRepo => GetIt.I.get<ResearchNoteRepo>();
ResearchQueue get _queue => GetIt.I.get<ResearchQueue>();
SettingsRepo get _settingsRepo => GetIt.I.get<SettingsRepo>();

/// How old a stored quote may be before opening a company refetches it.
///
/// Long enough that clicking between companies does not spend the per-minute
/// budget, short enough that a price on screen is one a person would still act
/// on.
const Duration quoteFreshness = Duration(minutes: 15);

/// How many recently opened companies the empty report pane offers back.
const int maxRecentTickers = 10;

/// How long a freshly arrived answer stays marked as fresh.
///
/// Long enough to be seen by someone who pressed a row in the app bar and is
/// still looking at where it took them; short enough that it is gone by the
/// time they have read the paragraph. A mark that outstayed the arrival would
/// become part of how the card looks.
const Duration researchHighlightDuration = Duration(seconds: 6);

/// Where a company's reading-around has got to.
enum EventsState {
  /// Never asked. The header offers the press and shows nothing else.
  idle,

  /// Asked for, and waiting behind another question. The model answers one at
  /// a time, so most questions start here.
  queued,

  /// The model is searching and reading, which takes about a minute.
  loading,

  /// Found and shown.
  ready,

  /// Asked, and there was nothing recent worth reporting.
  empty,

  /// The key, the local server or the model was not there.
  failed,
}

class SnapshotViewModel extends ChangeNotifier {
  SnapshotViewModel() {
    // The queue owns where a question has got to; the report only reads it.
    // Without this the cards would sit at whatever they last said while the
    // line moved underneath them.
    _queue.addListener(notifyListeners);
  }

  SnapshotState _state = const SnapshotIdle();
  SnapshotState get state => _state;

  /// The companies last opened, most recent first, kept across launches.
  List<String> get recentTickers => _settingsRepo.recentTickers;

  bool get isLoading => _state is SnapshotLoading;

  /// The symbol the report is about, whether its figures have arrived yet or
  /// not, and `null` before anything has been looked up.
  ///
  /// Read by the directory beside the report to mark which of its tiles the
  /// report belongs to. It answers while the lookup is still in flight on
  /// purpose: a tile that only lit up once the figures landed would leave a
  /// click looking unregistered for as long as the fetch takes, and would go
  /// dark again if the company turned out not to be reportable.
  String? get selectedTicker => switch (_state) {
    SnapshotIdle() => null,
    SnapshotLoading(:final ticker) => ticker,
    SnapshotLoaded(:final snapshot) => snapshot.company.ticker,
    SnapshotFailed(:final ticker) => ticker,
  };

  /// The figures on screen, or `null` while idle, loading or failed.
  FinancialSnapshot? get snapshot {
    final current = _state;
    return current is SnapshotLoaded ? current.snapshot : null;
  }

  /// The most recent fiscal year on screen.
  FiscalYearFigures? get latestFigures => snapshot?.latest;

  /// How many fiscal years the report covers.
  int get reportedYearCount => snapshot?.years.length ?? 0;

  /// The figures at [index], oldest year first.
  FiscalYearFigures? figuresAt(int index) {
    final years = snapshot?.years;
    if (years == null || index < 0 || index >= years.length) return null;
    return years[index];
  }

  /// The year immediately before [index], for year-over-year comparisons.
  FiscalYearFigures? previousFiguresAt(int index) => figuresAt(index - 1);

  EventsState _eventsState = EventsState.idle;

  /// Where the header's reading-around has got to. Idle until asked: it costs
  /// a minute of a local model's time, so it happens on a press and not on
  /// every company opened.
  ///
  /// Asked of the queue first while a question about this company is still in
  /// it: waiting and being answered are the queue's to say, and a second copy
  /// kept here would be the one that went stale.
  EventsState get eventsState => switch (_queuedState(eventsNoteKind)) {
    ResearchTaskState.pending ||
    ResearchTaskState.waiting => EventsState.queued,
    ResearchTaskState.running => EventsState.loading,
    _ => _eventsState,
  };

  /// Where the queue has got to with [kind] for the company on screen, or
  /// `null` where it has nothing about it.
  ResearchTaskState? _queuedState(String kind) {
    final cik = snapshot?.company.cik;
    if (cik == null) return null;
    return _queue.taskFor(cik: cik, kind: kind)?.state;
  }

  DateTime? _eventsGeneratedAt;

  /// When the news on screen was read, or `null` if it has not been.
  ///
  /// Shown rather than hidden: restored from disk an answer can be a month
  /// old, and a reader has no way to tell this morning's reading from last
  /// month's without being told.
  DateTime? get eventsGeneratedAt => _eventsGeneratedAt;

  List<CompanyEvent> _events = const [];

  /// What the model found, newest first, or empty until it has been asked.
  List<CompanyEvent> get events => _events;

  ResearchFailure? _eventsFailure;

  /// Why the last attempt came to nothing, so the button can say which of the
  /// several things that have to be running is not.
  ResearchFailure? get eventsFailure => _eventsFailure;

  /// Whether reading around is on offer at all: a key has to be built in.
  bool get canResearchEvents => _researchRepo.isConfigured;

  /// Whether the header has anything to give the middle of its row to.
  ///
  /// The name gets the whole row until there is news, and takes it back when
  /// the reader moves to another company: an empty column that still claimed
  /// its share truncated the company's own name to make room for nothing.
  bool get hasEventsToShow => switch (eventsState) {
    EventsState.idle || EventsState.queued || EventsState.loading => false,
    EventsState.ready || EventsState.empty || EventsState.failed => true,
  };

  /// Puts "what has been happening here" to the local model.
  ///
  /// Queued rather than run: the model answers one question at a time, and a
  /// press that started a second one alongside the first would only make both
  /// slower. Nothing is cached beyond the company: the news moves, and a
  /// reader pressing again means "again".
  Future<void> loadEvents({bool afresh = false}) async {
    final company = snapshot?.company;
    if (company == null) return;
    final state = eventsState;
    if (state == EventsState.loading || state == EventsState.queued) return;
    // Refused unless the reader asked again: the answer is on screen, and a
    // second run would spend another minute to say the same thing.
    if (!afresh && state != EventsState.idle) return;

    _eventsFailure = null;
    _eventsGeneratedAt = null;
    if (afresh) await _noteRepo.clear(company.cik, eventsNoteKind);
    _setEventsState(EventsState.idle);

    _queue.enqueue(
      cik: company.cik,
      ticker: company.ticker,
      companyName: company.name,
      insight: null,
      work: (isCancelled) => _readAround(company, isCancelled),
    );
  }

  Future<void> _readAround(Company company, bool Function() isCancelled) async {
    try {
      final found = await _researchRepo.eventsFor(
        ticker: company.ticker,
        name: company.name,
        isCancelled: isCancelled,
      );
      if (isCancelled()) return;
      if (found.isNotEmpty) {
        await _noteRepo.saveEvents(
          cik: company.cik,
          kind: eventsNoteKind,
          events: found,
        );
      }
      // Written down either way; put on screen only while the company it is
      // about is the one being looked at. A reader who has moved on gets it
      // back from disk when they come back — which is what the row in the app
      // bar is a shortcut to.
      if (!_isOnScreen(company)) return;
      _events = found;
      _eventsGeneratedAt = DateTime.now();
      _setEventsState(found.isEmpty ? EventsState.empty : EventsState.ready);
    } on ResearchException catch (error) {
      logWarning(() => 'Could not read around ${company.ticker}: $error');
      if (_isOnScreen(company)) {
        _eventsFailure = error.failure;
        _setEventsState(EventsState.failed);
      }
      // Told to the queue as well, so the row says it did not finish rather
      // than quietly claiming an answer nobody can open.
      rethrow;
    } on Object catch (error) {
      logSevere(() => 'Reading around ${company.ticker} failed: $error');
      if (_isOnScreen(company)) {
        _eventsFailure = ResearchFailure.failed;
        _setEventsState(EventsState.failed);
      }
      rethrow;
    }
  }

  /// Whether [company] is still the one the report is showing.
  ///
  /// By filer rather than by request count: a reader who left and came back is
  /// looking at the same company, and an answer about it belongs on screen
  /// however many lookups happened in between.
  bool _isOnScreen(Company company) => snapshot?.company.cik == company.cik;

  /// Whether there are price cases to show beside the verdict.
  ///
  /// Asked by the layout rather than left to the card: the card collapses to
  /// nothing when it has none, and level with its neighbour that reserved half
  /// the row for a void.
  bool get hasPriceTargets {
    final expectation = growthExpectation;
    final shares = valuation?.sharesOutstanding;
    if (expectation == null || shares == null || shares <= 0) return false;
    return expectation.growthRatesOnFile.isNotEmpty;
  }

  final Map<CompanyInsight, InsightState> _insightStates = {};
  final Map<CompanyInsight, ResearchAnswer> _insightAnswers = {};
  final Map<CompanyInsight, ResearchFailure> _insightFailures = {};
  final Map<CompanyInsight, DateTime> _insightGeneratedAt = {};

  /// When [insight] was answered, or `null` if it has not been.
  DateTime? insightGeneratedAt(CompanyInsight insight) =>
      _insightGeneratedAt[insight];

  /// Where [insight] has got to, the queue's word first.
  InsightState insightState(CompanyInsight insight) =>
      switch (_queuedState(insight.name)) {
        ResearchTaskState.pending ||
        ResearchTaskState.waiting => InsightState.queued,
        ResearchTaskState.running => InsightState.loading,
        _ => _insightStates[insight] ?? InsightState.idle,
      };

  ResearchAnswer? insightAnswer(CompanyInsight insight) =>
      _insightAnswers[insight];

  ResearchFailure? insightFailure(CompanyInsight insight) =>
      _insightFailures[insight];

  /// Whether reading around is on offer at all: a key has to be built in.
  bool get canResearch => _researchRepo.isConfigured;

  /// Asks the local model the one question [insight] exists for.
  ///
  /// Each is asked on its own: three questions is three minutes of a local
  /// model, and a reader on the overview has no use for the valuation's audit.
  /// Pressing again is refused for the same reason the news is — the answer is
  /// already there, and the company is what changes it.
  Future<void> loadInsight(
    CompanyInsight insight, {
    bool afresh = false,
  }) async {
    final company = snapshot?.company;
    if (company == null) return;
    final state = insightState(insight);
    if (state == InsightState.loading || state == InsightState.queued) return;
    if (!afresh && state != InsightState.idle) return;

    // Built here and held, not built when the queue reaches it: the question
    // quotes the figures on screen, and by the time its turn comes the reader
    // may be three companies away.
    final question = _questionFor(insight);
    if (question == null) return;
    final brief = _brief();

    _insightFailures.remove(insight);
    _insightGeneratedAt.remove(insight);
    if (afresh) await _noteRepo.clear(company.cik, insight.name);
    _setInsightState(insight, InsightState.idle);

    _queue.enqueue(
      cik: company.cik,
      ticker: company.ticker,
      companyName: company.name,
      insight: insight,
      work: (isCancelled) =>
          _answer(company, insight, question, brief, isCancelled),
    );
  }

  Future<void> _answer(
    Company company,
    CompanyInsight insight,
    String question,
    String brief,
    bool Function() isCancelled,
  ) async {
    try {
      final answer = await _researchRepo.ask(
        question,
        context: brief,
        isCancelled: isCancelled,
      );
      if (isCancelled()) return;
      if (answer.text.isNotEmpty) {
        await _noteRepo.saveAnswer(
          cik: company.cik,
          kind: insight.name,
          text: answer.text,
          sources: answer.sources,
        );
      }
      if (!_isOnScreen(company)) return;
      _insightAnswers[insight] = answer;
      _insightGeneratedAt[insight] = DateTime.now();
      _setInsightState(insight, InsightState.ready);
    } on ResearchException catch (error) {
      logWarning(() => 'Insight ${insight.name} failed: $error');
      if (_isOnScreen(company)) {
        _insightFailures[insight] = error.failure;
        _setInsightState(insight, InsightState.failed);
      }
      rethrow;
    } on Object catch (error) {
      logSevere(() => 'Insight ${insight.name} failed: $error');
      if (_isOnScreen(company)) {
        _insightFailures[insight] = ResearchFailure.failed;
        _setInsightState(insight, InsightState.failed);
      }
      rethrow;
    }
  }

  void _setInsightState(CompanyInsight insight, InsightState state) {
    _insightStates[insight] = state;
    notifyListeners();
  }

  final Map<FrameworkQuestion, FrameworkAnswer> _frameworkAnswers = {};
  final Map<FrameworkQuestion, List<SearchResult>> _frameworkSources = {};
  final Map<FrameworkQuestion, DateTime> _frameworkGeneratedAt = {};
  final Map<FrameworkQuestion, ResearchFailure> _frameworkFailures = {};

  /// The answer to [question] on file for the company on screen, if any.
  FrameworkAnswer? frameworkAnswer(FrameworkQuestion question) =>
      _frameworkAnswers[question];

  /// The pages read to reach it.
  List<SearchResult> frameworkSources(FrameworkQuestion question) =>
      _frameworkSources[question] ?? const [];

  DateTime? frameworkGeneratedAt(FrameworkQuestion question) =>
      _frameworkGeneratedAt[question];

  ResearchFailure? frameworkFailure(FrameworkQuestion question) =>
      _frameworkFailures[question];

  /// Where [question] has got to, the queue's word first.
  ///
  /// Asked of every framework task still owed for this company, a full run and
  /// a single question alike: a question is queued if one of them has yet to
  /// reach it, and being answered if one is on it now. An answer already on
  /// file stays readable while it is asked again — the card says both.
  InsightState frameworkState(FrameworkQuestion question) {
    final cik = snapshot?.company.cik;
    if (cik != null) {
      for (final task in _queue.activeFrameworkTasksFor(cik)) {
        final position = task.frameworkQuestions.indexOf(question);
        if (position < task.stepsDone) continue;
        return task.currentFrameworkQuestion == question
            ? InsightState.loading
            : InsightState.queued;
      }
    }
    if (_frameworkFailures.containsKey(question)) return InsightState.failed;
    if (_frameworkAnswers.containsKey(question)) return InsightState.ready;
    return InsightState.idle;
  }

  DateTime? _searchAvailableAt;

  /// When the web search said it would answer again, after refusing a run,
  /// or `null` where it gave no time or that time has passed.
  ///
  /// App-wide rather than per company: it is one allowance, spent on all of
  /// them.
  DateTime? get searchAvailableAt {
    final at = _searchAvailableAt;
    return at == null || at.isBefore(DateTime.now()) ? null : at;
  }

  /// The run of all seven still owed for this company, for its progress.
  ResearchTask? get frameworkRun {
    final cik = snapshot?.company.cik;
    if (cik == null) return null;
    return _queue
        .activeFrameworkTasksFor(cik)
        .where((task) => task.frameworkQuestions.length > 1)
        .firstOrNull;
  }

  /// Whether any of the seven is waiting or being answered.
  bool get isFrameworkBusy => FrameworkQuestion.values.any((question) {
    final state = frameworkState(question);
    return state == InsightState.queued || state == InsightState.loading;
  });

  /// Whether the model has answered any of the seven for the company on
  /// screen. The filings settle some before it is asked, so a verdict on the
  /// scorecard is no longer the sign that the framework has been run.
  bool get hasFrameworkAnswers => _frameworkAnswers.isNotEmpty;

  /// What the filings settle of [question] for the company on screen, read
  /// from the figures and the price as they are now.
  FilingsReading? filingsReading(FrameworkQuestion question) {
    final current = snapshot;
    if (current == null) return null;
    return FilingsCheck.of(question, current, valuation: valuation);
  }

  /// The verdict [question] stands at: the filings' where they settle it,
  /// the model's own answer otherwise, or `null` where neither has one.
  ///
  /// The filings are read live rather than from the note, so a new price or
  /// a new year moves the verdict without asking the model again. Settled
  /// by [FrameworkScore.verdictOf], as the company's tile is.
  FrameworkVerdict? frameworkVerdict(FrameworkQuestion question) =>
      FrameworkScore.verdictOf(
        question,
        _frameworkAnswers[question],
        snapshot: snapshot,
        valuation: valuation,
      );

  /// Where the model read [question] differently from the filings as they
  /// read now, its own verdict; `null` where the two agree, where the
  /// filings do not settle it, or where the model was not asked.
  ///
  /// Compared live rather than at filing: a new year that brings the
  /// filings round to the model's reading ends the disagreement, and one
  /// that moves them away from it starts one.
  FrameworkVerdict? frameworkModelDisagreement(FrameworkQuestion question) {
    if (FilingsCheck.settlesAlone(question)) return null;
    final settled = filingsReading(question)?.verdict;
    final own = _frameworkAnswers[question]?.ownVerdict;
    if (settled == null || own == null || own == settled) return null;
    return own;
  }

  Map<FrameworkQuestion, FrameworkVerdict> get _verdicts =>
      frameworkScore.verdicts;

  /// The framework's rule, applied to whatever has been answered.
  FrameworkOutcome get frameworkOutcome =>
      FrameworkOutcome.from(_verdicts.values);

  /// The answers so far as a score: what the tab's pie shows, the same as
  /// the company's tile.
  FrameworkScore get frameworkScore => FrameworkScore.settle(
    _frameworkAnswers,
    snapshot: snapshot,
    valuation: valuation,
  );

  /// The questions answered no, in the framework's order: what the reader is
  /// told to move on because of.
  List<FrameworkQuestion> get frameworkNoes => [
    for (final MapEntry(key: question, value: verdict) in _verdicts.entries)
      if (verdict == FrameworkVerdict.no) question,
  ];

  /// How many of the seven came back as [verdict].
  int frameworkCount(FrameworkVerdict verdict) =>
      _verdicts.values.where((each) => each == verdict).length;

  /// When the oldest answer on file was read: a scorecard is only as current
  /// as the stalest thing on it.
  DateTime? get frameworkOldestAnswerAt => _frameworkGeneratedAt.values.isEmpty
      ? null
      : _frameworkGeneratedAt.values.reduce((a, b) => a.isBefore(b) ? a : b);

  /// Puts the framework to the local model: all seven questions, or [only]
  /// one of them again.
  ///
  /// One task in the queue either way, working through its questions in the
  /// framework's order. Built here and held, like an insight's question, so
  /// the prompts quote the figures on screen now rather than wherever the
  /// reader has got to by the time the queue reaches them.
  ///
  /// Refused while any of the questions asked is already waiting or being
  /// answered: a second copy would spend the machine to say the same thing.
  void runFramework({FrameworkQuestion? only}) {
    final current = snapshot;
    if (current == null) return;
    final questions = only == null ? FrameworkQuestion.values : [only];
    final isBusy = questions.any((question) {
      final state = frameworkState(question);
      return state == InsightState.queued || state == InsightState.loading;
    });
    if (isBusy) return;

    final company = current.company;
    final kind = frameworkKind(questions)!;
    questions.forEach(_frameworkFailures.remove);

    // Held across tries, so a run the queue tries again after a stall picks
    // up at the question it stopped on rather than asking the rest again.
    final answered = <FrameworkQuestion>{};
    _queue.enqueue(
      cik: company.cik,
      ticker: company.ticker,
      companyName: company.name,
      insight: null,
      frameworkQuestions: questions,
      work: (isCancelled) =>
          _screenCompany(company, questions, kind, answered, isCancelled),
    );
  }

  /// Queues a full seven-question framework evaluation for each company in
  /// [companies].
  ///
  /// Deduplicates by CIK so multiple listings for one company are queued once.
  /// Skips any company that already has an active framework task in the queue.
  /// Returns the number of companies newly enqueued.
  int runFrameworkBatch(List<Company> companies) {
    if (companies.isEmpty) return 0;
    final questions = FrameworkQuestion.values;
    final kind = frameworkKind(questions)!;
    var queuedCount = 0;

    final seen = <String>{};
    final uniqueCompanies = [
      for (final c in companies)
        if (seen.add(c.cik)) c,
    ];

    for (final company in uniqueCompanies) {
      final existing = _queue.taskFor(cik: company.cik, kind: kind);
      if (existing != null && existing.isActive) continue;

      if (_isOnScreen(company)) {
        questions.forEach(_frameworkFailures.remove);
      }

      // Held across tries; see [runFramework].
      final answered = <FrameworkQuestion>{};
      _queue.enqueue(
        cik: company.cik,
        ticker: company.ticker,
        companyName: company.name,
        insight: null,
        frameworkQuestions: questions,
        work: (isCancelled) =>
            _screenCompany(company, questions, kind, answered, isCancelled),
      );
      queuedCount++;
    }
    return queuedCount;
  }

  /// What a timing note says in its headline. Never shown in the report,
  /// which states the filings' reason itself; kept so the note reads as an
  /// answer to anything else that opens it.
  static const String _settledHeadline =
      'Read from the price against the range the filings support.';

  Future<void> _screenCompany(
    Company company,
    List<FrameworkQuestion> questions,
    String kind,
    Set<FrameworkQuestion> answered,
    bool Function() isCancelled,
  ) async {
    FinancialSnapshot? currentSnapshot;
    Valuation? currentValuation;

    if (_isOnScreen(company)) {
      currentSnapshot = snapshot;
      currentValuation = valuation;
    } else {
      try {
        currentSnapshot = await _secRepo.fetchSnapshot(company.ticker);
        final storedQuote = await _priceRepo.priceFor(company.cik);
        if (storedQuote != null) {
          currentValuation = Valuation(
            snapshot: currentSnapshot,
            pricePerShare: storedQuote.pricePerShare,
          );
        }
      } catch (error) {
        logWarning(
          () =>
              'Could not prepare framework snapshot for ${company.ticker}: $error',
        );
      }
    }

    if (isCancelled()) return;
    if (currentSnapshot == null) {
      throw StateError('Could not load SEC snapshot for ${company.ticker}');
    }

    final prompts = FrameworkPrompts(
      snapshot: currentSnapshot,
      valuation: currentValuation,
    );
    await _screen(company, prompts, questions, kind, answered, isCancelled);
  }

  /// Works through [questions] one after another, filing each answer as it
  /// lands so the tab fills in while the rest are still being read.
  ///
  /// A question that fails does not stop the others — one page the model
  /// could not read says nothing about the next question. A missing server,
  /// model or key does: every question after it would fail the same way, and
  /// each would take its own timeout to find out.
  Future<void> _screen(
    Company company,
    FrameworkPrompts prompts,
    List<FrameworkQuestion> questions,
    String kind,
    Set<FrameworkQuestion> answered,
    bool Function() isCancelled,
  ) async {
    Object? failure;
    for (var step = 0; step < questions.length; step++) {
      if (isCancelled()) return;
      final question = questions[step];
      // Answered on an earlier try of this run: filed already, and asking it
      // again would spend minutes of the model to say it a second time.
      if (answered.contains(question)) {
        _queue.setStepsDone(cik: company.cik, kind: kind, done: step + 1);
        continue;
      }
      try {
        // What the filings settle is filed as the verdict, with the model's
        // own kept beside it. Neither the report nor the tiles take the
        // filed verdict as it stands: both read the filings again as they
        // are now, and fall back to the model's own where they no longer
        // settle the question — see [FrameworkScore.verdictOf].
        final settled = FilingsCheck.of(
          question,
          prompts.snapshot,
          valuation: prompts.valuation,
        );
        if (settled != null && FilingsCheck.settlesAlone(question)) {
          await _fileSettled(company, question, settled, answered);
        } else {
          final reading = await _researchRepo.screen(
            prompts,
            question,
            isCancelled: isCancelled,
          );
          if (reading == null || isCancelled()) return;
          await _fileAnswer(
            company,
            question,
            reading.answer.settledAs(settled?.verdict),
            reading.sources,
            answered,
          );
        }
      } on ResearchException catch (error) {
        logWarning(() => 'Framework ${question.name} failed: $error');
        failure = error;
        if (error.retryAfter case final wait?) {
          _searchAvailableAt = DateTime.now().add(wait);
        }
        final remaining = error.failure == ResearchFailure.failed
            ? [question]
            : questions.sublist(step);
        if (_isOnScreen(company)) {
          for (final missed in remaining) {
            _frameworkFailures[missed] = error.failure;
          }
        }
        if (remaining.length > 1) {
          // What needs no model is filed all the same: the run is over for
          // now, and a company whose run stopped at the first question
          // would otherwise have nothing on file, and no tile to show the
          // verdicts its report shows.
          await _fileWhatSettlesAlone(company, prompts, remaining, answered);
          // Only as far as it got: the queue tries the run again from here
          // while the cards say "queued", and once it gives up the task is no
          // longer owed, so the cards say why.
          _queue.setStepsDone(cik: company.cik, kind: kind, done: step);
          rethrow;
        }
      } on Object catch (error) {
        logSevere(() => 'Framework ${question.name} failed: $error');
        failure = error;
        if (_isOnScreen(company)) {
          _frameworkFailures[question] = ResearchFailure.failed;
        }
      }
      _queue.setStepsDone(cik: company.cik, kind: kind, done: step + 1);
      notifyListeners();
    }
    // Told to the queue, so the row says something did not finish rather than
    // claiming a full set of answers.
    if (failure != null) throw failure;
  }

  /// Files the filings' verdict on each of [questions] they settle without
  /// the model, for a run the model cannot go on with.
  ///
  /// Quietly: a note that cannot be written here is one the next try of the
  /// run writes, and the failure being told is the model's.
  Future<void> _fileWhatSettlesAlone(
    Company company,
    FrameworkPrompts prompts,
    List<FrameworkQuestion> questions,
    Set<FrameworkQuestion> answered,
  ) async {
    for (final question in questions) {
      if (!FilingsCheck.settlesAlone(question)) continue;
      if (answered.contains(question)) continue;
      final settled = FilingsCheck.of(
        question,
        prompts.snapshot,
        valuation: prompts.valuation,
      );
      if (settled == null) continue;
      try {
        await _fileSettled(company, question, settled, answered);
      } on Object catch (error) {
        logWarning(() => 'Could not file ${question.name}: $error');
      }
    }
  }

  /// Files [settled] as the answer to a question the model is not asked.
  Future<void> _fileSettled(
    Company company,
    FrameworkQuestion question,
    FilingsReading settled,
    Set<FrameworkQuestion> answered,
  ) => _fileAnswer(
    company,
    question,
    FrameworkAnswer(
      verdict: settled.verdict,
      headline: _settledHeadline,
      explanation: '',
    ),
    const [],
    answered,
  );

  /// Files [answer] for [company], and puts it on screen if [company] is
  /// the one being looked at.
  Future<void> _fileAnswer(
    Company company,
    FrameworkQuestion question,
    FrameworkAnswer answer,
    List<SearchResult> sources,
    Set<FrameworkQuestion> answered,
  ) async {
    await _noteRepo.saveAnswer(
      cik: company.cik,
      kind: question.noteKind,
      text: jsonEncode(answer.toJson()),
      sources: sources,
    );
    answered.add(question);
    if (_isOnScreen(company)) {
      _frameworkAnswers[question] = answer;
      _frameworkSources[question] = sources;
      _frameworkGeneratedAt[question] = DateTime.now();
      _frameworkFailures.remove(question);
    }
  }

  /// What the app already knows, handed over so the model comments on the
  /// company in front of the reader rather than on whatever shares its name.
  String _brief() {
    final company = snapshot?.company;
    final latest = latestFigures;
    return [
      'The reader is looking at ${company?.name} (${company?.ticker}) in '
          'PickStock, which reads US SEC filings and nothing else.',
      'Today is ${DateTime.now().toIso8601String()}.',
      if (latest != null)
        'Its newest filed year is FY${latest.fiscalYear}: revenue '
            '${_millions(latest.revenue)}, net income '
            '${_millions(latest.netIncome)}, operating income '
            '${_millions(latest.operatingIncome)}, free cash flow '
            '${_millions(latest.freeCashFlow)}.',
    ].join(' ');
  }

  /// The question behind each insight, built where the figures are.
  ///
  /// Written out rather than templated: what makes these worth asking is that
  /// each names the thing the filings cannot settle, and that is different
  /// wording every time.
  String? _questionFor(CompanyInsight insight) {
    final company = snapshot?.company;
    if (company == null) return null;
    final subject = '${company.name} (${company.ticker})';

    return switch (insight) {
      // EDGAR carries no description of a business anywhere, so this is the
      // one thing a reader cannot get from the report at all.
      CompanyInsight.business =>
        'Search the web and tell me, in three or four sentences: what does '
            '$subject actually sell, and to whom? Then say in one sentence '
            'what has been driving its revenue in that direction lately. Do '
            'not repeat the figures I gave you; explain the business behind '
            'them.',
      CompanyInsight.inputs => _inputsQuestion(subject),
      CompanyInsight.expectations => _expectationsQuestion(subject),
    };
  }

  /// The audit: the figures the band was struck from, handed back for checking
  /// against what the filing says they are.
  String _inputsQuestion(String subject) {
    final current = valuation;
    return 'PickStock valued $subject from its latest annual filing, using '
        'free cash flow ${_millions(current?.freeCashFlow)} and '
        '${_count(current?.sharesOutstanding)} shares, and reads it as '
        '${current?.verdict.name}. Search the web, read the latest 10-K or '
        '20-F, and tell me in three or four sentences whether any of those '
        'figures does not mean what it appears to — a non-controlling '
        'interest, a one-off gain or tax release, a share class or reverse '
        'split, discontinued operations, a change of fiscal year. If they all '
        'look sound, say so plainly and briefly.';
  }

  /// The comparison: what the price asks, against what anyone expects.
  String _expectationsQuestion(String subject) {
    final expectation = growthExpectation;
    return 'At its current price, $subject has to grow its cash flow by about '
        '${_percent(expectation?.requiredGrowthPercent)} a year for a decade '
        'to be worth what it costs. Over its own history it has managed about '
        '${_percent(expectation?.deliveredGrowthPercent)}. Search the web and '
        'tell me in three or four sentences: what has management guided to, or '
        'what does the market expect, and what would have to go right or wrong '
        'for the first figure rather than the second?';
  }

  /// A figure in millions, or a phrase: a prompt with `null` in it invites the
  /// model to fill the gap itself.
  static String _millions(double? value) => value == null
      ? 'not reported'
      : '\$${(value / 1000000).toStringAsFixed(1)}M';

  static String _count(double? value) => value == null
      ? 'an unknown number of'
      : '${(value / 1000000).toStringAsFixed(1)}M';

  static String _percent(double? value) =>
      value == null ? 'an unknown rate' : '${value.toStringAsFixed(1)}%';

  /// Reads back what is on file for this company, in one pass over the four
  /// questions.
  ///
  /// Off the critical path: the report renders from the filings, and an answer
  /// arriving a frame later costs nothing. Failures are swallowed — a note
  /// that cannot be read is a note that was never taken, and the offer to ask
  /// stands.
  Future<void> _restoreNotes(String cik, int generation) async {
    try {
      final news = await _noteRepo.noteFor(cik, eventsNoteKind);
      if (generation != _requestGeneration) return;
      if (news != null && news.events.isNotEmpty) {
        _events = news.events;
        _eventsGeneratedAt = news.generatedAt;
        _eventsState = EventsState.ready;
      }

      for (final insight in CompanyInsight.values) {
        final note = await _noteRepo.noteFor(cik, insight.name);
        if (generation != _requestGeneration) return;
        final text = note?.text;
        if (note == null || text == null || text.isEmpty) continue;
        // Saved before apologies were told apart from answers: shown as the
        // short failure it was, not as two paragraphs of regret.
        if (isNothingFound(text)) {
          _insightFailures[insight] = ResearchFailure.nothingFound;
          _insightStates[insight] = InsightState.failed;
          continue;
        }
        _insightAnswers[insight] = ResearchAnswer(
          text: text,
          sources: note.sources,
        );
        _insightGeneratedAt[insight] = note.generatedAt;
        _insightStates[insight] = InsightState.ready;
      }

      for (final question in FrameworkQuestion.values) {
        final note = await _noteRepo.noteFor(cik, question.noteKind);
        if (generation != _requestGeneration) return;
        final body = note?.text;
        if (note == null || body == null) continue;
        final answer = FrameworkAnswer.fromJson(_decoded(body));
        if (answer == null) continue;
        _frameworkAnswers[question] = answer;
        _frameworkSources[question] = note.sources;
        _frameworkGeneratedAt[question] = note.generatedAt;
      }
      notifyListeners();
      if (_settingsRepo.autoFetchBusinessDescription &&
          generation == _requestGeneration &&
          !_insightAnswers.containsKey(CompanyInsight.business) &&
          // Already known to find nothing: asking again on every visit would
          // spend searches to be told the same.
          !_insightFailures.containsKey(CompanyInsight.business)) {
        unawaited(loadInsight(CompanyInsight.business));
      }
    } on Object catch (error) {
      logWarning(() => 'Could not read the notes for $cik: $error');
    }
  }

  /// [body] as JSON, or `null` where it is not.
  static Object? _decoded(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      return null;
    }
  }

  void _setEventsState(EventsState state) {
    _eventsState = state;
    notifyListeners();
  }

  ReportTab _reportTab = ReportTab.overview;

  /// Which part of the report is on screen.
  ///
  /// Overview to begin with: it answers "is this worth a look" before the
  /// price does. It then stays wherever it is put, across companies as well —
  /// see [search].
  ReportTab get reportTab => _reportTab;

  void selectReportTab(ReportTab tab) {
    if (tab == _reportTab) return;
    _reportTab = tab;
    notifyListeners();
  }

  String? _highlightedKind;
  Timer? _highlightTimer;

  /// The answer that has just been arrived at, or `null` — which is nearly
  /// always. Read by the cards so the one that was fetched says so.
  String? get highlightedKind => _highlightedKind;

  /// Opens [ticker] at [tab] and points at the answer filed under [kind].
  ///
  /// The way back from a finished row in the app bar. A minute passed between
  /// the press and the answer, and landing on a screen of a dozen cards with
  /// no idea which one changed is landing nowhere — so the destination says
  /// which one it was, briefly, and then stops saying it.
  Future<void> revealNote({
    required String ticker,
    required ReportTab tab,
    required String kind,
  }) async {
    selectReportTab(tab);
    // Already here: re-running the lookup would throw away the answer it is
    // about to point at and fetch it back from disk a frame later.
    if (selectedTicker?.toUpperCase() != ticker.toUpperCase()) {
      await search(ticker);
    }
    _highlightTimer?.cancel();
    _highlightedKind = kind;
    notifyListeners();
    _highlightTimer = Timer(researchHighlightDuration, () {
      _highlightedKind = null;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _highlightTimer?.cancel();
    // The queue outlives this: it is app-wide, and a listener left on it would
    // be calling into a disposed notifier for the rest of the session.
    if (GetIt.I.isRegistered<ResearchQueue>()) {
      _queue.removeListener(notifyListeners);
    }
    super.dispose();
  }

  HistoryPeriod _historyPeriod = HistoryPeriod.annual;

  /// Annual by default: the sanity checks and highlights are annual, so the
  /// history opens on the same cadence.
  HistoryPeriod get historyPeriod => _historyPeriod;

  /// Whether the filer reports anything quarterly. Where it does not, the
  /// quarterly tab would open onto an empty table.
  bool get hasQuarterlyHistory => snapshot?.quarters.isNotEmpty ?? false;

  void selectHistoryPeriod(HistoryPeriod period) {
    if (period == _historyPeriod) return;
    _historyPeriod = period;
    notifyListeners();
  }

  bool _isHistoryNewestFirst = true;

  /// Which way the history section is ordered. Newest first by default: the
  /// most recent year is the one being judged, so it leads.
  bool get isHistoryNewestFirst => _isHistoryNewestFirst;

  void toggleHistoryOrder() {
    _isHistoryNewestFirst = !_isHistoryNewestFirst;
    notifyListeners();
  }

  /// The rows the history section should show, in the chosen cadence and order.
  ///
  /// Only the history respects these choices; the highlight cards always
  /// compare the latest year with the one before it.
  List<PeriodFigures> get historyRows {
    final rows = switch (_historyPeriod) {
      HistoryPeriod.annual => snapshot?.years ?? const <PeriodFigures>[],
      HistoryPeriod.quarterly => snapshot?.quarters ?? const <PeriodFigures>[],
    };
    return _isHistoryNewestFirst ? rows.reversed.toList() : rows.toList();
  }

  /// The figures at [index] of [historyRows].
  PeriodFigures? historyFiguresAt(int index) {
    final rows = historyRows;
    return index >= 0 && index < rows.length ? rows[index] : null;
  }

  /// How many rows the history section shows.
  int get historyRowCount => historyRows.length;

  Quote? _quote;

  /// The price on screen and where it came from, or `null` while none is known.
  Quote? get quote => _quote;

  /// The price the valuation is struck at, or `null` while the field is empty
  /// or holds something that is not a price.
  double? get pricePerShare => _quote?.pricePerShare;

  /// Which request a quote is in flight for, or `null` when none is.
  ///
  /// A plain flag leaked: cleared only when the generation still matched, it
  /// stayed set for ever once a company was switched mid-request, and every
  /// later quote was then refused by its own guard.
  int? _quotingGeneration;

  /// Whether a quote for the company on screen is in flight, so the field can
  /// show it is working.
  bool get isQuoting => _quotingGeneration == _requestGeneration;

  QuoteFailure? _quoteFailure;

  /// Why the last quote attempt came back empty-handed, or `null` if it did
  /// not. Kept so the report can say what happened rather than leaving the
  /// field mysteriously blank.
  QuoteFailure? get quoteFailure => _quoteFailure;

  /// Whether quotes are available at all: without a key the price is the
  /// stored one — a day's close or a typed figure — and no refresh control is
  /// offered.
  bool get canFetchQuotes => _quoteRepo.isConfigured;

  /// The valuation of the loaded company at [pricePerShare], or `null` while
  /// there is no snapshot or no price to value it at.
  Valuation? get valuation {
    final current = snapshot;
    final price = pricePerShare;
    if (current == null || price == null || price <= 0) return null;
    return Valuation(snapshot: current, pricePerShare: price);
  }

  /// What the entered price is asking of the company, set against what the
  /// company has actually produced.
  GrowthExpectation? get growthExpectation {
    final current = snapshot;
    final capitalisation = valuation?.marketCap;
    if (current == null || capitalisation == null) return null;
    return GrowthExpectation.of(current, capitalisation);
  }

  /// Whether a per-share value can be derived at all: without a share count
  /// there is nothing to divide the business by. Asked of the count the
  /// valuation itself divides by, so a filer whose only count is in its
  /// newest 10-Q is valued rather than turned away.
  bool get canBeValued {
    final current = snapshot;
    if (current == null) return false;
    return Valuation.shareCountOf(current) != null;
  }

  /// Whether the reason it cannot is that the price is for a depositary share.
  bool get isQuotedPerDepositaryShare =>
      snapshot?.company.isQuotedPerDepositaryShare ?? false;

  /// Takes the price as typed, keeping it whether or not it parses so the field
  /// never fights the user mid-entry.
  ///
  /// A typed price overrides a quote: the user may well know something the
  /// provider does not, or simply want to ask "what if it were this".
  Future<void> enterPrice(String text) async {
    final price = _parsePrice(text);
    if (price == pricePerShare) return;
    _quote = price == null ? null : Quote.entered(price);
    _quoteFailure = null;
    notifyListeners();

    final cik = snapshot?.company.cik;
    if (cik == null) return;
    final entered = _quote;
    if (entered == null) {
      await _priceRepo.clear(cik);
    } else {
      await _priceRepo.save(cik, entered);
    }
  }

  /// Accepts what a person actually types: a currency symbol, thin spaces, and
  /// a comma where a decimal point belongs.
  static double? _parsePrice(String text) {
    final cleaned = text
        .replaceAll(RegExp(r'[^0-9.,]'), '')
        .replaceAll(',', '.');
    if (cleaned.isEmpty) return null;
    final price = double.tryParse(cleaned);
    return price == null || price <= 0 ? null : price;
  }

  /// Puts the last known price back on screen, then fetches a fresh quote if
  /// the stored one is stale and quotes are available.
  ///
  /// The stored price goes up first on purpose: the report is readable
  /// immediately, offline, and stays readable if the quote never arrives.
  Future<void> _restorePrice(String cik, int generation) async {
    final stored = await _priceRepo.priceFor(cik);
    // A newer search may have landed while the read was in flight; its own
    // price is the one that belongs on screen.
    if (generation != _requestGeneration) return;
    _showPrice(stored);
    _quoteFailure = null;
    notifyListeners();

    if (!_isStale(stored)) return;
    // Not awaited: the report is complete without a quote, and making the
    // search wait on the network would hand a slow provider the power to stall
    // the whole screen.
    unawaited(_fetchQuote(generation));
  }

  /// Asks the provider for a price, from the refresh control.
  Future<void> refreshQuote() => _fetchQuote(_requestGeneration);

  Future<void> _fetchQuote(int generation) async {
    final current = snapshot;
    if (current == null || !canFetchQuotes) return;
    // Only one request per company on screen. A different company supersedes
    // rather than being turned away, which is what a single flag did.
    if (_quotingGeneration == generation) return;

    _quotingGeneration = generation;
    _quoteFailure = null;
    notifyListeners();

    try {
      // The filer's common share, whichever of its symbols was opened: the
      // price is stored per filer and multiplied by the common share count.
      final quoted = await _quoteRepo.quoteFor(
        _directory.quoteSymbolFor(current.company),
      );
      if (generation != _requestGeneration) return;
      _showPrice(quoted);
      await _priceRepo.save(current.company.cik, quoted);
    } on QuoteException catch (error) {
      if (generation != _requestGeneration) return;
      logWarning(() => 'Quote for ${current.company.ticker} failed: $error');
      // The stored price stays on screen: a failed refresh is not a reason to
      // throw away the last price known.
      _quoteFailure = error.failure;
    } finally {
      // Only if a newer request has not already claimed the slot.
      if (_quotingGeneration == generation) {
        _quotingGeneration = null;
        notifyListeners();
      }
    }
  }

  /// A stored price is refetched when it is absent, older than
  /// [quoteFreshness], or was typed rather than quoted — a real quote beats a
  /// guess, and the user can always type over it again.
  bool _isStale(Quote? stored) {
    if (!canFetchQuotes) return false;
    if (stored == null || !stored.isQuoted) return true;
    return DateTime.now().difference(stored.asOf) > quoteFreshness;
  }

  void _showPrice(Quote? price) {
    _quote = price;
  }

  /// Guards against a slow first request overwriting a newer one's result.
  int _requestGeneration = 0;

  /// Looks up [ticker].
  Future<void> search(String ticker) async {
    final symbol = ticker.trim().toUpperCase();
    if (symbol.isEmpty) return;

    final generation = ++_requestGeneration;
    _setState(SnapshotLoading(symbol));

    try {
      final snapshot = await _secRepo.fetchSnapshot(symbol);
      if (generation != _requestGeneration) return;
      _rememberTicker(symbol);
      // The open tab is deliberately left where it is. Companies are read one
      // after another with the same question in mind, and re-picking the same
      // tab for each of them was the cost of starting every one on the
      // overview.
      // Cleared before the figures appear: until this company's own price is
      // read back, the last company's would value these figures, and its
      // verdict would flash up on the tile and the valuation tab.
      _quote = null;
      // Cleared, unlike the tab: last company's news says nothing about this
      // one, and it is a minute of work nobody asked for yet.
      _events = const [];
      _eventsFailure = null;
      _eventsState = EventsState.idle;
      _insightStates.clear();
      _insightAnswers.clear();
      _insightFailures.clear();
      _insightGeneratedAt.clear();
      _frameworkAnswers.clear();
      _frameworkSources.clear();
      _frameworkGeneratedAt.clear();
      _frameworkFailures.clear();
      _focusedFrameworkQuestion = FrameworkQuestion.growth;
      _setState(SnapshotLoaded(snapshot));
      // Whatever a model has already said about this company, straight back on
      // screen: it cost a minute each to get and nothing about it has gone
      // stale in the time it took to open the company again.
      unawaited(_restoreNotes(snapshot.company.cik, generation));
      await _restorePrice(snapshot.company.cik, generation);
    } on SecException catch (error) {
      if (generation != _requestGeneration) return;
      logWarning(() => 'Snapshot for $symbol failed: $error');
      _setState(SnapshotFailed(ticker: symbol, failure: error.failure));
    }
  }

  /// Reads the open company's figures again, after an update has replaced
  /// them under it.
  ///
  /// Quietly, unlike [search]: no loading state, nothing cleared. The reader
  /// is in the middle of the report, and what a model said about the company
  /// and the price they typed are still theirs — only the figures moved. If
  /// they open another company while this is reading, theirs wins.
  Future<void> reloadFigures() async {
    final ticker = snapshot?.company.ticker;
    if (ticker == null) return;
    final generation = _requestGeneration;
    try {
      final fresh = await _secRepo.fetchSnapshot(ticker);
      if (generation != _requestGeneration) return;
      _setState(SnapshotLoaded(fresh));
    } on SecException catch (error) {
      // Gone from the new archive, most likely. What was on screen is still
      // true of the archive it came from, so it stays.
      logWarning(() => 'Could not reread $ticker after an update: $error');
    }
  }

  /// Re-runs the search that failed, from the error state's retry button.
  Future<void> retry() async {
    final current = _state;
    if (current is SnapshotFailed) return search(current.ticker);
  }

  FrameworkQuestion _focusedFrameworkQuestion = FrameworkQuestion.growth;

  /// The question currently focused in carousel mode or collapsed vertical pane mode.
  FrameworkQuestion get focusedFrameworkQuestion => _focusedFrameworkQuestion;
  FrameworkQuestion get carouselQuestion => _focusedFrameworkQuestion;

  void selectFocusedFrameworkQuestion(FrameworkQuestion question) {
    if (_focusedFrameworkQuestion == question) return;
    _focusedFrameworkQuestion = question;
    notifyListeners();
  }

  void selectCarouselQuestion(FrameworkQuestion question) =>
      selectFocusedFrameworkQuestion(question);

  void nextCarouselQuestion() {
    final nextIndex = (_focusedFrameworkQuestion.index + 1).clamp(
      0,
      FrameworkQuestion.values.length - 1,
    );
    selectFocusedFrameworkQuestion(FrameworkQuestion.values[nextIndex]);
  }

  void previousCarouselQuestion() {
    final prevIndex = (_focusedFrameworkQuestion.index - 1).clamp(
      0,
      FrameworkQuestion.values.length - 1,
    );
    selectFocusedFrameworkQuestion(FrameworkQuestion.values[prevIndex]);
  }

  /// Whether the vertical pane layout shows only the selected question's answer
  /// (collapsed mode) or the full list of answers (expanded mode).
  bool get isFrameworkVerticalCollapsed =>
      _settingsRepo.frameworkVerticalCollapsed;

  Future<void> toggleFrameworkVerticalCollapsed() async {
    await setFrameworkVerticalCollapsed(!isFrameworkVerticalCollapsed);
  }

  Future<void> setFrameworkVerticalCollapsed(bool value) async {
    if (value == isFrameworkVerticalCollapsed) return;
    await _settingsRepo.setFrameworkVerticalCollapsed(value);
    notifyListeners();
  }

  /// The active layout preference for the 7 questions Framework tab.
  FrameworkLayout get frameworkLayout => _settingsRepo.frameworkLayout;

  Future<void> selectFrameworkLayout(FrameworkLayout layout) async {
    if (layout == frameworkLayout) return;
    await _settingsRepo.setFrameworkLayout(layout);
    notifyListeners();
  }

  /// Whether the seven questions scorecard is pinned to the top in list layout.
  bool get isFrameworkListSticky => _settingsRepo.frameworkListSticky;

  Future<void> setFrameworkListSticky(bool value) async {
    if (value == isFrameworkListSticky) return;
    await _settingsRepo.setFrameworkListSticky(value);
    notifyListeners();
  }

  Future<void> toggleFrameworkListSticky() =>
      setFrameworkListSticky(!isFrameworkListSticky);

  void _rememberTicker(String ticker) {
    final recent = [
      ticker,
      ...recentTickers.where((known) => known != ticker),
    ].take(maxRecentTickers).toList();
    unawaited(_settingsRepo.setRecentTickers(recent));
  }

  void _setState(SnapshotState state) {
    _state = state;
    notifyListeners();
  }
}

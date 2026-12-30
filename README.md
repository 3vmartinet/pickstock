# PickStock

A quick pre-investment sanity check on any US-listed company, sourced from SEC
EDGAR's XBRL *company facts*: revenue growth, profitability, free cash flow, and
whether the company holds more cash than debt — for the last ten fiscal years.

Enter a ticker, get a report. After the initial download the filings are local
and need no network. A free Finnhub key adds live share prices for the valuation
— without one, the price is typed in and everything else works unchanged.

## What it shows

The report has four tabs — **Overview**, **Valuation**, **Expectations** and
**Framework** — under a fixed company header. In one column it ran to 3,445 pixels once a price arrived: nearly four
screens on a laptop, with the figures table below all of it, and the whole page
growing by 2,220 pixels the moment a quote landed.

The valuation is what made it unreadable, so that is what moved. The filings —
sanity checks, highlights and the history table — are a fixed 1,174 pixels and
stay together on the overview, where the table sits with the summary of it. The
valuation grows from 424 to 2,331 pixels when a price lands and no longer drags
anything with it. The growth it implies is a separate question from the band it
is measured against, so it has a tab of its own — 674 pixels, and readable.

The company header and the tab bar are **pinned**: only the tab's content
scrolls under them, so the name of what you are reading and the way to the other
tab are always on screen.

The tab bar uses `Tabs` with `expand`, so the two share the available width. The
underlined `TabList` sizes each tab to its content, which ran past the right
edge of a narrow window — unreachable, with nothing to say there was more.

| Block | Tab | Content |
| --- | --- | --- |
| Sanity check | Overview | Three yes/no questions about the most recent fiscal year: revenue growing, profitable, more cash than debt. |
| Highlights | Overview | Revenue, net income, free cash flow and net debt/(cash) for the latest year, each with its year-over-year move. |
| History | Overview | **Annual** or **Quarterly**, chosen with a tab: up to ten fiscal years or the last eight quarters, line by line. An eight-column table where all of it fits, one card per period below that. Sortable, newest first by default. |
| Valuation | Valuation | Whether the price is above or below the range the filings support, with the multiples, the cash stream and the growth premium behind it, plus P/E, EV/FCF, FCF yield, PEG and P/S. |
| What the price is asking | Expectations | The growth rate the current price requires, solved out of a reverse DCF, set against the growth the company has actually delivered. |
| How this was worked out | Valuation | The same valuation as a seven-step worked example in plain words, with the company's own numbers in it, beside the cards it explains. |
| Seven questions | Framework | A screening framework: growth, moat, management, margins, cash, risk and timing, each Yes, No or Unclear. Growth, margins, cash and timing are settled by rules over the filings (and risk failed by one where the debt is beyond the cash flow), with the local model's cited research beside them; moat and management are the model's. One No means move on; seven Yeses offer the watchlist. |
| All tickers | — | The whole EDGAR directory, filterable by symbol or company name, narrowed by revenue growth, cash generation, cash against debt and verdict, and **sortable** by name, by growth or by upside to the fair range; picking one loads its report. |
| Undervalued scans | — | A background run that prices every filtered company and reports those trading below the bottom of their fair range, most upside first. |
| Watchlists | — | Named, colour-coded lists of companies. Star one for the built-in list, or put it in as many of your own as you like, then narrow the directory to a list. |

## Platforms

macOS and Linux. The stack (drift/SQLite) also covers Android and iOS, so
`flutter create --platforms=android,ios .` is all those would need. **Web is not
supported** — the browser cannot call EDGAR at all (no CORS headers, and a
required `User-Agent` that scripts are forbidden to set), and a 1.4 GB bulk
ingest has no place in a tab.

## Data: one download, then local

Everything the app reports comes from SEC's bulk archive:

* `companyfacts.zip` — **1.4 GB**, about 20,300 filers, ~19 GB of JSON once
  expanded.
* Streamed to a temp file, read one entry at a time, parsed, and written into a
  local SQLite database. The archive is deleted afterwards.
* One request instead of twenty thousand, which is what SEC's fair-use guidance
  ([10 requests/second](https://www.sec.gov/search-filings/edgar-search-assistance/accessing-edgar-data))
  asks for.

The ingest also fetches `company_tickers.json` (795 KB) first, because the bulk
archive carries **no ticker symbols at all** — its payloads hold only `cik`,
`entityName` and `facts`, and its files are named by CIK. That mapping is stored
in the database alongside the figures, so nothing is bundled with the app and
the symbol list is as current as the last ingest. `submissions.zip` is the only
bulk file that carries tickers, and at 1.5 GB it is a poor trade for 795 KB.

So the first run fetches, in this order:

1. the **ticker directory** (795 KB) — symbols, which the archive has none of;
2. the **industry codes** — up to four quarterly data sets, ~60 MB each;
3. the **bulk archive** (1.4 GB), streamed to disk;
4. then loads it all into SQLite.

Three counts appear in the app and they measure different populations, which is
worth keeping straight:

| Count | What it is |
| --- | --- |
| ~20,300 | Filers in the archive — every entity with XBRL facts |
| ~13,600 | Those stored, being the ones with at least one usable fiscal year |
| 10,391 | Ticker symbols in SEC's directory |
| ~8,000 | Distinct companies behind those tickers (`BRK-A` and `BRK-B` share one) |
| ~5,000 | Both tickered and holding figures — what a report can be opened for |

The ingest counts filers, because that is what it reads; the directory counts
tickers, because that is what you search. The labels say which.

Roughly 1.7 GB, once. After that the only network call is one HEAD
request per launch — SEC serves the archive with a `Last-Modified` header, so the
date of the loaded archive is stored with the ingest and compared against the
published one. An **Update available** button appears only when SEC has actually
rebuilt it; the archive changes every few days at most, and a permanently
visible refresh invites a pointless 1.4 GB download. With *Download updates
automatically* on (the default — see [Settings](#settings)) that download
starts by itself and the button goes straight to offering the load — or,
with *Apply updates automatically* also on (it is off unless turned on), the
load starts by itself too.

The first download is a **blocking full-screen step** — there is no ticker
directory to search and no figures to report without it.

**A refresh never blocks.** Both of its steps run behind a working app: the
download touches no table, and the load fills *copies* of the five tables it
replaces — `tickers_next`, `companies_next`, `fiscal_years_next`,
`fiscal_quarters_next`, `trailing_years_next` — which take the live tables'
place in one transaction when every company is in. Until then the app reads
the figures it had; after it, the new ones, all at once; never a mixture and never nothing. The load
used to shut the app because it began by clearing the tables, which it never
needed to: of its four minutes, writing the rows takes under a second and the
rest is parsing 19 GB of JSON on background isolates. Measured on a full
database, filling the copies and swapping them in took 388 ms.

Why copies inside the same file, rather than a second database swapped in
whole, or rows updated in place:

| | A/B database files | **Shadow tables** (chosen) | In-place updates |
| --- | --- | --- | --- |
| Mid-load reads | Old data | Old data, consistent | A mix of two archives |
| Switch-over | Reopen the connection | One transaction | None — it drifts for minutes |
| Failure | Old file intact | Copies dropped, data intact | Half-updated, no rollback |
| Lists, notes, prices, settings | Share the file: split or copy | Untouched | Untouched |

The copies are made from the live tables' own definitions, so a migration's new
column is in them without anyone remembering; their foreign keys point at
`companies_next`, or a company new in the archive would be refused, and the
rename points them back. A load that fails drops its copies and leaves the
download staged, so *Update failed* loads again rather than fetching 1.4 GB a
second time; copies left by a load the app was closed during are dropped at the
next start. When the swap lands, the list and the open report re-read their
figures quietly, keeping what a model said and the price that was typed.

The panel shows a large progress ring with the percentage counting up, the four
stages as a live timeline (ticked when done, pulsing when running, dimmed until
reached), and the figures for the running stage — what is done, current
throughput, time remaining — each in its own column under a heading that does
not move. Three changing numbers on one line shoved each other sideways as they
updated; equal columns and a placeholder for a value not yet measured keep
everything still. Before the download starts the same stage list is
shown inert, so the shape of the job is clear before committing to it.

Only the archive is essential. A missing quarterly data set is skipped rather
than failing the ingest — sectors are a nice-to-have, the figures are not.

Loading is the slow stage — roughly two minutes of JSON decoding for 19 GB —
so it runs on background isolates, a slice of filers at a time, and the entry
count is read from the archive's central directory up front so the bar shows a
true fraction rather than a spinner.

### Browsing and ranking the directory

The ticker list **is the app's main screen** — there is no separate search
screen, because the filter above the list is the search and the list is its
results. It is a **master–detail** view above 1000px: the list on the left, the
selected company's report on the right, so switching company swaps only the
report. The divider drags — between 260px and 900px — so widening the list fits
more tile columns without giving up the report beside it. Below the breakpoint
the list takes the whole window and picking a company returns to the report.

A **sector row** filters by industry. SEC classifies filers with Standard
Industrial Classification codes — the only category it publishes — exposed per
filer in `submissions`, and in bulk in the quarterly
[financial statement data sets](https://www.sec.gov/data-research/sec-markets-data/financial-statement-data-sets).
The ingest pulls the four most recent quarters (~60 MB each) rather than the
only other bulk file that carries SIC, `submissions.zip`, at 1.5 GB. SIC has
some 440 codes at a granularity a filter row cannot use
("Semiconductors & Related Devices"), so `SicSector` groups them into twelve
recognisable sectors; against real data that classifies **96.7%** of filers, and
the rest — agriculture, public administration — simply match no chip. The row
hides itself when nothing is classified, which is what an older database looks
like until the next ingest.

Tiles are twice as wide as tall: symbol over company name on the left, and the
ranked figure on the right so it lines up down the edge for comparison rather
than sitting under each name. It is filterable by symbol or company name and
sortable by:

| Ordering | Ranks by |
| --- | --- |
| Name | The company name, case-insensitively |
| Revenue growth, fastest first | The annual rate over the revenue filter's window, or the latest year with no filter on |
| Free cash flow growth, 1 year | Free cash flow against the year before |
| Upside to fair low / fair high | How far the price is from that end of the fair range, largest or smallest first |

Each tile shows the figure it is ranked on — the growth rate, or the latest
revenue when the list is alphabetical; under an upside ordering a tag beside
the verdict says the upside it is ranked by. Upsides are known only once the
list has priced a company, so those not priced yet, or that cannot be valued,
sit at the end in either direction. Ordering, filters and scroll position
survive opening a company and coming back.

Which companies are in the list is the filters' business, not the ordering's.
Beside the sector row:

| Filter | Keeps |
| --- | --- |
| Revenue growth | Revenue growing on average over 1, 2, 3, 5 or 10 years, or rising in every year of 2, 3, 5 or 10 |
| Cash generative | Free cash flow positive in the latest year, or 2, 3, 5 or 10 years running |
| Cash to debt | Cash covering debt 1×, 2×, 3× or 5× over, or anything from 1× to 10× on a slider; a company owing nothing passes at every multiple |
| Verdict | Undervalued, fairly valued or overvalued, as the tiles mark them; absent with neither a Finnhub nor a Massive key, since nothing could be priced |

Revenue growth used to be offered as an ordering per window, which made the
sort control the place to ask "which companies grew" — a filtering question
put to a control that cannot filter. Ranking by revenue growth now ranks over
the filter's window, so the figure on each tile is the one the filter tested.

The search field sits flush left above the list and filters on symbol or company
name. There is no submit button and no suggestion dropdown: the list is the
result set, and enter opens whatever is at the top of it. Below the master–detail
breakpoint a company gets its own screen, reached by tapping a tile and left via
the back arrow.

Multi-year windows are **compound annual growth rates**, not the arithmetic mean
of each year's growth: doubling over three years reads as 26% a year rather than
33%, which is the standard measure and is not thrown off by one spiky year.

A rate is only quoted where it means something:

* Both ends of the window must be present, and beyond one year both must be
  positive — there is no real annual rate from a loss to a profit.
* The base must clear `minimumGrowthBase` (currently $1m). A shell company going
  from $8,000 of revenue to $97m is arithmetically a 10,000% annual rate and
  tells you nothing; without the floor those companies head every ranking.

The **rising** windows ask a stricter question: revenue higher than the year
before it in *every* year of the window, over 2, 3, 5 or 10 years. A dip
breaks the run, and so does a missing year — a gap in the filings is not read
through. Companies that fail leave the list rather than sorting last, and
ranked by revenue growth the ones that qualify are ordered among themselves by
the annual rate over the same window, so steady compounders lead rather than
one lucky year.

* The window ends at the company's **latest fiscal year** — the same one the
  report headlines — not the latest year that happens to carry a figure, so the
  list and the report never disagree about which year they are talking about.

Companies that cannot be ranked sort last and show `—`. Growth is computed in
SQL, once per ordering, because ranking ten thousand companies otherwise means
pulling every fiscal year they have into memory.

### The largest companies, by sector and size

Until a company is picked, the right-hand side shows the companies opened last
and the largest by market value: ten overall, then up to ten in each sector, for
the company size picked in the **tabs** above the sectors.

| Size | Market value |
| --- | --- |
| Mega cap | $40B or more |
| Large cap | $10B to $40B |
| Mid cap | $3B to $10B |
| Small cap | over $1B, below $3B |
| Micro cap | $1B or less |

A value on a boundary belongs to the larger size, except $1B, which is micro.
The exact value decides, not the rounded one shown. A sector with nobody of the
picked size is left out, and each bar measures a company against the largest **of
its sector and size**. The app starts on the mega caps and keeps the size picked
until it is closed.

A row of **sector buttons** scrolls to a sector without hiding the others, and
moves the keyboard's focus there too, so Tab goes on with that sector.

Every company whose market value is known is ranked in its sector, at the latest
price known, however old; it also needs a filing from the last three years, and
commodity trusts are left out. That asks for no quote: prices are requested only for the
largest companies by earnings, cash flow and revenue, about 180 of them. So the
smaller sizes fill up once [the day's closes](#a-price-for-every-company-once-a-day)
are loaded; without them they show only what has been priced so far. A price
saved anywhere in the app moves its company to the right size at once.

### Valuation: the one number that is not in EDGAR

EDGAR files financial statements, not quotes, so the share price comes from
[Finnhub](https://finnhub.io) — the only part of PickStock that talks to a
commercial provider, and the only part that needs a key.

**The key is not in this repository.** Copy `env.example.json` to `env.json`,
paste a key, and it reaches the app through `--dart-define-from-file=env.json`
(already wired into every entry in `.vscode/launch.json`). `env.json` is
gitignored. Without a key nothing is quoted and everything else works
unchanged: the price is the stored one — the day's close where a
[Massive key](#a-price-for-every-company-once-a-day) is built in, otherwise
the one typed in.

Two things about the free tier, both confirmed against the live endpoint rather
than the documentation:

* **60 calls a minute**, reported in the `x-ratelimit-limit`/`-remaining`
  headers, and 429 beyond it — verified by walking into the wall at call 56.
  `FinnhubQuoteRepo` tracks the budget locally and refuses before asking, so a
  burst of report views cannot get the key throttled.
* **A symbol it does not cover answers `{"c":0}`**, not an error. Zero is read
  as "no price" rather than as free.

Share classes are spelled differently at each end: EDGAR writes `BRK-A`,
Finnhub quotes `BRK.A`. The hyphen is translated on the way out.

**A filer is quoted under its common share**, whichever of its symbols is on
screen. SEC lists a filer's preferred shares, notes and warrants beside its
stock under the same CIK — Bank of America seventeen times — and the
directory shows each filer once, under the first symbol SEC lists that is not
one of those. The price is stored per filer and multiplied by the common
share count, so a tile or a search for `OPENW` asks for `OPEN`'s price:
Opendoor's warrant, at 3.5 cents, once read as the company's share price and
made it 32,000% undervalued. Quotes an earlier build stored under the wrong
symbol are dropped once, the first time a build that does this opens the
database; typed prices stay.

A fetched price is stored per company and reused for 15 minutes, so clicking
between companies does not spend the budget and the report still opens with a
price when the network is down.

The price lives in the fair-value gauge rather than in a field of its own: it is
the `Price today` mark, with a refresh control and an explanation beside the
heading, and its provenance in the slot the bounds use for their percentages —
`Last quote · 31 Aug 14:20` rather than passed off as live. Clicking the price
opens an editor to type one, marked `Your price`, because you may know something
the provider does not or simply want to ask what if. Where there is no price at
all the section says why the quote failed and offers the same editor, since the
gauge that normally carries both does not exist yet.

Everything else comes out of the filings:

| Figure | How |
| --- | --- |
| Market value | price × shares outstanding (`dei:EntityCommonStockSharesOutstanding` from the newest filing's cover, falling back to `us-gaap:CommonStockSharesOutstanding`; with no cover count at all, the diluted average from the newest 10-Q, then the fiscal year's); **Unknown** where the price is for a depositary share, see [below](#share-counts-that-do-not-fit-the-price) |
| Enterprise value | market value + net debt: what an acquirer pays for the whole business, reported as context rather than used in the band; **Unknown** where the debt is |
| Earnings per share | net income ÷ diluted weighted-average shares, the divisor the company itself reports against |
| Stream | The median free cash flow margin after stock pay over up to ten years, applied to the latest revenue (the twelve months to the newest 10-Q where it is newer than the 10-K) — net income where there is no positive cash stream — brought down to the listed shares' stake in the group |
| Multiple | One discounted cash flow, run on a unit of that stream at a fixed 9% required return, a point either side of it for the band, paying for the typical growth of revenue *per share* over the last five changes, held between −10% and +15% |
| Balance sheet | As at the newest 10-Q where that is newer than the 10-K. Net cash is added; debt beyond three years of the stream is taken off. The rest of the debt is already paid for out of a cash flow that is after interest. Where the cash and debt are not on file nothing is added or taken off, and the worked example says so rather than showing $0 |
| Margin of safety | The low end of the band is 30% below the arithmetic. A price has to clear that before the company is called undervalued |
| Not covered | Banks, insurers, lenders, brokers and REITs: their cash flow says nothing about what they earn, and the report says so rather than producing a band |

Each of those is the correction to a way the band was wrong against the
directory, measured on five hundred priced companies. One year of cash flow
valued Coca-Cola at $19–26 after a one-off tax deposit. A rate built from each
company's beta — the betas on file ran from 0.08 to 6.75 — moved a flat
business between 7 and 19 years of its cash and decided the verdict more than
the company did. Revenue growth credited up to 30% bought Micron 44 years of a
cyclical peak, and growth bought with printed shares paid Realty Income for
dilution. A floor at zero growth and no balance sheet made AT&T, Verizon and
Comcast the cheapest large companies in America. A band a point of return wide
called a third of the directory undervalued and a third of those by more than
100%. And a bank's operating cash flow is a number about its deposits, not its
earnings — JPMorgan's was −$148B.

The band is drawn to scale with the price marked on it, and each bound carries
its own distance from the price — `Range low $93.67, +134.2%` beside `Range
high $133.61, +234.0%`. A single percentage to the midpoint of the range read
as precision it did not have: the midpoint is not something the arithmetic
produces, and it left the reader to work out which bound the number referred
to. The figures under the bar run in value order, so they read left to right in
the same order as the marks above them.

The verdict is where the price falls: below the range is **undervalued**, inside
it **fairly valued**, above it **overvalued**. A company that reports neither a
profit nor free cash flow **cannot be valued** and says so rather than producing
a number; one whose excess debt exceeds the range's own valuation of it bottoms
out at zero; a bank, insurer or REIT is **not covered**.

This is a heuristic, and the report shows its working on purpose — the
multiples, the stream they are struck against and the premium are all on the
card, so the number can be argued with rather than trusted. The five supporting
ratios are there for the same reason: each is coloured by where it falls, and
left blank rather than made meaningless where it cannot be struck (P/E at a
loss, for instance).

`test/live_quote_test.dart` hits Finnhub for real and is skipped unless a key is
built in:

```sh
flutter test --dart-define-from-file=env.json test/live_quote_test.dart
```

### Reading around the figures

A model on this machine can search the web and comment on the company in front
of you. Two halves, deliberately: `gemma4:12b-mlx` runs locally through Ollama,
so nothing about the company you are looking at leaves the machine except the
search terms the model itself chooses, while the searching is done by a search
service — a local model has no way to reach the web on its own.

**The search is local first.** Where the reader runs a
[SearXNG](https://docs.searxng.org) server on this machine (by default at
`http://localhost:8888`), searches go to it, since it has no quota; Ollama's
hosted search is the fallback when it fails or finds nothing, and the only
search when no local server is set up. Pages are read on this machine through
Ollama first and locally where Ollama cannot or will not read them. *Set up
unlimited search* in the [settings](#settings) walks through starting the
server — a container app, one command to paste — and switches to it once it
answers. A hosted search that answers `429` is left alone for as long as its
`Retry-After` says (an hour when it does not say), so the local server answers
on its own until then.

`OLLAMA_API_KEY` reaches the app the same way the Finnhub key does, through
`--dart-define-from-file=env.json`. `OLLAMA_HOST` and `OLLAMA_MODEL` are defines
too, since which models are pulled is a property of the machine rather than of
the app. With neither a key nor a local search server the feature reports
itself unavailable; so does a machine with no Ollama server listening or
without the model pulled, which is checked rather than assumed.

The model is handed the first 4,000 characters of each page. Ollama's own note
is that a search returns thousands of tokens a page, and five whole pages is a
prompt a 12B model spends minutes re-reading on every round of its loop — a
question that answered in 31 seconds trimmed took past four minutes whole. The
page is still kept unabridged for the reader, who is not the one paying for it.

```sh
flutter test --dart-define-from-file=env.json test/live_research_test.dart
```

Proves the key arrives, that the hosted search answers the shape the parser
expects, and that the local model actually calls the tools rather than answering
from memory. Skipped without a key, and the model tests skip themselves if
nothing is listening. The local-first path — SearXNG, the fallback to the
hosted search and the rest after a `429` — has no live test; it is covered
against stubbed servers in `test/local_search_test.dart`.

### A price for every company, once a day

A quote a company at a time is what Finnhub offers for free, and at sixty a
minute that is forty minutes for the directory: a verdict on every tile, a
sort of the whole list by upside and a scan that finishes while you watch
were out of reach. [Massive](https://massive.com) (formerly Polygon) offers
the other shape for free: **every US stock's closing price in one request**,
through its grouped daily bars, on a plan limited to five requests a minute
and end-of-day data. One request a day is all this needs.

`MASSIVE_API_KEY` reaches the app the way the Finnhub key does. With it,
`BulkPriceRefresh` asks for the latest closes behind a working app once the
directory has loaded — on launch, at most once every six hours, and an open
session looks every hour for whether six hours have passed, so one left open
overnight picks up the new trading day without a relaunch — and stores each against its filer under the
common share, exactly as a Finnhub quote is stored. After an ingest it asks
again even inside the six hours, so filers new to the directory get a price
at once. A price the reader typed is left alone, and so is a quote stamped
after the close's trading day — a live price fetched this morning is newer
than yesterday's close. From then on the **tiles judge from the stored
close** without a quote each, the **scan values from it** and finishes in
seconds rather than three quarters of an hour, and the **largest-by-value
rankings** read it too: a stored close is never re-quoted there, Finnhub is
asked only about one of the largest companies by earnings, cash flow and
revenue that has no stored price, and the rankings re-sort themselves when the day's closes land. Their market value uses the
valuation's share count — the cover count, then the newest 10-Q's diluted
count, then the year's — so a filer with no cover count that has split since
its 10-K is sized right. Opening a company still asks Finnhub for a live
price, because a report is about now and a screen is about the day.

Two things about the free plan, from its own documentation: a day's bars are
served only **after midnight Eastern**, so the request starts from yesterday
and walks back until a day answers — a 403 is a day not yet released, an
empty day is a weekend or a holiday — and the provider spells a share class
with a dot where SEC writes a hyphen, so `BRK-A` is looked up as `BRK.A`.
Without the key nothing changes: tiles and scans quote one at a time as
before.

### The seven-question framework

A filter meant to rule a company out fast, rather than to find winners: seven
questions, asked in order, where a single **No** means move on and only seven
**Yes**es earn a place on a watchlist.

| # | Question | From the filings, beside the answer |
| --- | --- | --- |
| 1 | Is the business growing? | Revenue by year, latest-year change, 3- and 5-year annual rates |
| 2 | Can they defend their position? | Gross and operating margin, return on equity |
| 3 | Is management competent? | Share count change, cash returned to owners, stock pay, return on equity |
| 4 | Are margins improving or declining? | Gross and operating margin by year, the year's write-down and the margin before it, operating margin's 3-year move |
| 5 | What's the cash situation? | Free cash flow by year, operating cash flow against profit, net debt |
| 6 | What's the risk? | The year's write-down and the margin before it, net debt, years of free cash flow to repay it, interest cover |
| 7 | Is the timing right? | Price today against the fair range the valuation tab works out |

**What the filings can settle, they settle.** Four of the questions are about
figures the app already holds, and a 12B model asked whether revenue that grew
7% a year is growing will say yes nearly always and no now and then. A verdict
that changes from run to run is not a screen, so those four are rules over the
filings, and the model's answer to them is kept as its research notes beside
the rule's verdict, its own verdict with them. Where the model read it
differently from the filings as they read today, the card says so — so the
line comes and goes as a new year or a new price moves the rule.

| Question | Yes | No | Left to the model |
| --- | --- | --- | --- |
| Growth | Revenue up more than 2% a year over three years and the latest year not down 5% | 2% a year or less, or a weak trend the latest year reverses | A one-year fall of 25%, as often a business sold as a decline |
| Margins | Operating and gross margin (before write-downs) within a point of three years ago or higher | Either down 3 points or more | Banks, insurers, REITs; no operating income tagged |
| Cash | Operating cash flow positive every year for three, free cash flow positive, at least 0.8× profit | Two negative years, negative free cash flow, or under 0.5× profit | Banks, insurers, REITs |
| Risk | Never: the filings cannot say nothing else threatens it | Net debt with neither profit nor spare cash; interest cover under 1.5× with no spare cash; debt over 8 years of spare cash *and* over 5× profit before depreciation | Everything else, and carmakers and machinery makers whose lending arms the filings consolidate |
| Timing | Price below the fair-value band | Price above it | Nothing: within the band, or no price, is Unclear, and the model is not asked |

Moat and management are not in a filing, and stay the model's. Measured on 346
valued filers in November 2026, the risk rule fails 19 (Albertsons, American
Airlines, Sunoco, Skydance and loss-makers carrying debt). Interest cover alone
failed Ford and General Motors on their lending arms' interest, and debt over
cash flow alone failed Amazon at twelve years against 1.1× its operating
profit, which is why each test takes two measures.

The rule's verdict is what is filed, but neither the report nor the list's
tiles count the filed verdicts: both settle every question live, against the
filings and the price as they are now, through the same function, so a tile
counts what its report shows. The tiles use the stored price, or the report's
own while the company is open in it. A new price or a new year moves a
verdict without asking the model again, and where the filings no longer
settle a question, both fall back to the model's own verdict.

**One task, seven steps.** A single press queues one row in the jobs list,
which reports how far through it is (`Answering 3 of 7…`); timing is filed
from the band without a step of the model's. The questions run in order and
each answer lands on the tab as it arrives; a question can be asked again on
its own from its card. A missing server, model or key fails the rest at once
rather than waiting out six timeouts — though timing, which needs no model,
is still filed, so a run that stops early still leaves a note and a tile; any
other failure skips to the next question. As with the other questions, a finished row is the way back:
opening it shows the company on the Framework tab with the scorecard marked.

**Reading questions must read.** Every question the model is asked but cash
is answered from the web, and the 12B model given the filings would sometimes answer from those
alone. A reply that read nothing is sent back once with an instruction to
search. If every search it tries is **refused** — Ollama's hosted search rate
limits, and a day of live test runs was enough to hit it — the question fails
with that reason and the rest of the run stops, rather than six answers
written from the brief that read exactly like researched ones. The limit is
metered over a window, not only a total: after a day of live runs the service
answered `429` with `Retry-After: 7150` — two hours — with allowance still
showing. The header is read, and the card says when to come back ("rate
limited until about 18:40") rather than "in a few minutes".

**Where a point came from** is shown on each: the page it cites, *Filings* only
when it quotes a figure actually in the brief (allowing for rounding and
billions), and *Model's reading* otherwise. The model is told to cite page 0
for the filings and uses it for anything it read nowhere — Crocs' risk answer
credited "geopolitical and trade tensions" to filings that say nothing of the
kind.

**Three verdicts, not two.** The model may answer **Unclear** — a management
record it cannot find is not evidence of bad management, and forcing a No would
read exactly like a finding. Unclear still keeps a company off the watchlist.

**Two passes per question**, for the reason the news takes two: the first lets
the model search and read with the filings as its system message; the second
hands back the filings, the verdict rule and the pages read, numbered, and asks
for `{"verdict","headline","explanation","points":[{"text","source"}]}`. Pages
are cited by number rather than by URL, because a 12B model asked to copy a
link will now and then improve it; a number out of range is dropped, as is any
URL the search never returned. Answers are filed as JSON in `research_notes`
under `framework.<question>`, so they survive a restart like the insights do.

Every prompt quotes the company's own figures — six years of revenue, gross
and operating profit, cash flow, debt, buybacks and share count — so the model
argues from the filings and searches for what they cannot say. Against
`gemma4:12b-mlx` each question takes 20 to 70 seconds and one to three
searches.

**Restatements.** A year whose revenue is more than a quarter below the year
before is flagged in the brief as possibly a business sold or discontinued,
with the years after restated to exclude it, and the growth rule says to judge
the business that remains. AppLovin is why: it sold its apps business in 2025,
its latest 10-K restates FY2023 onwards without it, and FY2023 reads 34.6%
below FY2022 — the fastest grower in the directory, shown shrinking by a third.

**Gross profit** is read for question 4: `GrossProfit` where tagged, otherwise
revenue less `CostOfRevenue` / `CostOfGoodsAndServicesSold` / `CostOfGoodsSold`,
and dropped where it would exceed revenue. It is the less dependable margin —
Alphabet and Ford do not tag it — so it is shown beside the operating margin,
never instead of it; where neither concept is tagged the model is told to find
it on the web. Adding it bumped the extractor version, so the first launch after
upgrading re-runs the ingest.

**Write-downs are read from the filings** — `AssetImpairmentCharges` or
`GoodwillAndIntangibleAssetImpairment` as a total, `GoodwillImpairmentLoss` and
the intangible impairment concepts as parts, taking the larger of the two and
never their sum, since Crocs tags all three. Each question is asked on its own,
and before this they disagreed about the same year: Crocs' FY2025 operating
margin is 3.7% as filed and 22.0% before the $738.1M it wrote off HEYDUDE, and
the margins question called it a one-off on what it found on the web while the
risk question called it a collapse. Now the brief states the write-down and
the margin before it as a fact every question shares, and the cash and risk
rules say a charge already booked is history: risk is asked what could cause
the next one instead.

Saying so was not enough for a 12B model: told the 3.7% was a write-down, it
went on calling it a collapse — on risk, then on timing once risk was told. So
in a year with a write-down the brief quotes only the margin before it, with
the operating income as filed in money but no margin after the charge to
anchor on. With that, every Crocs answer agrees on 22.0%. (Timing has since
stopped being asked of the model at all: it is the price against the band.)

The distilling pass is asked twice before a question is given up on: now and
then the model replies with something other than the JSON asked for, usually by
copying a quoted word into a string unescaped, and seconds to ask again beat
throwing away half a minute of reading.

```sh
flutter test --dart-define-from-file=env.json test/live_framework_test.dart
```

Puts the six questions the model is still asked to the local model for Crocs
— timing is left out, as the app leaves it out — and prints each verdict,
proving every answer parses, every kept link is one the search returned, and
the risk answer no longer quotes the write-down's 3.7% as a collapse.

### Settings

**PickStock → Settings…** (⌘,) opens them, as Apple's Human Interface
Guidelines ask: in the app menu rather than as a button in the window, titled
*PickStock Settings* because there is a single pane, and with every change
applied as it is made — no OK, no Apply, only a close button. The item is the
template's own *Preferences…*, renamed and connected: it shipped wired to
nothing. The menu stays native (`MainMenu.xib`) and reaches Flutter over the
`pickstock/app_menu` channel; rebuilding it with `PlatformMenuBar` would have
replaced the system's Edit menu with nothing. The template's `APP_NAME`
placeholders (*About APP_NAME*, *Quit APP_NAME*) now say PickStock.

Linux has no app menu to put them in, so there — and on any platform but
macOS — **Ctrl+,** opens them from anywhere in the app, before anything has
focus, and a gear button beside the theme toggle in the top bar opens them by
mouse; asking again while they are open does not open a second copy.

Flutter draws the app in one window, so the settings open as a dialog over it
rather than a window of their own — the nearest equivalent, leaving whatever
was on screen where it was. Inside, the layout is shadcn's settings form: a
section with a legend and a line on what it governs, then one bordered row per
setting, words on the left and the switch on the right, with the whole row
pressable. There are two sections, *SEC data* and *Research*.

| Setting | Default | What it does |
| --- | --- | --- |
| Download updates automatically | On | When the launch check finds SEC has rebuilt the archive, the 1.4 GB download starts in the background with no press. Loading it still waits for one unless the next setting is on — it runs in the background too, but replaces every figure, so by default it is yours to start. A download an earlier session left staged is not fetched again, and a failed one is not retried behind your back. Turning it on with an update already offered starts that download at once. |
| Apply updates automatically | Off | A downloaded archive is loaded as soon as it is staged, with no press — after a download finishes, and on launch for one an earlier session left staged. Turning it on with an update already staged loads it at once. |
| Auto-fetch business description | On | Opening a company with no business description on file asks the local model for one, unless it has already been found to find nothing. Off, it is fetched only when asked for from its card. |
| Web search | Hosted, where a key is built in | Which search the model reads the web through: Ollama's hosted search, with its usage limit, or — once *Set up unlimited search* has started a [SearXNG](#reading-around-the-figures) server on this machine — that server first, with a switch to go back. The server's address (`http://localhost:8888` by default) is stored with it, and the row checks the server when the settings open, so what it says is true now. |

Stored like the others, as a row in `settings` — only when they differ from
the default, so the default is the absence of one.

### What the app remembers

These survive a restart:

* the **theme**;
* the directory's **ordering** and its filters — the **sector** and the
  industries within it, **revenue growth**, **cash generative**, **cash to
  debt** — and the **chosen list**;
* how wide the **list** was left beside the report;
* the **Framework tab's layout** (list, carousel or side panel), whether the
  side panel shows only the selected answer, and whether the list layout's
  scorecard stays pinned;
* the **ten companies last opened**, which the empty report pane offers back;
* the [settings](#settings) themselves.

They live in a key/value `settings` table — one row per setting, so the next
one is not a migration — and like prices and watchlists they sit out a schema
rebuild.

They are read **once in `main`, before `runApp`**, so every getter on
`SettingsRepo` is synchronous and the view models can seed themselves in their
constructors. A view model that awaited its own initial state would render the
default first and the remembered value a frame later: a flash of the wrong
theme, and a list that reorders itself as you look at it.

Three things are deliberately not remembered. The **search text** is typed
rather than chosen, and reopening the app filtered to `aa` with no memory of
why would be a puzzle. The **verdict filter** rests on share prices, and a list
opening already narrowed to them would start spending the quote budget before
anyone asked it to. A **deleted list** is forgotten rather than restored — the
id is checked against the lists that still exist on the way up, and cleared if
it is gone.

An enum stored by name is read back tolerantly: a value this build no longer has
resets that filter instead of stopping the app from starting.

### Scanning for undervalued companies

The jobs button in the app bar starts a run over whatever the directory is
currently filtered to. It prices each company, values it exactly as the report
tab does, and keeps the ones trading below the bottom of their range, ranked by
how far below.

The run works on **filers, not symbols**. A company can list many times — Bank
of America has seventeen tickers, mostly preferred shares, and a warrant shares
its issuer's CIK and filings. Across the directory that is 2,390 duplicate rows
over 1,445 filers, so pricing each symbol would spend three quarters of an hour
of budget re-answering the same question, and two rows for one company cannot
both be stored against a report.

**Most companies cannot be valued at all**, and the run skips them rather than
guessing: of 10,391 tickers only about 2,300 have a share count, revenue and a
positive cash stream. The report says how many were skipped, so a short list is
not mistaken for a thorough search.

At 55 quotes a minute an unfiltered run takes about **42 minutes**; a sector
filter usually brings it under ten. With the day's closes loaded in bulk (see
[A price for every company](#a-price-for-every-company-once-a-day)) the run
reads them instead and takes seconds. While it runs it **holds the whole quote
budget** — opening a company shows "a report is using the quote allowance"
beside the last stored price rather than competing for calls and making both
slow. The remaining-time estimate comes from the rate actually achieved, not
from the theoretical one.

Reports are saved, renameable and deletable, and survive a schema rebuild like
watchlists: a run that took three quarters of an hour is not something to lose.
A running job is not resumed after a restart — the prices it collected are
already stored, and the rest have moved on.

### Watchlists

Favourites is not a separate mechanism: it is a list like any other, seeded on
first open, sorting first, and undeletable because the star has to have
somewhere to put things. One concept instead of a flag beside a table doing the
same job. Undeletable is enforced below the menu as well: the view model and
the repository both refuse to delete the starred list, so no other caller can.

Lists carry a **palette index rather than a colour**, so a list keeps its
identity when the theme changes and the dark variant can differ from the light
one. Membership cascades on delete, with `PRAGMA foreign_keys = ON` set in
`beforeOpen` — SQLite ignores foreign keys by default, and without it a deleted
list would leave its entries behind for ever.

Like entered prices, and unlike everything else in the database, watchlists are
**the user's own data and cannot be downloaded again**, so they sit out a schema
rebuild rather than being dropped with the caches.

They are read with plain futures rather than drift's query streams. Nothing
outside the app writes these tables, so one view model reloading after each of
its own mutations keeps the report, the tiles and the filter in step — and the
streams brought a real cost: drift defers stream updates with `Timer.run`, which
left a pending timer at the end of every widget test.

### Why the band subtracts only some of the debt

Free cash flow here is operating cash flow less capital spending, and US filers
put interest paid in the **operating** section — so it is already net of what
the lenders take. It is the shareholders' cash, and a multiple of it is what
their shares are worth.

Subtracting all the net debt from that would charge for the same debt twice:
once through the interest already deducted from the cash flow, and again as a
lump off the total. The band did exactly that until a reader asked why step 4
divided enterprise value by free cash flow — the same mismatch, since an
enterprise value belongs to lenders and shareholders together while that cash
flow belongs only to the shareholders. Both are now measured against the
**market value**, which is the matching half.

But subtracting none of it was wrong the other way. A company owing twenty
years of its cash flow is not worth a multiple of that cash flow: the lenders
own it, and the shares are what is left. So debt up to **three years** of the
stream is read as debt a business carries, paid for out of the stream, and
only what lies beyond comes off what the shares are worth. Net cash is added
in full, since it is the owners' as surely as next year's cash is.

The ratio grid quotes **P/FCF** rather than EV/FCF for the same reason.
Enterprise value is still shown, because what an acquirer would pay is worth
knowing; it just is not the numerator over this denominator. Doing it properly
in the enterprise frame would need unlevered cash flow — free cash flow with
after-tax interest added back — which means an interest-expense figure the
ingest does not collect.

### The worked example

Beside the verdict, the whole calculation is spelled out in the order it
happens: what buying every share costs, what the company keeps in a typical
year, what debt or cash comes with it, how many years of cash that price is,
how many years is fair, what that makes the company worth, what that makes one
share worth once the margin is taken, and the answer. Every step carries the
company's own figures, so it can be checked rather than trusted.

Figures in the prose are set in the foreground weight while the words around
them stay muted, so the numbers can be found without reading the sentence.

It also carries the caveats that would mislead a reader taking the steps at face
value: capital spending well above depreciation (so the year's cash understates
the business), an operating margin below its own ten-year normal (so sales
growth is being won at lower profit), and a valuation resting on accounting
profit because there is no free cash flow to use. The first two show whichever
of the cash stream or the profit the valuation rests on, the capital-spending
one worded for earnings where it is profit.

Where the newest 10-Q supplied any figure, a caveat says so and names only
the ones it supplied: the sales (the twelve months to the quarter), the cash
and debt, and the share count where it is the divisor — that is, where the
filing carries no cover count. With no cover count, the share-count caveat
says whether the diluted average is the latest quarterly report's or the
fiscal year's. Where the cash and debt are not on file at all, step 3 says
so rather than adding or taking off $0.

### What the price is asking: a DCF run backwards

A fair value depends entirely on an assumed growth rate and an assumed discount
rate, so quoting one number hides the assumptions inside it. Turning the
question round is more honest and more useful: **take the price as given and
solve for the growth it requires**. The guess then belongs to the market, and
the filings can be used to judge it.

The verdict is whether that required growth sits inside what the company has
actually produced:

| Reading | Meaning |
| --- | --- |
| Asking less than it has delivered | Even a buyer wanting an 11% return needs less growth than the record. Either the market doubts the record repeats, or it has not noticed it. |
| Asking about what it has delivered | The price is a reasonable reading of the record. |
| Asking more than it has ever delivered | Even a buyer content with 7% needs more than the company has managed. The case for the price is not in the filings. |

**The discount rate is the model's weakest point and is shown, not hidden.**
Required growth for Microsoft is 13% at a 7% required return and 30% at 11% —
a spread far too wide to report a single number for. So the whole band is on the
card. What survives the assumption is the *comparison*: the ordering across
companies is identical at every rate, and a company like Apple that needs more
growth than its record at **every** rate in the band is demanding on any
reading.

**The base is normalised.** One year of free cash flow is a poor anchor:
Microsoft spent 63% of operating cash flow on capital projects in FY2026 and
Coca-Cola paid a one-off tax deposit in 2025, each roughly halving reported free
cash flow without changing what the business ordinarily earns. The model
discounts the company's **median free cash flow margin over ten years applied to
its latest revenue**, and the card states both that figure and the reported one
it replaced.

The record is also checked rather than taken at face value. Revenue growth alone
cannot tell bought growth from earned growth, so the ingest carries
`OperatingIncomeLoss`, `Assets`, `StockholdersEquity` and depreciation, and the
report flags a margin more than three points below its own median.
`GrossProfit` would be the purer margin signal but is not dependable — Alphabet
and Ford do not tag it and Amazon tags a figure that is plainly not its gross
profit — so it is left out rather than shown wrong.

Growth is faded linearly to 2.5% across a ten-year horizon rather than held flat
and then dropped, and a record is credited only between −10% and +15% a year
when valuing forwards, the same limits as the band — a decade at 45% is a
wish, not a forecast. That holds for the *worth a share if it repeats its
record* row and for the price targets alike.

**The price targets** — bear, neutral and bull, under *What a share is worth
if the record repeats* — are the same discounted cash flow run at the
company's worst, middle and best year of revenue growth on file, not at
quartiles of it. Their first step says what the company sold, in its latest
fiscal year or in the twelve months to the newest 10-Q, and the typical cash
that makes.

**Outside owners are left out here too.** Where part of the group belongs to
others, the required growth, the worth row, the verdict and the targets all
discount the cash brought down to the listed shares' stake — the same stream
as the band — and the basis line and the targets' first step say how much
belongs to the listed shares. The normalisation gap still compares the
group's typical cash with the group's reported cash, so the stake does not
skew it.

Measured against live prices, this separates the sample cleanly: NVIDIA's price
asked for less growth than it has delivered, Microsoft's and Alphabet's sat in
line with theirs, and Apple's, Amazon's and Coca-Cola's asked for more than
their records at every discount rate in the band.

### What "cash" and "debt" mean

**Cash is cash, equivalents *and* short-term investments.** Reading only the
cash line badly misjudges the cash-rich: Microsoft keeps $55.9B of its $76.8B in
treasuries and $20.9B as cash proper, so against $40.3B of debt it reported as a
net borrower when it holds $36.5B more than it owes. Alphabet flipped the same
way. Where a filer also reports the combined
`CashCashEquivalentsAndShortTermInvestments`, cash plus the short-term
investments tag PickStock picks reproduces it exactly — checked against
Microsoft, Alphabet and Coca-Cola.

The short-term investment tags are **alternate names for one line**, so the
first with data wins. The debt tags are **genuinely separate borrowings**, so
they are summed. Getting that backwards double-counts, which is why the two
groups are declared apart in `XbrlMetric` and each has a test.

Debt also covers `LongTermDebtAndCapitalLeaseObligations`, used by filers who
fold leases into borrowings. Without it Coca-Cola reported $1.5B of debt — its
commercial paper alone — instead of $45.4B.

Debt also covers **convertible notes**, last in the list so they are read only
where a filer reports no plain long-term concept at all. Super Micro is one: its
borrowings are entirely convertible notes and it read as debt-free while owing
$4.66B. Where a filer reports both, the plain concept already includes the notes
and reading them again would double the debt.

`DebtLongtermAndShorttermCombinedAmount` looks like the obvious answer for such
filers and is not: for Super Micro it tracks the long-term debt maturity
schedule, which excludes the convertible notes entirely — $0.11B at FY2025
against $4.65B genuinely owed.

Some filers tag debt only with company-specific concepts, which the bulk archive
does not carry. Ford is one: nothing under any us-gaap debt concept, so its net
debt reads **Unknown** rather than a wrong number.

### Sectors: how much of the directory is covered

Of the 5,017 companies you can actually open a report for, **96.7% carry a SIC
code and every one of those maps to a sector**. `test/sic_sector_test.dart`
pins the mapping and asserts no two sectors claim the same code — an overlap
would silently hand a whole block to whichever sector is declared first.

The remaining 3.3% have no SIC code at all, which is a gap in the source rather
than in the mapping: the quarterly DERA data sets only carry filers who filed in
the quarters fetched. Widening that means downloading more quarters.

### Why drift

It is the only mature typed-SQL layer covering macOS, Linux, Android and iOS
from one codebase. `sqflite` alone declares no Linux support; `hive` and `isar`
have not shipped since 2022 and 2023. `sqlite3` 3.x bundles the native library
(it replaced the now end-of-life `sqlite3_flutter_libs`).

`extractorVersion` in `app_database.dart` is stamped on every ingest. Bump it
when the XBRL extraction changes meaning, and rows written by the old code are
treated as absent rather than served as if correct — the app then asks for a
fresh ingest rather than serving figures it knows are wrong. A schema migration
adds a column; only a re-ingest fills it.

### Quarterly figures

Quarters come from 10-Qs, with two wrinkles. A 10-Q restates earlier periods as
comparatives and also files the year-to-date total, so only the newest
three-month period in each filing is taken — the one its `fy`/`fp` describe.

And **the fourth quarter is generally never filed**: recent 10-Ks carry only
annual durations. So Q4's flow lines are derived as the full year less the
first three quarters, while its balance-sheet lines are taken as filed, since a
year-end instant *is* the closing position. Verified against NVIDIA: derived Q4
FY2026 revenue of $68,127M and Q4 FY2025 of $39,331M both match what NVIDIA
reported. The UI states this in a footnote when the quarterly tab is open.

Cash-flow lines are commonly filed year-to-date rather than per quarter, so
free cash flow shows `n/a` for many quarters rather than a wrong number.

### The twelve months to the newest quarter

By the time a December filer's third-quarter 10-Q lands its 10-K is ten months
old, and a valuation struck on it is a year behind the business. So where a
10-Q is newer, the valuation reads three things from it: the **revenue** the
typical margin is applied to, the **cash and debt**, and the **diluted share
count**. The margins and the growth stay annual, which is what makes them
typical.

Each trailing flow is the last full year, plus this year to date, less the
same months a year earlier, all three off one tag, so a line filed only
year-to-date reads as well as one filed by quarter. The balance sheet is used
only where the quarter states every borrowing and cash line the year did, so
debt a filer discloses only annually is never dropped. Leases are the
exception: two filers in three restate them only annually, so the year-end
figure is carried. Measured on the 224 largest valued filers in November 2026:

- **Amazon's** long-term debt went from $66B to $173B in nine months.
- **Baker Hughes's** debt rose from $6.7B to $18.9B.
- **Marathon, ONEOK and PBF** were being judged on sales 25–30% below today's.
- After splits, **Amphenol's** annual diluted count was half its current one,
  **Booking's** a twenty-fifth and **Carvana's** a third. Carvana files no
  cover count, so its band was three times too high.

The worked example says when its figures come from a quarter.

### Share counts that do not fit the price

**Counts filed in the wrong units.** Some filers tag their average share count
as printed, in thousands or millions: McDonald's files 711 for 711 million,
which made its earnings $12M a share, and Tempus AI 180,000 for 180 million,
which made it a $12M company. Repay overshoots a thousandfold, and Taboola
does so in some filings only. `ShareCountScale` puts these back into shares as
the archive is read. A count is moved only by a clean power of a thousand,
only when the cover of the same filing or the counts around it say so, and
never when the filing's own profit and earnings per share agree with it, which
is what keeps real reverse splits as filed. Checked in December 2026 on 554
filers: 32 of the 384 picked as suspect had a wrong newest count and were
corrected, and none of the 170 picked at random changed.

**Depositary shares.** A US price can be for a depositary share standing for
several of the ordinary shares the filings count: thirteen for BeOne, ten for
Zai Lab. Neither the archive nor SEC's symbol list states the ratio, and
ratios change, so for the ten filers in `depositaryFilerCiks` the market
value, earnings per share and fair value are **unknown**, the report says why,
and they are in no ranking. The list is kept by hand from 10-K cover pages, so
a filer that starts listing such shares has to be added. Those whose
depositary share stands for one ordinary share, like Teva, need no entry.

### Fiscal-year attribution

A fact's `fy` is the fiscal year of the **filing**, not of the value: a 10-K
restates the two years before it, and a 10-K also carries quarterly facts. So
facts are grouped by filing, ordered by period end, and the newest in each
filing takes that filing's `fy` while the comparatives beneath take `fy - 1` and
`fy - 2`. Durations outside 330–400 days are discarded. Reading `fy` directly
reports a prior year's figure — or a quarter — under the wrong heading.

## Running it

This uses the Flutter SDK on your `PATH` (stable channel; developed against
3.47.2). No per-project pin.

```shell
cp env.example.json env.json   # then paste a Finnhub key, or leave it empty
flutter run -d macos --dart-define-from-file=env.json   # or -d linux
```

The define is optional — `flutter run -d macos` works, with the share price
typed in rather than quoted. `.vscode/launch.json` passes it for you.

To build the app rather than run it, `./debug.sh` or `./release.sh` (both call
`tool/build_macos.sh`). The keys are compiled in, so they must be there at build
time: each is read from `env.json`, and a shell variable of the same name wins —
`OLLAMA_MODEL=qwen3:8b ./release.sh`. `OLLAMA_HOST`, `OLLAMA_MODEL` and, for
debug only, `PICKSTOCK_MOCK_DATA` work the same way. Extra arguments go to
`flutter build macos`.

`--dart-define=PICKSTOCK_MOCK_DATA=true` swaps the filings for a fixture
carrying Apple's filed figures, which is what most widget tests run against.
It also swaps the database file for one in memory, so a fixture run never
opens, migrates, seeds or writes `pickstock.sqlite`: watchlists, saved scans,
settings and the chosen list start empty or at their defaults and are gone
when the app quits.

macOS is sandboxed: `com.apple.security.network.client` is set in both
entitlements files, without which the bulk download fails silently.

## Layout

```
lib/
  data/          Immutable models and the enums that describe them
  extensions/    Small extensions on core types (logging)
  repo/
    db/          drift schema and generated code
    sec/         Bulk ingest, XBRL parsing, database-backed reads
    quote/       Live quotes from Finnhub and the daily closes from Massive
    research/    The local model, SearXNG and hosted search, page reading, notes
    report/      Saved scan reports
    settings/    The remembered choices and settings
    watchlist/   Watchlists and their entries
    *.dart       Stored prices, formatting, theme, dependency wiring
  ui/            Screens, view models and widgets
  l10n/          ARB bundle and the generated AppLocalizations
```

Every page-level row — the app bar, the filter, the sector chips, the grid and
the report — is inset by one gutter, `context.pageGutter`, on **all four
sides**. `test/header_alignment_test.dart` asserts that they share a left edge,
that a divider has equal air above and below it, and that the grid's horizontal
inset matches its vertical one. Four rows each choosing their own inset, or a
margin twice as wide as it is tall, is exactly the kind of drift nobody notices
in a diff.

Architecture follows [the project constitution](../fluf/doc/CONSTITUTION.md):
MVVM with `provider`, repositories behind `get_it`, sealed classes for screen
state, enhanced enums carrying their own presentation, every string in the ARB
bundle, and `Row`/`Column`'s `spacing` rather than spacer widgets.

Figures come from 10-K and 10-Q filings, in USD: the years from the 10-Ks,
and the revenue, cash, debt and share count the valuation uses from the
newest 10-Q where it is newer. A sanity check on the shape of the
numbers — not investment advice.

**Net debt** is total borrowings less cash, so it is *negative* when a company
holds more cash than it owes. The table shows that sign directly; the highlight
card instead heads itself `Net cash` or `Net debt` and shows the amount unsigned,
because `Net cash −$2.14B` reads as a contradiction.

## Starting over

Resetting is deleting one file:

```shell
rm ~/Library/Containers/<bundle-id>/Data/Documents/pickstock.sqlite
```

The next launch recreates it empty and the gate asks for a fresh ingest.

**Not everything in that file comes from the download.** The same database
holds the user's own data, which no ingest brings back: watchlists, saved scan
reports, typed prices, the settings and remembered choices, and the model's
research notes — the framework answers and insights, each of which took
minutes and searches to write. Deleting the file loses all of them along with
the figures, so copy it first if any of that is worth keeping. An update,
by contrast, replaces only the downloaded tables and leaves the rest alone.

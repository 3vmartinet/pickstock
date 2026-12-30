# Research: Sector Rankings Grouped by Company Size

**Date**: 2026-12-29 | **Spec**: [spec.md](spec.md) | **Plan**: [plan.md](plan.md)

Figures come from the owner's own database, opened read-only, and from a throwaway layout prototype
run in a copy of the project on Flutter 3.50.4.

## 1. Which companies fill the groups

**Decision**: rank every company that has a stored price (section 6), a share count and a sector. Keep today's
smaller set of candidates, about 180 companies picked by earnings, cash flow and revenue, for two
things only: deciding which prices to ask for, and the overall ranking.

**Rationale**: the candidates are the 15 largest companies of each sector, so they cannot fill the
smaller groups. Leaving the choice of prices to ask for alone keeps the number of requests the same
(FR-012), and ranking the overall list from the same set as today keeps it as it is (FR-013). It
also corrects omissions: Citigroup, TJX and AMD are among their sector's ten largest but missing
from today's sector rankings, because none is among the 15 candidates.

**Alternatives considered**:

- *Pick more candidates per sector*: raises the number of price requests, and still guesses size
  from earnings.
- *Regroup today's ten*: rejected by the owner. In 9 of 12 sectors it shows mega caps only.

## 2. Market values that are false

**Finding**: ranking every priced company exposes bad share counts that the earnings-based choice
happened to hide.

| Company | Shown as | Cause |
|---------|----------|-------|
| Akari Therapeutics (AKTX) | $1,156bn | Depositary share: price is per US share, count is of ordinary shares |
| BeOne Medicines (ONC) | $664bn | Depositary share, 13 ordinary shares each |
| Silence Therapeutics (SLN) | $3.7bn | Depositary share, 3 ordinary shares each |
| DBV Technologies (DBVT) | $2.7bn | Depositary share, 5 ordinary shares each |
| Taboola (TBLA) | $575bn | Count stored about 1,000 times too large |
| Repay (RPAY) | $313bn | Count stored about 1,000 times too large |

**Update, 2026-12-29**: both causes have since been dealt with at their source, so this feature needs
no rule of its own. `ShareCountScale` corrects counts filed in the wrong units, and `sizeSamples`
leaves out the ten filers in `depositaryFilerCiks`. The decision below is kept as the record of why.

**Original decision**: leave a company out of the rankings when either applies (FR-014):

1. Its share count is above 50 billion. The largest genuine count is NVIDIA's, at 24 billion, and the
   smallest false one is 83 billion.
2. It is on a short list of filers whose listed share is a depositary share: BeOne `0001651308`,
   Silence `0001479615`, DBV `0001613780` and Akari `0001541157`.

Both rules apply before anything is ranked, next to the existing exclusion of commodity trusts. None
of the six is a candidate today, and the overall top ten is the same with and without the rules.

**Rationale**: the constitution forbids showing a guess as a figure. A company missing from a ranking
does less harm than a false one at its head.

**Alternatives considered**:

- *Detect depositary shares from a second, foreign symbol*: finds BeOne, Silence and DBV, but also
  drops ResMed, Amcor, James Hardie and SSR Mining, whose values are right.
- *Divide by the depositary ratio*: ratios change. DBV changed its ratio twice in 2024, and Akari
  announced a change from 2,000 to 80,000 in March 2026. An old ratio gives another false figure.
- *Compare market value with revenue*: BeOne (124 times revenue) cannot be told from Palantir (111).

**Known limit**: the list is maintained by hand, so another depositary filer could still appear with a
false value.

**Sources**: [BeOne 8-K](https://www.sec.gov/Archives/edgar/data/0001651308/000110465925052750/tm2515777d13_8k.htm),
[Silence annual report](https://s27.q4cdn.com/622061554/files/doc_events/2025/Jun/26/Silence-US-Annual-Report-2024.pdf),
[DBV 10-K/A](https://www.sec.gov/Archives/edgar/data/0001613780/000119312525100826/d915186d10ka.htm),
[Akari 10-K](https://www.sec.gov/Archives/edgar/data/1541157/000149315226013664/form10-k.htm).

## 3. Reading the prices

**Decision**: add `allPrices()` to `PriceRepo`, backed by one query in `AppDatabase`, returning the
last known price by company. It replaces the current read of one price at a time.

**Rationale**: the ranking needs about 6,100 prices, and one query for all of them took 3 ms. Today's
approach would need one query for each. No table changes, so there is no migration.

**Hearing of changes**: `PriceRepo.changes` is built on
[`tableUpdates`](https://pub.dev/documentation/drift/latest/drift/DatabaseConnectionUser/tableUpdates.html), which `drift` fires for every write made
through it. Without it, a price saved by a list tile, a scan or a report would not reach the rankings.

**Alternatives considered**: joining prices into `sizeSamples`. This mixes stored filings with prices,
which `PriceRepo` owns and which the mock-data build keeps in memory.

## 4. Laying out up to 600 rows

**Amended 2026-12-30**: with the size tabs (section 9), at most 120 rows are on screen at a time and each
sector holds one table. The layout below stays, because the constitution asks for lazy lists
wherever they can outgrow the window. The figures are from the earlier design, with all sizes at once.

**Decision**: make the empty report pane a `CustomScrollView`. Each row of sectors is a
`SliverCrossAxisGroup`. Each sector is a `SliverMainAxisGroup` holding its headings and, for each size
group, a `DecoratedSliver` around a lazy `SliverPrototypeExtentList`. All rows have the height of one
prototype row, and the line between two rows is drawn as the top border of the lower one. The
prototype is laid out but never shown, so it is wrapped in `ExcludeFocus`: otherwise each group would add
an invisible stop for the Tab key, and reaching it would throw.

Tab order is set with `OrderedTraversalPolicy`. By default it follows positions on screen, and every
sliver past the edge of the window reports the same one, so Tab jumped from group to group and left the
pane after three stops. This policy is new to the project too, and replaces the default reading order inside the pane:
[OrderedTraversalPolicy](https://api.flutter.dev/flutter/widgets/OrderedTraversalPolicy-class.html),
[FocusTraversalOrder](https://api.flutter.dev/flutter/widgets/FocusTraversalOrder-class.html).

Once a control in the pane has had the focus, the pane's
[scrollCacheExtent](https://api.flutter.dev/flutter/widgets/ScrollView/scrollCacheExtent.html), new to the
project as well, grows from Flutter's default to hold every row. Rows not built are not there for Tab to find, and a focused row that is discarded loses the focus. Keeping only
the focused row alive was tried and dropped: its neighbours were still missing, it had no position to scroll
to after its rank changed, and it was let go when the window or a dialog took the focus.

**Rationale**: the owner's data fills 577 rows, and the constitution requires long lists to be built
lazily. In the prototype, with a 1000 × 1200 window:

| Layout | Rows built at first |
|--------|---------------------|
| Everything at once, as today | 600 |
| Slivers, one column | 76 |
| Slivers, two columns | 89 |

Those figures are from a first version with `SliverList.separated`, where scrolling to the last row and
back worked in both layouts. A second prototype then scrolled to sector headings (section 7): with
`SliverPrototypeExtentList` every heading landed exactly at the top in one and two columns, and the same
test failed with `SliverList.separated`. It built about 130 rows at first, because its groups were
short. Each column keeps its own
height, as today, so a short group leaves no hole beside a long one.

**New to this project**: the grouped slivers, which replace a `Wrap` inside a `SingleChildScrollView`.
Documentation:
[SliverCrossAxisGroup](https://api.flutter.dev/flutter/widgets/SliverCrossAxisGroup-class.html),
[SliverMainAxisGroup](https://api.flutter.dev/flutter/widgets/SliverMainAxisGroup-class.html),
[DecoratedSliver](https://api.flutter.dev/flutter/widgets/DecoratedSliver-class.html),
[SliverPrototypeExtentList](https://api.flutter.dev/flutter/widgets/SliverPrototypeExtentList-class.html).
They are part of the Flutter SDK, so no package is added.

**Alternatives considered**:

- *Keep `ResponsiveGrid`*: builds every row at once.
- *A lazy list of sector pairs*: builds up to 100 rows for each pair.
- *`shadcn_flutter`'s `Table`*: takes all of its rows up front.
- *`Accordion` or `Collapsible`*: the owner chose to have every sector visible.

## 5. Naming the sizes and their ranges

**Decision**: a `CompanySize` enum holds each group's lower bound and its localised name, as
`SicSector` does for sectors. The range beside each name is written from those bounds with
`FormatRepo.compactCurrency`, which gives `$40B`, `$10B`, `$3B` and `$1B`.

**Rationale**: each threshold is written once, so a label cannot disagree with the grouping.

**Alternatives considered**: ranges written out in the ARB file, which repeats every threshold.

## 6. Old prices

**Decision**: use the latest price known for each company, whatever its age.

**Rationale**: decided by the owner on 2026-12-29, replacing a 14-day limit chosen earlier that day. It is
what today's rankings do. That day 5,838 of 6,092 stored prices were one day old and 139 were more than
two weeks old, so few companies are affected.

**Alternatives considered**: leaving out prices more than 14 or 30 days old.

## 7. Getting to a sector

**Decision**: a `Wrap` of `shadcn_flutter` `OutlineButton`s between the size tabs and the tables, one for each sector
shown, with the sector's icon and name. Pressing one calls `Scrollable.ensureVisible` on that sector's
heading and focuses it, as a skip link does: otherwise the next Tab would lead back to the buttons.

**Rationale**: decided by the owner on 2026-12-29. The recent companies on the same pane already use a
`Wrap` of small `OutlineButton`s, so the look is familiar and keyboard use comes with the component.
Headings are single boxes, which are always laid out, so they can be scrolled to while their rows are
not built.

**Alternatives considered**: tabs and `NavigationMenu` suggest that the other sectors are hidden;
`Chip` is for values that are chosen or removed.

## 8. Measured on a copy of the owner's data

On 2026-12-29, in a debug build, with 4,586 companies that can be ranked and 6,092 stored prices. The copy
was brought to extractor version 15 first, so its share counts are the corrected ones:

| What | Result |
|------|--------|
| Time to show the rankings (SC-004) | About 1,860 ms, against 1,850 ms before the feature |
| Groups shown (SC-002) | All 60: five sizes in each of twelve sectors, 577 companies |
| Companies in the wrong group (SC-001) | None of the 577 |
| Ranking all priced companies | 1 to 7 ms after the first run, 12 ms at worst |

On 2026-12-30, in an optimised build on the same copy, four launches each:

| What | With `SizeSample` a record | With `SizeSample` a class |
|------|------|------|
| Reading the filings and choosing whom to ask a price for | 22 to 25 ms | 5 to 7 ms |
| Ranking all priced companies | 1 to 1.5 ms | 1 to 3.5 ms |
| Longest hold of the main isolate | 23 to 27 ms | 6 to 8.5 ms |
| Time to show the rankings (SC-004) | 1,750 to 1,840 ms | 1,650 to 1,860 ms |

The records were type-checked field by field at every step of a sort. As a class the work stays under the
constitution's 16 ms, so it stays on the main isolate. The same 180 companies are chosen.

Building the rows (section 4), on the same copy in an optimised build, in a window of 1440 × 1000:

| Longest frame | Rows near the window | Every row, once the pane has had the focus |
|---------------|----------------------|--------------------------------------------|
| The first focus | | 22 to 25 ms |
| Another size picked | 3.5 to 5 ms | 19 to 40 ms |
| A price arrives, twelve in a row | 4 ms | 13 ms |
| Scrolling to the end and back, 758 frames | under 1.5 ms | under 1.5 ms |

Widgets can only be built on the main isolate. The frames over 16 ms answer a key or a click, and before this
feature the pane always built every row at once, so this was accepted for a Tab order without gaps.

## 9. Choosing a size

**Decision**: five tabs above the sector tables, each with a size's name and range. They are a row of
`shadcn_flutter` `SelectedButton`s in the look of the library's tabs. Mega cap is picked at first.

**Rationale**: decided by the owner on 2026-12-30, to keep the layout of one table per sector. The buttons can
be reached with Tab and pressed with Enter, and each tells a screen reader whether it is picked.

**Alternatives considered**:

- *`Tabs`*, used elsewhere in the app: its tabs answer to the pointer only, and the constitution asks for
  every new control to work from the keyboard.
- *`TabContainer` with buttons in it*: it builds every tab anew on each change, so pressing Enter on a tab
  lost the focus.
- *Hiding a tab nobody fits under*: the tabs would move while prices arrive.
- *A row that scrolls sideways*: with a mouse nothing shows that more tabs follow. They wrap instead.

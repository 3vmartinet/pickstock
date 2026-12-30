# Implementation Plan: Sector Rankings Grouped by Company Size

**Branch**: `001-cap-size-groups` (suggested; not created) | **Date**: 2026-12-29 | **Spec**: [spec.md](spec.md)

**Input**: Feature specification from `/specs/001-cap-size-groups/spec.md`

## Summary

"Largest by sector" keeps one table per sector and gets a row of five tabs above them, one for each
company size. Each table lists the sector's ten largest companies of the picked size. Four changes make
this work:

1. **Data**: the sector rankings are drawn from every company with a known price, read in one query,
   instead of the 15 per sector picked by earnings. Companies whose share count is known to be wrong
   for their price are already left out by `sizeSamples`.
2. **Grouping**: a new `CompanySize` enum holds the thresholds, and a pure `SectorRanking` type does
   the sorting and grouping.
3. **Layout**: the empty report pane becomes a lazy scroll view, since it can hold over a hundred rows.
4. **Navigation**: the size tabs, and under them a row of sector buttons that scroll to a sector.

**Amended 2026-12-30**: the owner chose tabs above the tables. Until then every size had its own heading and
table inside each sector, all on screen at once, which made up to 600 rows.

The choice of which prices to ask for, and the overall ranking, stay as they are.

## Technical Context

**Language/Version**: Dart `^3.13.2`, Flutter `>=3.47.0` (3.50.4 installed)

**Primary Dependencies**: `shadcn_flutter`, `provider`, `get_it`, `equatable`, `drift`. None is added.

**Storage**: existing SQLite database through `drift`. One new read query, no table change.

**Testing**: `flutter_test`, with the fakes and in-memory database in `test/support`

**Target Platform**: macOS and Linux desktop

**Project Type**: desktop app

**Performance Goals**: the rankings appear within 1 second of when they do today (SC-004); scrolling
stays within the 16 ms frame budget. Building every row, once a control in the pane has had the focus, takes one or two
frames more at the first focus and at each change of size (research section 8)

**Constraints**: no more price requests than today (FR-012); works offline from stored prices

**Scale/Scope**: about 6,100 filers and 4,000 ranked companies; 12 sectors of five sizes each, one
size and up to 120 rows on screen at a time; one screen area

No item needs clarification. The decisions behind this plan are in [research.md](research.md).

## Constitution Check

*Checked before research and again after design: passes both times. One departure from principle VI is recorded under Complexity Tracking.*

| Principle | Result | How this plan meets it |
|-----------|--------|------------------------|
| I. Layered MVVM Architecture | Pass | Grouping is in `lib/data`, prices come through `PriceRepo`, the query is in `AppDatabase`, and the widgets only lay out what the view model gives them through `select` |
| II. Modern Flutter, Adopted Incrementally | Pass | Grouped slivers, the ordered Tab policy and a scroll view's own cache extent are new to the project. Research section 4 says what they replace and links to their documentation. Only the code this feature changes is modernised |
| III. Official and Broadly Accepted Packages First | Pass | Everything needed is in the Flutter SDK or already in `pubspec.yaml` |
| IV. shadcn_flutter Is the UI Toolkit | Pass | Keeps `GhostButton`, `Divider` and the text extensions, and uses `OutlineButton` for the sector buttons (research section 7) and `SelectedButton` for the size tabs, because the keyboard cannot reach the library's `Tabs` (research section 9). `Table`, `Accordion` and `Collapsible` were considered and rejected in research section 4. New sizes go in `ThemeRepo` |
| V. Every Layer Is Tested | Pass | Unit tests for the enum, grouping, repository and view model, widget tests for the pane, and a test at every threshold |
| VI. Performance and Accessibility by Default | Pass, with one departure | Rows are built lazily until the pane first has the focus, columns follow the available width, sector headings are marked as headings for screen readers, and each size tab says whether it is picked. Adds the project's first `meetsGuideline` checks |
| Technology and data constraints | Pass | Works from stored data, never shows a figure known to be false, puts all text in the ARB file and formats all amounts with `FormatRepo` |

## Project Structure

### Documentation (this feature)

```text
specs/001-cap-size-groups/
├── spec.md
├── plan.md              # This file
├── research.md
├── data-model.md
├── quickstart.md
├── checklists/
│   └── requirements.md
└── tasks.md             # Created by /speckit-tasks
```

There is no `contracts/` folder: the feature exposes nothing outside the app.

### Source Code (repository root)

```text
lib/
├── app.dart                            # Tells the rankings of a data update
├── data/snapshot/
│   ├── company_size.dart               # New: the five sizes, their bounds and labels
│   ├── market_leader.dart              # New: MarketLeader, moved from the view model
│   └── sector_ranking.dart             # New: SizeGroup, SectorRanking and the grouping
├── l10n/
│   └── app_en.arb                      # Size names and range labels
├── repo/
│   ├── db/app_database.dart            # All stored prices, and a stream of price changes
│   ├── price_repo.dart                 # allPrices(), changes
│   └── theme_repo.dart                 # The sizes of this pane, moved from the widget, and new ones
└── ui/snapshot/
    ├── market_leaders_view_model.dart  # Wider pool, sectorRankings, selectedSize, selectedGroups
    └── widgets/
        ├── snapshot_body.dart          # The empty pane scrolls itself
        └── snapshot_idle_view.dart     # Slivers, size tabs and sector buttons

test/
├── company_size_test.dart              # New
├── sector_ranking_test.dart            # New
├── all_prices_test.dart                # New
├── market_leaders_test.dart            # Extended
└── idle_view_test.dart                 # Extended

README.md                               # The passage on the largest-by-value rankings
```

**Structure Decision**: the existing layered structure is kept. The new model types go in
`lib/data/snapshot`, beside `SicSector`, which they build on.

## Design Notes

- **Order of work**: model types, then the price repository, then the view model, then the layout. Each step
  can be tested before the next.
- **Exclusions**: none to add. `sizeSamples` already leaves out filers quoted per depositary share,
  and counts filed in the wrong units are corrected when the archive is read (research section 2).
- **Size tabs**: the picked size is in the view model, not in the pane, because the pane goes away while the
  window is too narrow for it. All five tabs always show, so none moves as prices arrive, and a size
  that no company has says so. The tabs wrap where the pane is too narrow for one row.
- **Sector buttons**: pressing one scrolls to that sector's heading and moves the focus there, so Tab goes on with
  that sector's companies. The heading itself is not a stop for the Tab key. The scroll is animated
  with `ThemeRepo.entranceDuration`, and is immediate when the system asks for reduced motion.
- **Hearing of new prices**: four other places save prices (list tiles, scans, reports and the closes).
  `PriceRepo.changes` tells the view model of all of them. It is `drift`'s own table-update stream, so
  nothing has to remember to announce a change. Changes that arrive during a read are answered by one
  more read after it.
- **Rebuilding**: the view model replaces `sectorRankings` only when its content changes, so `select`
  rebuilds the section only then.
- **Scrolling**: `SnapshotBody` handles the empty pane separately, as it already does for a loaded
  report, and keeps the pane's fade-in and its key. The introduction, recent companies and overall
  ranking are short, so they stay ordinary widgets inside the scroll view.
- **Width**: the pane keeps its 960-pixel limit, its centring, and a second column when both columns
  can be at least 400 pixels wide.
- **Keyboard**: the Tab key follows numbers given to each control, not where it is drawn, because slivers
  out of view all report the same place (research section 4). It goes through the parts above the
  sectors, the size tabs, the sector buttons, then the companies sector by sector, from left to right.
  Rows are built as they scroll into view until a control in the pane first has the focus, and all of them
  from then on: Tab skips a row that is not built, and the focus is lost with one that is discarded. Shift+Tab
  into a pane not used before goes to its last company once that row is built. The pane scrolls whichever way brings the focused
  control into view. In the window as a whole, Tab now goes through the visible part of the company
  list, column by column, then through the whole pane; before, it jumped between the two every other
  stop. Putting the list in a group of its own would keep its rows in order, but the pane would come only
  after every company in the list. The focus ring is drawn inside each row, since the tables clip what is outside.
- **Focus while prices arrive**: a row is known by its company, so the focus follows one that changes rank or
  whose sector moves, however far out of view it ends up, and Tab goes on from there. When its company leaves
  the table, `_FocusBequest` hands the focus to the sector's heading. It draws nothing, and no component of
  `shadcn_flutter` does this. When the sector itself goes, with the focus on its button, its heading or a
  company, nothing is focused. Focus that returns with the window does not scroll the pane.
- **Corners**: a sliver cannot be clipped as a `ClipRRect` clips a box, so the first and last rows of
  each table carry the rounded corners.

## Risks

| Risk | Response |
|------|----------|
| Another depositary filer appears with a false value | Its CIK is added to `depositaryFilerCiks` |
| Existing tests expect every row to be built | They scroll to what they check |
| `lib/l10n`, `app_database.dart` and `README.md` already have uncommitted changes, and the filter for FR-014 is among them | Edit on top of them. Never stash, revert or commit them |

## Complexity Tracking

| Departure | Why it is needed | Simpler alternative rejected because |
|-----------|------------------|--------------------------------------|
| Principle VI: once a control in the pane has had the focus, all of its rows are built, 120 at most, and not only those near the window | Tab skips a row that is not built, and a row that is discarded loses the focus | Building rows a fixed distance beyond the window, or keeping only the focused row: both left companies out once the reader scrolled further away, and the focus was lost while a dialog was open (research section 4) |

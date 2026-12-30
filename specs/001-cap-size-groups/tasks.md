# Tasks: Sector Rankings Grouped by Company Size

**Input**: Design documents from `/specs/001-cap-size-groups/`

**Prerequisites**: [plan.md](plan.md), [spec.md](spec.md), [research.md](research.md), [data-model.md](data-model.md), [quickstart.md](quickstart.md)

**Tests**: included, because the constitution (Principle V) requires them for new logic and changed UI.

**Organization**: tasks are grouped by user story, so each story can be built and checked on its own.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: can run in parallel (different files, no dependency on an unfinished task)
- **[Story]**: the user story the task belongs to

## Where this stands

On 2026-12-30 the owner chose tabs for the sizes, above one table per sector. T030 to T033 make that change
(Phase 7). Where an earlier, finished task speaks of size headings inside a sector, T031 replaces them.
All tasks are done.

## Phase 1: Setup

- [X] T001 Confirm a clean starting point in a copy of the project with resolved packages, which must include every uncommitted and untracked file: `flutter analyze` reports nothing and the offline suite in `test/` passes. Record here the test count, and how long today's `ensureFresh` in `lib/ui/snapshot/market_leaders_view_model.dart` takes to show the rankings on a copy of the real database (the baseline for SC-004). **Result**: 779 tests pass; about 1,850 ms in a debug build
- [X] T002 Save a diff, outside the repository, of the uncommitted changes already in `lib/l10n/app_en.arb`, `lib/repo/db/app_database.dart` and `README.md`, so that the new work is added on top of them and T026 can confirm that none is lost. **Result**: saved as `t002.diff` in a temporary folder. The folder was cleared on 2026-12-30 and the diff restored from the session's record, complete at its 6,531 bytes

---

## Phase 2: Foundational (blocking prerequisites)

**Purpose**: the model types and the price query that every story builds on

- [X] T003 [P] Add the five size names to `lib/l10n/app_en.arb` and run `flutter gen-l10n`, which writes `lib/l10n/app_localizations.dart` and `lib/l10n/app_localizations_en.dart`
- [X] T004 Create the `CompanySize` enum in `lib/data/snapshot/company_size.dart` with its bounds, `CompanySize.of(marketCap)` and `getLabel`, following the value table under "CompanySize" in data-model.md (FR-002, FR-003)
- [X] T005 [P] Write `test/company_size_test.dart`: each threshold ($40bn, $10bn, $3bn, $1bn) and the values just either side of it, a value that only rounds to a threshold ($39.97bn), and the order of the enum
- [X] T006 Move `MarketLeader` and `marketLeaderCount` from `lib/ui/snapshot/market_leaders_view_model.dart` to `lib/data/snapshot/market_leader.dart`, make it `equatable`, add the size defined by data-model.md `MarketLeader.size`, and update the import in `lib/ui/snapshot/widgets/snapshot_idle_view.dart` so that the app still builds
- [X] T007 Create `SizeGroup`, `SectorRanking` and `SectorRanking.rank` in `lib/data/snapshot/sector_ranking.dart`, following data-model.md `SizeGroup.size`, `SizeGroup.leaders`, `SectorRanking.sector` and `SectorRanking.groups`, and `SizeGroup.shareOf` for the size bars (FR-010, FR-001, FR-003, FR-004, FR-005, FR-006, FR-007)
- [X] T008 [P] Write `test/sector_ranking_test.dart`: order of sectors, groups and companies, 14 mid caps cut to ten beside 6 small caps kept whole, empty groups and sectors left out, companies without a sector left out, `shareOf` measured within the group, and equality of equal rankings
- [X] T009 [P] Add a query for every stored price and a stream of price changes to `lib/repo/db/app_database.dart`, and `allPrices()` and `changes` to `PriceRepo`, `LocalPriceRepo` and `MemoryPriceRepo` in `lib/repo/price_repo.dart`
- [X] T010 Write `test/all_prices_test.dart`: `allPrices()` agrees with `priceFor` for quoted and typed prices, in both implementations, and is empty when nothing is stored; `changes` fires for a save, a clear and a batch of closes

**Checkpoint**: the grouping is proven by unit tests, with nothing changed on screen yet

---

## Phase 3: User Story 1 - See each sector's companies by size (Priority: P1) 🎯 MVP

**Goal**: each sector lists its ten largest companies in each size group, and a sector can be reached with one press

**Independent Test**: with priced companies of several sizes in one sector, open the home screen and check the headings, their order, and that pressing a company opens its report

### Tests for User Story 1

- [X] T011 [US1] Extend `test/market_leaders_test.dart`: a priced company beyond the candidates is ranked (FR-006); one whose latest price is months old is ranked at it, and so is one with a typed price (FR-006); a depositary filer is left out (FR-014); `leaders` stays the same with and without the wider pool (FR-013); no quote is requested for a company beyond the candidates (FR-012, SC-005).
- [X] T012 [US1] Extend `test/idle_view_test.dart`: the size headings appear in order and only where there are companies; ranks restart at 1 in each group; pressing a small cap opens its report; pressing a sector button, by pointer and by keyboard, scrolls to that sector and hides nothing (FR-015); Shift+Tab from the first control and Tab through the rows reach only what is shown, in order, and raise nothing; rows far off screen are not built; one and two columns both lay out without an error.

### Implementation for User Story 1

- [X] T013 [US1] In `lib/ui/snapshot/market_leaders_view_model.dart`, read all prices with `allPrices()`, rank every sample with a stored price into `sectorRankings`. Leave `sectors` and `leadersIn` until T015 stops using them. Keep the candidates for price requests and for `leaders` only, as set out under "Who is ranked" in data-model.md
- [X] T014 [US1] In `lib/ui/snapshot/widgets/snapshot_body.dart`, let the empty pane scroll itself, keeping its key and fade-in
- [X] T015 [US1] In `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, lay the pane out as a `CustomScrollView` with the introduction, recent companies and overall ranking as ordinary widgets, and the sectors as slivers in one or two columns, following plan.md "Design Notes" and research.md section 4, with the prototype row kept out of keyboard focus. Bars use `SizeGroup.shareOf`, rows show and do what they do today (FR-009), and sector and size headings are marked as headings for screen readers. Move the sizes this layout uses, and any new ones, to `lib/repo/theme_repo.dart`, then remove `sectors` and `leadersIn` from the view model
- [X] T016 [US1] Add the row of sector buttons to `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, following research.md section 7 (FR-015)

**Checkpoint**: story 1 works on its own and can be shown

---

## Phase 4: User Story 2 - Know what each size means (Priority: P2)

**Goal**: each size heading states the range it covers

**Independent Test**: view a sector with all five groups and compare each range with FR-002

- [X] T017 [US2] Add the range texts to `lib/l10n/app_en.arb`, run `flutter gen-l10n`, and add `getRange` to `lib/data/snapshot/company_size.dart`, written from the enum's own bounds (research.md section 5)
- [X] T018 [US2] Show the range beside each size name in `lib/ui/snapshot/widgets/snapshot_idle_view.dart` (FR-008)
- [X] T019 [P] [US2] Test the five range labels in `test/company_size_test.dart`
- [X] T020 [US2] Test in `test/idle_view_test.dart` that a heading shows its range, and that the pane meets the accessibility guidelines in the light and dark themes. Pump the pane alone, since the guidelines check the whole window: `labeledTapTargetGuideline` for labels, and `CustomMinimumContrastGuideline` over the pane's `Text` widgets for contrast, because `textContrastGuideline` skips labels merged from several texts.

**Checkpoint**: stories 1 and 2 both work

---

## Phase 5: User Story 3 - Groups follow the prices (Priority: P3)

**Goal**: a company changes group by itself when its price crosses a threshold

**Independent Test**: show a company just under a threshold, supply a price that takes it over, and check that it changes group

- [X] T021 [US3] In `lib/ui/snapshot/market_leaders_view_model.dart`, listen to `PriceRepo.changes` and build both rankings from scratch from the stored prices, so that a company whose price is cleared leaves them; end a quote pass when the day's closes land during it; and replace `sectorRankings` only when its content changed (FR-011, and "How a company moves between groups" in data-model.md)
- [X] T027 [US3] Add `reloadFigures()` to `lib/ui/snapshot/market_leaders_view_model.dart` and call it from `_onIngestChanged` in `lib/app.dart`, so that a data update reaches the rankings, with the rules on quotes given under "MarketLeadersViewModel" in data-model.md
- [X] T022 [US3] Test in `test/market_leaders_test.dart` that a company worth $9.8bn moves to Large cap at $10.2bn when its price is saved elsewhere in the app, when the reader types one and when closes land, including during a quote pass, which then ends; that its emptied group disappears; that clearing a price removes the company from its group and from `leaders`; that `reloadFigures()` picks up a new share count, asks for no quote, does nothing before the first load, and works during a quote pass; and that the list stays the same object when nothing changed.

- [X] T028 [US1] Fix what the review of the built pane found in `lib/ui/snapshot/widgets/snapshot_idle_view.dart`: Tab skipped the sector buttons and most companies, and a focused company showed no ring. In columns of different heights no group may be skipped either way, and Tab after a sector button goes on in that sector. Follow "Keyboard" under plan.md "Design Notes" (FR-015), and test the Tab order in `test/idle_view_test.dart`
- [X] T029 [US3] In `lib/ui/snapshot/market_leaders_view_model.dart`, keep a price that changes during a quote pass, with or without the day's closes, and do not ask twice for a company that had no quote when a data update restarts the pass (FR-012), with a test of each in `test/market_leaders_test.dart`

**Checkpoint**: all stories work

---

## Phase 6: Polish and cross-cutting concerns

- [X] T023 [P] Describe the size groups and the sector buttons in `README.md`
- [X] T024 Measure, on a copy of the real database whose share counts are those of extractor version 15, the time to show the rankings against the baseline from T001 (SC-004), the time ranking holds the main isolate (if it is more than one 16 ms frame, move the ranking off the main isolate and measure again), the number of companies in each group (SC-002), and that every company is in the group its exact value calls for (SC-001). Record the figures in `specs/001-cap-size-groups/research.md`. **Done**: 6 to 9 ms at the longest in an optimised build, see research.md section 8
- [X] T025 Look at the finished pane with the copy from T024, never the real database, set up as described under "Checking a copy" in `specs/001-cap-size-groups/quickstart.md`, in light and dark themes and in one and two columns, and go through its table, including the time to reach a small cap (SC-003), and check that the Tab key leaves the search field above the company list. **Done** 2026-12-30: everything as the table says; a sector's largest small cap is one scroll and three presses away. The keyboard rows were checked in widget tests, as macOS gives a window that is not in front no focus. The Tab key does **not** leave the search field, and did not before this feature: the field in `shadcn_flutter` keeps it. That is separate work
- [X] T026 Confirm that `flutter gen-l10n` changes nothing and that the owner's changes saved in T002 are all still there, then run `dart format`, `flutter analyze` and the whole offline suite in `test/`, as listed in `specs/001-cap-size-groups/quickstart.md`. **Done** 2026-12-30: `gen-l10n` changes nothing, all 33 lines the T002 diff adds are still in the three files, only the owner's own `ollama_repo.dart` is not in the formatter's style, the analyzer is clean and the whole offline suite passes (833 tests, 9 skipped)

---

## Phase 7: Size tabs (owner's decision of 2026-12-30)

**Goal**: one table per sector as before the feature, and a tab for each size on top of them

**Independent Test**: pick each tab and check that every sector's table shows companies of that size only

- [X] T030 [US1] Add `groupOf` to `lib/data/snapshot/sector_ranking.dart`, and `selectedSize`, `selectSize` and `selectedGroups` to `lib/ui/snapshot/market_leaders_view_model.dart`, following data-model.md `SectorRanking.groupOf` and `MarketLeadersViewModel.selectedSize` (FR-007, FR-016), with tests in `test/sector_ranking_test.dart` and `test/market_leaders_test.dart`
- [X] T031 [US1] In `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, put the five tabs with their ranges above the sector buttons, and show one table per sector for the picked size, following research.md section 9 (FR-001, FR-003, FR-005, FR-007, FR-008, FR-015, FR-016)
- [X] T032 [US1] Bring `test/idle_view_test.dart` in line: tabs in order with their ranges, what each shows, a sector left out, a size nobody has, the keyboard and the focus after Enter, what a screen reader is told, the size kept while the window is narrow, all five in sight in a narrow pane, a focused company keeping the focus as others arrive, and the Tab order (FR-001, FR-003, FR-007, FR-008, FR-016)
- [X] T033 Make `SizeSample` in `lib/repo/db/app_database.dart` a class. As a record it was type-checked field by field at every step, which made choosing the companies to ask a price for hold the main isolate for about 20 ms in an optimised build

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: none
- **Foundational (Phase 2)**: after Setup; blocks every story
- **User stories (Phases 3 to 5)**: after Foundational. Stories 2 and 3 add to files that story 1 changes, so they follow it
- **Size tabs (Phase 7)**: after the stories; T024 to T026 follow it
- **Polish (Phase 6)**: after all stories and Phase 7

### Within the phases

- T003 before T004; T004 before T005, T006; T006 before T007; T007 before T008; T009 before T010
- T013 needs T007 and T009; T015 needs T013 and T014; T016 needs T015
- T011 and T012 are written before the code they test, and fail until T013 to T016 are done
- T017 before T018 and T019; T018 before T020; T021 before T027; T027 before T022; T028 after T016; T029 after T027
- T030 before T031; T031 before T032

### Parallel Opportunities

- T009 and T010 beside T003 to T008: they share no file
- T005 beside T006, and T008 beside T010
- T019 beside T018
- T023 beside T024

## Parallel Example: Foundational

```text
Task: "Add allPrices() to lib/repo/price_repo.dart" (T009)
Task: "Create CompanySize in lib/data/snapshot/company_size.dart" (T004, after T003)
```

---

## Implementation Strategy

1. **MVP**: phases 1 to 3. The home screen then shows the size groups and the sector buttons.
2. **Then**: story 2 adds the ranges, and story 3 confirms that the groups follow the prices.
3. **Last**: phase 6 checks the whole feature on real data.

## Notes

- Commit only when the owner asks.
- The owner's own uncommitted changes in `lib/l10n` and elsewhere stay as they are.
- The real database is opened read-only, or copied; it is never written to.

## Phase 8: Convergence

- [X] T034 CRITICAL: add the widget and view model tests that are missing in `test/idle_view_test.dart`, `test/market_leaders_test.dart` and `test/company_size_test.dart`: neither tabs nor an empty table while prices are read or when no sector has a priced company, a company without a sector in the overall ranking, a company that crosses a threshold arriving under its new tab in its place by value, Mid cap on screen, a value shown rounded to a threshold, a size bar measured within its group, a sector button in two columns and with reduced motion, all five tabs in the narrowest pane, a price that changes during the first load, and a data update reaching the rankings through `lib/app.dart`, per Constitution V (partial). **Done** 2026-12-30: the nine scenarios are covered, and removing the behaviour makes a test fail in each of the eight cases tried
- [X] T035 CRITICAL: name the ordered Tab policy as new to the project, with what it replaces and a link to its documentation, and describe where the focus of a removed company goes, in `specs/001-cap-size-groups/plan.md` and `research.md`, per Constitution II (partial). **Done** 2026-12-30: plan.md "Focus while prices arrive" and row II, research.md section 4
- [X] T036 Keep the focus on a company whose sector moves far out of view, in `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, with a test in `test/idle_view_test.dart` that also covers a company dropping out of the ten, per spec: Edge Cases, focus (contradicts). **Done** 2026-12-30: the focused row is kept, and Tab goes on from it either way
- [X] T037 Tell a screen reader that the size tabs are controls, in `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, per FR-016 (partial). **Done** 2026-12-30: given the button role, as the verdict filter has
- [X] T038 Read the overall ranking through `select` in `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, so that picking a size does not rebuild it, per plan: Constitution Check I (contradicts). **Done** 2026-12-30: the overall ranking is the same widget after a size is picked
- [X] T039 Correct the reason given for `SizeSample` being a class in `lib/repo/db/app_database.dart` to what was measured, per T033 and research.md section 8 (contradicts). **Done** 2026-12-30: now gives the figures of research.md section 8
- [X] T040 Name the rankings among what `_onIngestChanged` in `lib/app.dart` tells of a data update, per T027 (partial). **Done** 2026-12-30: comment completed

## Phase 9: Convergence

- [X] T041 Replace the keeping of single rows in `lib/ui/snapshot/widgets/snapshot_idle_view.dart` by building every row once a control in the pane has had the focus, so that Tab skips no company and no focus is lost wherever the pane was scrolled to, with tests in `test/idle_view_test.dart` for: a company whose rank changes out of view, a sector's first company, a heading and a sector button left behind, and the window or a dialog taking the focus, per spec: Edge Cases, focus and FR-015 (contradicts). **Done** 2026-12-30: every row is built from the first focus on; the workarounds of T036 are gone and its tests still pass
- [X] T042 Let Shift+Tab into a pane not used before reach its last company, in `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, with a test in `test/idle_view_test.dart`, per plan: Design Notes, Keyboard (partial). **Done** 2026-12-30: checked with the list beside it wholly in the window, where the pane holds the last control
- [X] T043 Bring "Keyboard" and "Focus while prices arrive" in `specs/001-cap-size-groups/plan.md`, and `research.md`, in line with T041, and measure in an optimised build what building every row costs, per Constitution II and VI (partial). **Done** 2026-12-30: 25 ms at the first focus, 19 to 40 ms for a change of size, in research.md section 8

## Phase 10: Convergence

- [X] T044 CRITICAL Record in `specs/001-cap-size-groups/plan.md` (Constitution Check, Complexity Tracking) that the pane builds every row once it has had the focus, with the reason and the simpler alternative rejected, per Constitution VI and Planning (contradicts). **Done** 2026-12-30: row VI and Complexity Tracking
- [X] T045 Keep the focus on a sector button with its sector as others appear or go, and let it open nothing when its own sector goes, in `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, with a test in `test/idle_view_test.dart`, per FR-015 and FR-011 (partial). **Done** 2026-12-30: each button is known by its sector and hands its focus on as a company row does
- [X] T046 Name the first focus, not the keyboard, as what makes the pane build every row, in the comments of `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, `lib/ui/snapshot/widgets/snapshot_body.dart` and `lib/repo/theme_repo.dart`, and in `specs/001-cap-size-groups/plan.md` and `quickstart.md`, per plan: Design Notes, Keyboard (contradicts). **Done** 2026-12-30: also in the performance goals of plan.md
- [X] T047 Measure price arrivals and scrolling in an optimised build with every row built, and record them in `specs/001-cap-size-groups/research.md` section 8, per plan: Performance Goals (partial). **Done** 2026-12-30: 13 ms at most for a price, under 1.5 ms while scrolling

## Phase 11: Convergence

- [X] T048 Leave nothing focused when a sector goes away whose heading has the focus, rather than the company focused before, in `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, with a test in `test/idle_view_test.dart`, per spec: Edge Cases, focus, and T045 (partial). **Done** 2026-12-30: the heading gives up the focus as a company row does

## Phase 12: Convergence

- [X] T049 Cut a sector's name short where its button or heading is wider than the pane, instead of drawing it past the edge, in `lib/ui/snapshot/widgets/snapshot_idle_view.dart`, with a test in `test/idle_view_test.dart`, per Constitution VI (partial). **Done** 2026-12-30: checked in a pane 99 pixels wide

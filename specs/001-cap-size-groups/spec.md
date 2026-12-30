# Feature Specification: Sector Rankings Grouped by Company Size

**Feature Branch**: `001-cap-size-groups` (suggested name; no branch has been created)

**Created**: 2026-12-29

**Status**: Draft

**Input**: User description: "The ranking of market capitalisations per sectors on the home screen shall be grouped by market capitalisation sizes : 40+bn is mega cap, 40-10bn is large cap, 10-3bn is mid, 3-1bn is small, 1 and below is micro."

## Clarifications

### Session 2026-12-29

- Q: How old may a company's last known price be for it to still appear in the sector rankings? → A: No limit. The latest price known is used, whatever its age. (This replaces a 14-day limit chosen earlier the same day.)
- Q: How should a reader get straight to one sector on the longer home screen? → A: A row of sector buttons under the "Largest by sector" heading; pressing one scrolls to that sector, and nothing is hidden or filtered.

### Session 2026-12-30

- Owner's decision: keep the layout of one table per sector, and put a tab for each company size on top of the tables. (This replaces size headings inside each sector, all visible at once.)

## User Scenarios & Testing *(mandatory)*

### User Story 1 - See each sector's companies by size (Priority: P1)

A reader on the home screen, with no company open, looks at "Largest by sector". Above the sectors' tables is a tab for each company size, from mega cap to micro cap. The reader picks a size, sees each sector's largest companies of that size, one table per sector as before, and opens one.

**Why this priority**: This is the feature. Today each sector lists only its ten largest companies, which in most sectors are all mega caps, so smaller companies never appear.

**Independent Test**: With priced companies of several sizes in one sector, open the home screen and check that each company is under the right size's tab, that the tabs run from largest to smallest, and that pressing a company opens its report.

**Acceptance Scenarios**:

1. **Given** a sector with priced companies worth $200bn, $25bn, $5bn, $2bn and $400m, **When** the reader picks the tabs Mega cap, Large cap, Mid cap, Small cap and Micro cap in turn, **Then** that sector's table shows one of them each time, in that order.
2. **Given** several companies in the same sector and size group, **When** the reader views that sector's table under that size's tab, **Then** they are ordered by market value, largest first, and ranked from 1 within the group.
3. **Given** a sector with no priced company between $1bn and $3bn, **When** the reader picks Small cap, **Then** that sector has no table and no button, and it is back under the other sizes it has companies in.
4. **Given** a sector with 14 priced mid caps and 6 priced small caps, **When** the reader picks Mid cap and then Small cap, **Then** its table lists the ten largest mid caps, and then all six small caps.
5. **Given** a company listed in any size group, **When** the reader presses it, **Then** its report opens, as it does from today's ranking.
6. **Given** the reader is at the "Largest by sector" heading, **When** they press a sector's button there, **Then** the screen scrolls to that sector, and every other sector stays in place.
7. **Given** the reader has picked Small cap, **When** they make the window too narrow for the rankings and then wide again, **Then** Small cap is still picked.
8. **Given** the app has just been started, **When** the reader looks at "Largest by sector", **Then** Mega cap is picked.

---

### User Story 2 - Know what each size means (Priority: P2)

A reader who does not know where this app draws the line between a mid cap and a small cap can see the range each tab covers without leaving the home screen.

**Why this priority**: Size names have no universal definition, and these thresholds differ from some common ones. Without the ranges a reader could misread a group, but the grouping is already useful without them.

**Independent Test**: Look at the five tabs and check that the range on each matches the thresholds in FR-002.

**Acceptance Scenarios**:

1. **Given** the size tabs, **When** the reader looks at the Mid cap tab, picked or not, **Then** the range it covers, $3bn to $10bn, is stated on it.

---

### User Story 3 - Groups follow the prices (Priority: P3)

When newer prices arrive while the home screen is open, a company whose market value has crossed a threshold moves to its new group without the reader doing anything.

**Why this priority**: The rankings already re-sort as prices arrive. The groups must stay consistent with them, but crossings are rare on any given day.

**Independent Test**: Show a company just under a threshold, supply a price that takes it over, and check that it changes tab.

**Acceptance Scenarios**:

1. **Given** a company worth $9.8bn shown under Mid cap, **When** a new price takes it to $10.2bn, **Then** it appears under Large cap, in its place by value, and no longer under Mid cap.
2. **Given** that company was the only one in its former group, **When** it moves, **Then** its sector is no longer shown under the former size's tab.

---

### Edge Cases

- **A value exactly on a threshold**: $40bn is mega cap, $10bn is large cap, $3bn is mid cap and $1bn is micro cap (see FR-002).
- **A value that rounds to a threshold**: a company worth $39.97bn is shown as "$40.0B" but is a large cap. The group follows the exact value, not the rounded one displayed.
- **A company without a price**: it has no market value, so it is in no group. It joins one once a price is known.
- **A company whose latest known price is old**, because it no longer trades or the app has been offline: it is ranked at that price, as today.
- **A sector with no priced company**: it is not shown at all, as today.
- **A company whose listed share is a depositary share standing for several shares**: its price and share count do not go together, so its market value is unknown and it is in no group (see FR-014).
- **A company with no recognised sector**: it is in no sector's groups, and can still appear in the overall ranking, as today.
- **Only part of the market is priced**, because no daily closing prices are available: groups list the companies whose price is known, and smaller groups may be short or absent.
- **Prices still being read on launch**: neither the tabs nor any empty table is shown while waiting.
- **A size no priced company has, in any sector**: its tab stays, and says so when picked.
- **No sector has a priced company at all**: "Largest by sector" is left out, tabs included, as before.
- **A company under the keyboard focus moves within its sector's table, or its sector moves**: the focus moves with it. If the company leaves the table, the focus goes to the sector's heading, and not to another company. Not covered: a company that leaves while the app is in the background or a dialog is open. There the focus may return to the company that had it before.

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: The home screen's "Largest by sector" section MUST divide each sector's companies into size groups by market value, and show the groups of one size at a time: one table per sector, below a row of five tabs, one for each size.
- **FR-002**: Each company MUST be in exactly one size group, determined by its exact market value in US dollars:

  | Size group | Market value |
  |------------|--------------|
  | Mega cap | $40bn or more |
  | Large cap | $10bn or more, below $40bn |
  | Mid cap | $3bn or more, below $10bn |
  | Small cap | more than $1bn, below $3bn |
  | Micro cap | $1bn or less |

- **FR-003**: The tabs MUST run from the largest size to the smallest: mega, large, mid, small, micro. Mega cap MUST be picked when the app starts.
- **FR-004**: Within a size group, companies MUST be ordered by market value, largest first, with ranks starting at 1 in each group.
- **FR-005**: Each size group MUST list its ten largest companies, or all of them when it has fewer than ten. Under the picked size, all sectors and their companies MUST be visible without expanding anything.
- **FR-006**: Companies for each size group MUST be chosen from all priced companies in the sector, not only from the sector's largest, except those left out by FR-014. Each is valued at its latest known price, whatever its age.
- **FR-007**: A sector with no company of the picked size MUST NOT be shown. All five tabs MUST stay while any sector has a priced company, and one that no sector has a company for MUST say so when picked.
- **FR-008**: Each tab MUST show its size's name and the range of market values it covers, whether it is picked or not.
- **FR-009**: Each listed company MUST show what the sector ranking shows today (rank, ticker, name and market value) and MUST open that company's report when pressed.
- **FR-010**: Where a company's size relative to others is drawn, it MUST be relative to the largest company in the same size group, so that the smaller groups remain readable.
- **FR-011**: When prices change while the home screen is open, companies MUST move between groups, and sectors appear or disappear under the picked size, without any action from the reader. The picked tab MUST stay picked.
- **FR-012**: The grouping MUST NOT increase the number of individual live price requests the home screen makes. Groups are filled from prices already known.
- **FR-013**: The overall "Largest by market value" ranking MUST stay as it is, without size groups.
- **FR-014**: A company MUST be left out of the rankings when its market value is unknown because the listed share is a depositary share standing for several of the shares counted.
- **FR-015**: The "Largest by sector" section MUST have, between the tabs and the tables, one button for each sector shown, in the order the sectors are shown. Pressing one MUST scroll the home screen to that sector's heading without hiding or filtering anything. The buttons MUST be usable from the keyboard.
- **FR-016**: The tabs MUST all be in sight however narrow the pane is, MUST be usable from the keyboard, and MUST tell a screen reader which one is picked. The picked size MUST be kept until the app is closed, also while a narrow window leaves no room for the rankings.

### Key Entities

- **Size group**: one of five named ranges of market value. Has a name, a lower and an upper bound, and a position in the order from largest to smallest.
- **Ranked company**: a company with a known price and share count. Its market value is price times shares outstanding, and it belongs to at most one sector and exactly one size group.
- **Sector ranking**: one sector's ranked companies, divided into size groups.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 100% of companies listed in the sector rankings are under the tab matching their exact market value, including values exactly on a threshold.
- **SC-002**: With a full day of closing prices loaded, every sector is shown under the tab of every size for which it has at least one priced company not left out by FR-014.
- **SC-003**: A reader can find the largest small cap company of a given sector, and open its report, from the home screen in under 15 seconds.
- **SC-004**: The rankings appear on the home screen with no noticeable added delay: within 1 second of when they appear today, on the same data.
- **SC-005**: The home screen makes no more individual price requests than it does today.

## Assumptions

- "Per sectors, grouped by size" means one table per sector, as today, for the size picked above them.
- The description's ranges share their endpoints. A shared endpoint belongs to the larger group, following "40+bn is mega cap", except $1bn, which "1 and below is micro" puts in micro cap.
- Listing ten companies in each size group was chosen by the owner on 2026-12-29. With one size shown at a time, the home screen is about as long as before the feature.
- The sector buttons, chosen by the owner on 2026-12-29 when all sizes were on screen at once, stay: twelve tables are still several screens long.
- Thresholds are fixed and in US dollars. Letting the reader change them is out of scope.
- The feature covers only the sector rankings on the home screen. Filtering or sorting the company list by size, and showing a size label on a company's report, are out of scope.
- Market value, sectors, the exclusion of commodity trusts and the rule that a company's latest filing must be recent are all as in today's rankings.
- Smaller groups depend on closing prices for the whole market being loaded, which the app already supports. On 2026-12-29 the reader's own data held prices for about 4,000 companies and at least four companies in every size group of every sector.

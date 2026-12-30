# Data Model: Sector Rankings Grouped by Company Size

**Spec**: [spec.md](spec.md) | **Research**: [research.md](research.md)

Nothing new is stored. There is no table change, migration or new ingest: `schemaVersion` and
`extractorVersion` stay as they are.

## CompanySize (new enum, `lib/data/snapshot/company_size.dart`)

Declared from largest to smallest, which is also the display order (FR-003).

| Value | Market value | Name | Range label |
|-------|--------------|------|-------------|
| `mega` | $40bn or more | Mega cap | $40B or more |
| `large` | $10bn or more, below $40bn | Large cap | $10B to $40B |
| `mid` | $3bn or more, below $10bn | Mid cap | $3B to $10B |
| `small` | more than $1bn, below $3bn | Small cap | $1B to $3B |
| `micro` | $1bn or less | Micro cap | $1B or less |

- `CompanySize.of(marketCap)` returns exactly one value for any market value, using the unrounded
  figure (FR-002). The $1bn bound is the only one that belongs to the smaller group.
- The name and range label come from the ARB file. The amounts in the range come from the bounds.

## MarketLeader (moved to `lib/data/snapshot/market_leader.dart`)

One company in a ranking. It moves out of the view model's file so that the types below can use it.

| Field | Meaning |
|-------|---------|
| `company` | The filer |
| `quote` | Its last known price |
| `shares` | Its share count |
| `sector` | Its sector, or none |
| `marketCap` | Price times shares |
| `size` (new) | `CompanySize.of(marketCap)` |

It becomes `equatable` on its first four fields, so that two rankings of the same companies at the same
prices are equal.

## SizeGroup and SectorRanking (new, `lib/data/snapshot/sector_ranking.dart`)

| Type | Field | Rules |
|------|-------|-------|
| `SizeGroup` | `size` | One `CompanySize` |
| | `leaders` | 1 to 10 companies, largest first (FR-004, FR-005). Never empty (FR-007) |
| `SectorRanking` | `sector` | One `SicSector` |
| | `groups` | 1 to 5 groups, from mega to micro, at most one for each size |
| | `groupOf(size)` | The group of one size, or none: what the sector shows under that size's tab (FR-007) |

- Both are immutable and use `equatable`.
- `SectorRanking.rank(leaders)` builds the whole list from any set of companies. It drops companies
  without a sector, keeps `SicSector`'s order, and leaves out empty sectors and groups. It has no
  dependencies, so every grouping rule can be unit tested directly.
- A company's rank is its position in its group, from 1. `SizeGroup.shareOf(leader)` gives the length
  of its size bar, measured against the first company in the group (FR-010).

## MarketLeadersViewModel (changed)

| Member | Change |
|--------|--------|
| `leaders` | Same result as today: the ten largest of the candidates (FR-013) |
| `sectorRankings` | New. The `SectorRanking` list, replaced only when its content changes |
| `sectors`, `leadersIn` | Removed, replaced by `sectorRankings` |
| `selectedGroups` | New. Each sector that has companies of the picked size, with their group, in the order of `sectorRankings` (FR-007) |
| `selectedSize`, `selectSize(size)` | New. The `CompanySize` the tables are shown for: `mega` at first (FR-003), then whatever was picked last, until the app is closed (FR-016). Prices and data updates never change it (FR-011) |
| `reloadFigures()` | New. Reads the companies and prices again after a data update. `lib/app.dart` calls it where it already tells the other view models. It asks for no quote of its own, and does nothing if the rankings were never loaded. If a quote pass is under way, that pass starts over with the new companies, skipping prices that are fresh and companies already asked for without an answer |

## PriceRepo (extended)

| Member | Meaning |
|--------|---------|
| `allPrices()` | The last known price of every company, by CIK |
| `changes` | A stream that fires when any stored price is saved, replaced or cleared, whichever part of the app did it |

Both are implemented by `LocalPriceRepo`, through `AppDatabase`, and by `MemoryPriceRepo`.

## Who is ranked

| Step | Rule | Used for |
|------|------|----------|
| 1 | Has a recent filing, a share count and a symbol, as today | Everything |
| 2 | Is not a commodity trust, as today | Everything |
| 3 | Is not quoted per depositary share (FR-014), already applied by `sizeSamples` | Everything |
| 4a | Is a candidate by earnings, cash flow or revenue, as today | Price requests, overall ranking |
| 4b | Has a stored price, of any age (FR-006) | Sector rankings |

## How a company moves between groups

A company's group is never stored. It is worked out from the current price each time prices change:
when the day's closes land, when a quote arrives for the rankings, a list tile, a scan or a report, or
when the reader types or clears a price. The view model hears of all of them through
`PriceRepo.changes`, reads the stored prices again without asking for a quote, and builds both
rankings from scratch from them, so a company whose price is cleared leaves both. A company that crosses a threshold changes group and so shows under another tab, and a sector whose group is emptied is no longer shown under that tab (FR-011).

Closes that land while the rankings are still asking for quotes end that pass, since they make its
quotes unnecessary. A data update reloads the companies too. A price that changes during a quote pass,
for example because the reader types one, is not overwritten by that pass.

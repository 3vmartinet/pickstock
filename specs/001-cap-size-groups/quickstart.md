# Quickstart: Checking the Size Groups

**Spec**: [spec.md](spec.md) | **Data model**: [data-model.md](data-model.md)

## Before you start

- Flutter, stable channel, 3.47 or later.
- Dependencies and generated text:

  ```bash
  flutter pub get
  ```

  ```bash
  flutter gen-l10n
  ```

## Automated checks

Run the tests for this feature:

```bash
flutter test test/company_size_test.dart test/sector_ranking_test.dart test/all_prices_test.dart test/market_leaders_test.dart test/idle_view_test.dart
```

| Test file | What it proves |
|-----------|----------------|
| `test/company_size_test.dart` | Each threshold, and the values just either side of it, fall in the right group; range labels match the thresholds |
| `test/sector_ranking_test.dart` | Order of groups and companies, the limit of ten, empty groups left out, companies without a sector left out |
| `test/all_prices_test.dart` | All stored prices are returned, and every change to one is announced |
| `test/market_leaders_test.dart` | Companies beyond the candidates are ranked, one with an old price included, a price saved anywhere in the app moves a company, a data update is picked up, the overall ranking and the number of price requests are unchanged |
| `test/idle_view_test.dart` | The size tabs, their ranges and what each shows, by pointer and keyboard, a row opens its report, a sector button scrolls to its sector, the focus stays with its company as prices arrive, a data update reaches the pane, rows off screen are not built until the pane has the focus, Tab skips nobody wherever the pane is scrolled to, one and two columns both work, labels and contrast meet the guidelines |

Then run the full checks required by the constitution. They do not depend on each other:

```bash
dart format --output=none --set-exit-if-changed lib test tool
```

```bash
flutter analyze
```

```bash
flutter test
```

Expected: no formatting change, no analyzer issue, and every test passes. The full suite took about
50 seconds when this was written.

## Checking it in the app

This needs a loaded database and closing prices, so `env.json` must contain `MASSIVE_API_KEY`. Data loaded
before extractor version 15 still holds false share counts: the app asks to load it again at the first
launch, and the table below applies after that.

```bash
flutter run -d macos --dart-define-from-file=env.json
```

### Checking a copy

The command above opens, and writes to, the reader's own database. To leave that untouched, do this in a
copy of the project instead:

1. Give the app another identity: change `PRODUCT_BUNDLE_IDENTIFIER` in
   `macos/Runner/Configs/AppInfo.xcconfig`. The database lives in a folder named after it.
2. Put a copy of the database at `~/Library/Containers/<new identifier>/Data/Documents/pickstock.sqlite`.
3. Remove `com.apple.security.network.client` from `macos/Runner/DebugProfile.entitlements` and
   `macos/Runner/Release.entitlements`. Without it macOS lets the app reach no service. Otherwise it would
   look for a newer SEC archive, and by default download it (about 1.4 GB), which needs no key.
4. Run the app without `env.json`, so that it has no keys.

### What to look at

With no company open and a window wide enough to show the report pane:

| Do this | Expect |
|---------|--------|
| Scroll to "Largest by sector" | Five tabs from Mega cap to Micro cap, each with its range, and Mega cap picked. Under them the sector buttons, then one table per sector |
| Pick each tab in turn and look at Tech | Ten companies of that size, ranked from 1 |
| Pick Small cap and look at Automotive | Fewer than ten, as the sector has fewer |
| Pick a tab with Tab and Enter | The same happens, and the focus stays on the tab |
| Pick Small cap, make the window narrower than 1000 pixels, then wide again | Small cap is still picked |
| Look at Pharma & health under each of the five tabs | BeOne, Zai Lab, Akari, Silence and DBV do not appear |
| Compare "Largest by market value" with the previous build | The same ten companies, for the same prices |
| Press a small cap | Its report opens |
| From the top of the pane, find a given sector's largest small cap and open it | Done in under 15 seconds (SC-003) |
| Press each sector's button under "Largest by sector" | The screen scrolls to that sector's heading, and nothing is hidden |
| Reach the buttons with Tab and press Enter | The same happens |
| Narrow the pane until one column is left, then widen it | The layout changes without errors, and all five tabs stay in sight |
| Switch between light and dark themes | Tabs, ranges, headings and borders stay readable |
| Scroll quickly to the end and back | Scrolling stays smooth |

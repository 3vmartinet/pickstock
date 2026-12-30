# PickStock Constitution

## Core Principles

### I. Layered MVVM Architecture

The current architecture stands, and new features MUST fit into it.

- **Layers**: `lib/data` holds immutable models and enums, `lib/repo` holds data access and
  business services, and `lib/ui` holds screens, view models and widgets. `lib/data` and
  `lib/repo` MUST NOT import from `lib/ui`; `DependenciesRepo`, which wires the app together, is
  the only exception. New code in `lib/data` MUST NOT import from `lib/repo`, except `FormatRepo`.
- **View models**: each screen, and each complex widget with its own state, MUST have a
  `ChangeNotifier` view model supplied by `provider`. Widgets MUST contain only layout, animation,
  simple conditions and simple routing. Filtering, sorting and calculation belong in the view
  model or below it.
- **Reading state**: widgets MUST use `context.read`, `context.select` and `context.watch`, not
  `Consumer` or `Selector`. `select` is preferred wherever a widget needs only part of a model.
- **Repositories**: external data MUST be reached through a class in `lib/repo`. SQL and drift
  queries MUST stay in `lib/repo/db` or a repository; a view model may call a named query method.
  A repository with more than one implementation MUST have an `abstract interface class`, and be
  registered under that type.
- **Dependency injection**: dependencies MUST be registered in `DependenciesRepo` and read through
  top-level private getters, such as `PriceRepo get _priceRepo => GetIt.I.get<PriceRepo>();`.
- **State and failures**: a screen with several distinct states MUST model them as a sealed class
  and render them with an exhaustive `switch`. Expected failures MUST be typed exceptions carrying
  a failure enum, as `QuoteException` does, and MUST be shown to the reader or logged.

**Rationale**: one predictable shape keeps features easy to find, test and change. It also matches
the layered MVVM architecture that Flutter's own architecture guide recommends.

### II. Modern Flutter, Adopted Incrementally

New code MUST use current Flutter and Dart techniques. Existing code is modernised as features
touch it, not in sweeping rewrites.

- New code MUST NOT use an API that is deprecated in the installed stable SDK, and MUST follow the
  replacement in Flutter's migration guide.
- Material and Cupertino MUST come from `material_ui` and `cupertino_ui`, never from
  `package:flutter/material.dart` or `package:flutter/cupertino.dart`.
- New code SHOULD use language features available at the SDK version in `pubspec.yaml` when they
  make it shorter or safer: sealed classes, patterns, switch expressions, records and enhanced
  enums.
- Even gaps between children MUST use the `spacing` property, not `Gap` or `SizedBox` spacers.
- When a feature changes existing code, the parts it changes MUST meet this constitution. A wider
  migration MUST be its own change, with its own specification or plan.
- A plan that introduces a technique new to this project MUST name it, say what it replaces, and
  link to the official documentation for it.

**Rationale**: the project stays current without the risk and noise of large rewrites, and each
modernisation arrives with a feature that exercises it.

### III. Official and Broadly Accepted Packages First

A maintained package is preferred over custom code for any problem that is not specific to
PickStock. Choose in this order:

1. What the Flutter and Dart SDKs already provide.
2. A package already in `pubspec.yaml`, including the internal `fluf` toolkit.
3. A package published by `flutter.dev`, `dart.dev` or another official Google publisher.
4. A Flutter Favorite.
5. A community package that is broadly accepted.

- "Broadly accepted" means all of the following: a permissive licence, a stable release within the
  last 12 months, wide use shown on pub.dev, and support for macOS and Linux.
- A plan that adds a dependency MUST record which step it comes from, that it meets these criteria,
  and why an earlier step was not enough.
- Custom code for a problem that a qualifying package solves MUST be justified in the plan.
- Dependencies MUST use caret ranges, and `pubspec.lock` MUST be committed. A dependency that is no
  longer used MUST be removed.

**Rationale**: maintained packages bring fixes, documentation and platform support that this
project would otherwise have to provide itself. Each one is also a long-term commitment.

### IV. shadcn_flutter Is the UI Toolkit

- UI MUST be built from `shadcn_flutter` components. Before writing a custom widget, check the
  component catalogue shipped with the resolved package version, in `skills/shadcn-flutter/`. A
  plan that includes a custom widget MUST say which components were considered.
- A Material or Cupertino widget may be used only where `shadcn_flutter` has no equivalent, and
  MUST be imported with `show`.
- Spacing, sizes, durations and colours outside the colour scheme MUST be defined in `ThemeRepo`.
  Raw `Color` values MUST NOT appear anywhere else. A `TextStyle` in a widget MUST be built from
  `ThemeRepo` tokens and theme colours.
- Text and icons SHOULD be styled with the toolkit's extensions, such as `.small()`, `.muted()`
  and `.iconSmall()`. Icons SHOULD come from `LucideIcons`.
- A style applied to every instance of a component SHOULD be set with `ComponentTheme`.
- Every feature MUST work in both the light and dark themes.
- Where the toolkit's documentation differs from this constitution, this constitution applies. In
  particular, use `spacing` rather than `Gap`, and `provider` rather than the toolkit's `Data` and
  `Model` state widgets.
- `shadcn_flutter` is below version 1.0, so any release may break the app. An upgrade MUST be its
  own change, made after reading its changelog.

**Rationale**: a single toolkit and a single source of design values keep the app consistent and
make a change of look a change in one place.

### V. Every Layer Is Tested

- New logic in models, repositories and view models MUST have unit tests. New or changed UI
  behaviour MUST have widget tests.
- A bug fix MUST include a test that fails without the fix.
- Tests MUST use fakes and the shared helpers in `test/support`, with an in-memory database. They
  MUST NOT read or write the real database.
- The default suite MUST run offline. A test that calls a real service MUST live in a
  `test/live_*_test.dart` file and be skipped when its key or service is missing.
- A test that waits on real database queries MUST use `test`, not `testWidgets`, whose fake clock
  never lets them finish.
- Boundary values named in a specification MUST each have a test.
- An end-to-end flow that widget tests cannot cover SHOULD use the official `integration_test`
  package.

**Rationale**: the app's value rests on its figures being right, and most mistakes in them are
invisible on screen.

### VI. Performance and Accessibility by Default

- `build` methods MUST NOT do repeated or costly work. Widgets MUST be `const` where possible, and
  large ones MUST be split into small widget classes rather than helper methods.
- A list or grid whose length depends on data, and which can outgrow the window, MUST build its
  items lazily with a builder or sliver.
- Work that can take longer than one frame (16 ms), such as parsing large files, MUST run off the
  main isolate.
- Layout MUST respond to the window or parent size, through the helpers in
  `responsive_extensions.dart` or `LayoutBuilder`, never to the type of device.
- Every new interactive control MUST be usable by keyboard and have a text or semantic label.
- New text MUST have a contrast of at least 4.5:1, or 3:1 when large. Colour MUST NOT be the only
  way that information is conveyed.
- New screens and components SHOULD be tested with Flutter's `meetsGuideline` checks for labels
  and contrast.

**Rationale**: these are the defaults Flutter's performance and accessibility guides recommend, and
they are far cheaper to build in than to add later.

## Technology and Data Constraints

**Platforms**: macOS and Linux. Web is not supported. Code SHOULD NOT block a later Android or iOS
version without a stated reason.

**Established choices**: these are settled. Where Flutter's documentation recommends something
else, the project's choice applies until this constitution is amended.

| Concern | This project uses | Instead of |
|---------|-------------------|------------|
| Dependency injection | `get_it`, with `provider` for view models | `provider` alone |
| Navigation | the `AppRoute` enum and named routes | `go_router` |
| Failures | typed exceptions and sealed states | `Result` objects |
| Models | hand-written immutable classes, with `equatable` | `freezed`, `built_value` |
| Storage | `drift` on SQLite | other databases |

**Data rules**:

- The app is local first: stored data MUST be shown without waiting for the network, and missing
  keys or a lost connection MUST NOT stop the rest of the app from working.
- A figure that is not known MUST be shown as unknown, never as zero or as a guess.
- A change to the database tables MUST raise `schemaVersion` and include a tested migration. A
  change to what the extracted figures mean MUST raise `extractorVersion`.
- Watchlists, settings, saved reports and prices typed by the reader MUST survive updates.
- Calls to rate-limited services MUST stay within the existing request budget.

**Text**: every user-facing string MUST be in the ARB files and read through `context.strings`.
Product names and hidden placeholder text are exempt. Numbers and dates MUST be formatted by
`FormatRepo`.

**Secrets**: keys MUST come from `env.json` or build-time variables. They MUST NOT be committed,
logged or shown on screen.

**Logging**: use `logInfo`, `logFine`, `logWarning` and `logSevere`, never `print`.

## Development Workflow and Quality Gates

**Planning**: every plan MUST include a Constitution Check that covers each principle. A departure
MUST be recorded in the plan with its reason and the simpler alternative that was rejected.

**Documentation first**: before using an unfamiliar Flutter API or `shadcn_flutter` component,
consult its current official documentation rather than relying on memory.

**Before a change is complete**, all of these MUST be true:

1. `dart format --output=none --set-exit-if-changed lib test tool` reports no change.
2. `flutter analyze` reports no issue. An `// ignore` MUST name one rule and be limited to the line
   that needs it.
3. `flutter test` passes.
4. Generated code is up to date: `dart run build_runner build` after a change to the database
   tables, and `flutter gen-l10n` after a change to the ARB files.
5. A visible change has been checked in the running app, or the change says that it was not.
6. The README is updated where it describes behaviour that has changed.

**Comments**: a comment MUST explain why the code is as it is, not repeat what it does. New public
classes and members whose purpose is not obvious from their name MUST have a `///` comment.

**Scope**: a change MUST stay within its specification. Unrelated clean-up belongs in a separate
change.

## Governance

**Authority**: this constitution takes precedence over other practices in this repository. It builds
on the shared `fluf` guidelines in `../fluf/doc/CONSTITUTION.md`, which apply wherever this document
is silent. Where the two differ, this document applies. Flutter's official documentation is the
next reference after them.

Two shared guidelines do not apply here. `fluf`'s `BuildContext` extensions clash with those of
`shadcn_flutter`, so the project's own extensions are used. There is no `CrashRepo`, so failures are
logged as described above.

**Amendments**: an amendment MUST be made in this file, state its reason, and be approved by the
project owner. If existing code no longer complies, the amendment MUST say whether that code is
migrated at once or when it is next changed.

**Versioning**: this document uses semantic versioning.

- MAJOR: a principle is removed, or redefined in an incompatible way.
- MINOR: a principle or section is added, or guidance is materially expanded.
- PATCH: wording is clarified without changing the meaning.

**Compliance**: every plan and every code review MUST check the change against this constitution.
Existing code that does not comply is not a defect by itself; it MUST be brought into line when a
feature changes it. The established choices above SHOULD be reviewed whenever the minimum Flutter
version is raised.

**Version**: 1.0.0 | **Ratified**: 2026-12-29 | **Last Amended**: 2026-12-29

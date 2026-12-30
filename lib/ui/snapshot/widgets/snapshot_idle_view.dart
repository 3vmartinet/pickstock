import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:pickstock/data/snapshot/company.dart';
import 'package:pickstock/data/snapshot/company_size.dart';
import 'package:pickstock/data/snapshot/market_leader.dart';
import 'package:pickstock/data/snapshot/sector_ranking.dart';
import 'package:pickstock/data/snapshot/sic_sector.dart';
import 'package:pickstock/l10n/localization_extensions.dart';
import 'package:pickstock/repo/format_repo.dart';
import 'package:pickstock/repo/sec/ticker_directory_repo.dart';
import 'package:pickstock/repo/theme_repo.dart';
import 'package:pickstock/ui/responsive_extensions.dart';
import 'package:pickstock/ui/snapshot/market_leaders_view_model.dart';
import 'package:pickstock/ui/snapshot/snapshot_view_model.dart';
import 'package:pickstock/ui/widgets/section_header.dart';
import 'package:provider/provider.dart';
import 'package:shadcn_flutter/shadcn_flutter.dart';
import 'package:shadcn_flutter/shadcn_flutter_extension.dart';

FormatRepo get _formatRepo => GetIt.I.get<FormatRepo>();
TickerDirectoryRepo get _directory => GetIt.I.get<TickerDirectoryRepo>();

/// Where the size tabs with the sector buttons, and the sectors' first company,
/// come in the Tab order. What stands above them comes before both.
const double _sectorButtonsTabOrder = 1;
const double _firstCompanyTabOrder = 2;

/// Moves the focus to [node] and scrolls it into view.
///
/// The default scrolls only the way the focus is going, but with two columns
/// the next company can be above the last one.
void _focusInView(
  FocusNode node, {
  ScrollPositionAlignmentPolicy? alignmentPolicy,
  double? alignment,
  Duration? duration,
  Curve? curve,
}) {
  node.requestFocus();
  _scrollIntoView(node, duration: duration, curve: curve);
}

/// Scrolls to [node], whichever way it is.
void _scrollIntoView(FocusNode? node, {Duration? duration, Curve? curve}) {
  final context = node?.context;
  if (context == null) return;
  // Each does nothing unless the control is beyond its own edge.
  for (final edge in const [
    ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
  ]) {
    unawaited(
      Scrollable.ensureVisible(
        context,
        alignmentPolicy: edge,
        duration: duration ?? Duration.zero,
        curve: curve ?? Curves.ease,
      ),
    );
  }
}

/// What the report pane shows before a company is opened: a short
/// introduction, the companies opened last, and the largest companies by
/// market value, overall and in each sector for a chosen size, as somewhere to
/// start.
///
/// Scrolls itself: the sectors can hold over a hundred rows, which are built
/// only as they come into view until a control in here has the focus.
class SnapshotIdleView extends StatefulWidget {
  const SnapshotIdleView({super.key});

  @override
  State<SnapshotIdleView> createState() => _SnapshotIdleViewState();
}

class _SnapshotIdleViewState extends State<SnapshotIdleView> {
  final FocusNode _pane = FocusNode(
    debugLabel: 'SnapshotIdleView',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// Whether the rows out of view are built as well, from the first time a
  /// control in here has the focus. Tab skips a row that is not built, and the
  /// focus is lost with one that is discarded.
  bool _buildsAllRows = false;

  @override
  void initState() {
    super.initState();
    // Each return to the empty pane brings the ranking up to date, no more
    // often than the prices themselves go stale. After the frame, because
    // starting it notifies, and this is the middle of a build.
    final leaders = context.read<MarketLeadersViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) => leaders.ensureFresh());
  }

  @override
  void dispose() {
    _pane.dispose();
    super.dispose();
  }

  void _onFocusChange(bool hasFocus) {
    if (!hasFocus) return;
    final keyboard = HardwareKeyboard.instance;
    final isTabbing = keyboard.logicalKeysPressed.contains(
      LogicalKeyboardKey.tab,
    );
    // Tab from outside the pane is handled by the app's own policy, which
    // scrolls one way only. Focus that merely returns, as it does with the
    // window, leaves the reader where they were.
    if (isTabbing) _scrollIntoView(primaryFocus);
    if (_buildsAllRows) return;
    setState(() => _buildsAllRows = true);
    // Shift+Tab chose the last row there was, which is not the last there is.
    if (isTabbing && keyboard.isShiftPressed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _focusLastCompany());
    }
  }

  void _focusLastCompany() {
    if (!mounted || !_pane.hasFocus) return;
    FocusNode? last;
    var lastOrder = _firstCompanyTabOrder;
    for (final node in _pane.traversalDescendants) {
      final order = FocusTraversalOrder.maybeOf(node.context!);
      if (order is NumericFocusOrder && order.order >= lastOrder) {
        last = node;
        lastOrder = order.order;
      }
    }
    if (last != null) _focusInView(last);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = context.pageGutter;
        final inset = math.max(
          gutter,
          (constraints.maxWidth - ThemeRepo.idleSectionMaxWidth) / 2,
        );
        final padding = EdgeInsets.symmetric(horizontal: inset);
        // Ordered by number, not by where things are drawn: slivers out of
        // view all report the same place, which would send Tab from one sector
        // straight past the rest.
        return Focus(
          focusNode: _pane,
          includeSemantics: false,
          onFocusChange: _onFocusChange,
          child: FocusTraversalGroup(
            policy: OrderedTraversalPolicy(requestFocusCallback: _focusInView),
            child: CustomScrollView(
              scrollCacheExtent: _buildsAllRows
                  ? const ScrollCacheExtent.pixels(ThemeRepo.idleCacheExtent)
                  : null,
              slivers: [
                SliverPadding(
                  padding: padding.copyWith(
                    top: gutter + ThemeRepo.spaceXLarge,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: FocusTraversalOrder(
                      order: const NumericFocusOrder(0),
                      child: FocusTraversalGroup(
                        policy: ReadingOrderTraversalPolicy(
                          requestFocusCallback: _focusInView,
                        ),
                        child: const Column(
                          spacing: ThemeRepo.spaceXLarge,
                          children: [
                            _IdleIntro(),
                            _RecentCompanies(),
                            _MarketLeaders(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: padding.copyWith(
                    top: ThemeRepo.spaceXLarge,
                    bottom: gutter + ThemeRepo.spaceXLarge,
                  ),
                  sliver: _SectorLeaders(
                    width: constraints.maxWidth - inset * 2,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _IdleIntro extends StatelessWidget {
  const _IdleIntro();

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: ThemeRepo.idleProseMaxWidth),
      child: Column(
        spacing: ThemeRepo.spaceMedium,
        children: [
          Container(
            padding: const EdgeInsets.all(ThemeRepo.spaceMedium),
            decoration: BoxDecoration(
              color: context.theme.colorScheme.muted,
              borderRadius: context.theme.borderRadiusLg,
            ),
            child: const Icon(LucideIcons.chartLine)
                .iconXLarge()
                .iconMutedForeground(),
          ),
          Column(
            spacing: ThemeRepo.spaceSmall,
            children: [
              Text(context.strings.idleTitle).h3().textCenter(),
              Text(context.strings.idleBody).muted().small().textCenter(),
            ],
          ),
        ],
      ),
    );
  }
}

/// A titled block below the introduction, held to the section width.
class _IdleSection extends StatelessWidget {
  const _IdleSection({
    required this.icon,
    required this.title,
    required this.child,
  });

  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(
        maxWidth: ThemeRepo.idleSectionMaxWidth,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ThemeRepo.spaceSmall + ThemeRepo.spaceXSmall,
        children: [
          SectionHeader(icon: icon, title: title),
          child,
        ],
      ),
    );
  }
}

/// The companies opened last, most recent first. Nothing at all until one
/// has been opened.
class _RecentCompanies extends StatelessWidget {
  const _RecentCompanies();

  @override
  Widget build(BuildContext context) {
    final tickers = context.select<SnapshotViewModel, List<String>>(
      (viewModel) => viewModel.recentTickers,
    );
    if (tickers.isEmpty) return const SizedBox.shrink();

    return _IdleSection(
      icon: LucideIcons.history,
      title: context.strings.idleRecentTitle,
      child: Wrap(
        spacing: ThemeRepo.spaceSmall,
        runSpacing: ThemeRepo.spaceSmall,
        children: [
          for (final ticker in tickers)
            _RecentChip(ticker: ticker, name: _nameOf(ticker)),
        ],
      ),
    );
  }

  /// The registrant's name, or `null` before the directory is read or once
  /// the symbol has left it.
  static String? _nameOf(String ticker) {
    if (!GetIt.I.isRegistered<TickerDirectoryRepo>()) return null;
    final directory = _directory;
    if (!directory.isLoaded) return null;
    final company = directory.lookup(ticker);
    return company == null || company.name == ticker ? null : company.name;
  }
}

class _RecentChip extends StatelessWidget {
  const _RecentChip({required this.ticker, required this.name});

  final String ticker;
  final String? name;

  @override
  Widget build(BuildContext context) {
    final name = this.name;
    return OutlineButton(
      size: ButtonSize.small,
      onPressed: () => context.read<SnapshotViewModel>().search(ticker),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: ThemeRepo.spaceSmall,
        children: [
          Text(ticker).mono().semiBold(),
          if (name != null)
            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: ThemeRepo.recentNameMaxWidth,
              ),
              child: Text(name).muted().singleLine().ellipsis(),
            ),
        ],
      ),
    );
  }
}

/// The largest companies of all by market value.
class _MarketLeaders extends StatelessWidget {
  const _MarketLeaders();

  @override
  Widget build(BuildContext context) {
    final leaders = context.select<MarketLeadersViewModel, List<MarketLeader>>(
      (viewModel) => viewModel.leaders,
    );
    final isLoading = context.select<MarketLeadersViewModel, bool>(
      (viewModel) => viewModel.isLoading,
    );
    if (leaders.isEmpty && !isLoading) return const SizedBox.shrink();

    final newest = leaders.isEmpty
        ? null
        : leaders
              .map((leader) => leader.quote.asOf)
              .reduce((a, b) => a.isAfter(b) ? a : b);

    return _IdleSection(
      icon: LucideIcons.trophy,
      title: context.strings.idleLeadersTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ThemeRepo.spaceSmall,
        children: [
          // Sectors tagged here only: the rankings below are each one sector
          // already, and say so in their heading.
          _LeaderTable(leaders: leaders, showsSector: true),
          if (newest != null)
            Text(
              context.strings.idleLeadersNote(_formatRepo.timeOrDate(newest)),
            ).muted().xSmall(),
        ],
      ),
    );
  }
}

/// A tab for each company size, and below them each sector's largest companies
/// of that size, in the order the sector filter lists them, two sectors to a
/// row where there is room.
///
/// A sliver, so that only the rows in view need to be built.
class _SectorLeaders extends StatefulWidget {
  const _SectorLeaders({required this.width});

  /// The width the sectors share.
  final double width;

  @override
  State<_SectorLeaders> createState() => _SectorLeadersState();
}

class _SectorLeadersState extends State<_SectorLeaders> {
  /// Each sector's heading, for its button to go to. Not a stop for the Tab
  /// key, which goes on from there to the sector's companies.
  final Map<SicSector, FocusNode> _headings = {
    for (final sector in SicSector.values)
      sector: FocusNode(debugLabel: sector.name, skipTraversal: true),
  };

  @override
  void dispose() {
    for (final heading in _headings.values) {
      heading.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasRankings = context.select<MarketLeadersViewModel, bool>(
      (viewModel) => viewModel.sectorRankings.isNotEmpty,
    );
    if (!hasRankings) return const SliverToBoxAdapter();

    final size = context.select<MarketLeadersViewModel, CompanySize>(
      (viewModel) => viewModel.selectedSize,
    );
    final groups = context
        .select<MarketLeadersViewModel, List<(SicSector, SizeGroup)>>(
          (viewModel) => viewModel.selectedGroups,
        );
    final hasTwoColumns =
        groups.length > 1 &&
        widget.width >=
            ThemeRepo.sectorColumnMinWidth * 2 + ThemeRepo.spaceMedium;
    final sectors = [
      for (final (index, (sector, group)) in groups.indexed)
        _SectorSliver(
          // Sectors appear as prices arrive: one that moves down or into the
          // other column to make room keeps the focus it holds.
          key: GlobalObjectKey(_headings[sector]!),
          sector: sector,
          group: group,
          heading: _headings[sector]!,
          firstTabOrder: _firstCompanyTabOrder + index * marketLeaderCount,
        ),
    ];
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: _IdleSection(
            icon: LucideIcons.layoutGrid,
            title: context.strings.idleSectorLeadersTitle,
            child: FocusTraversalOrder(
              order: const NumericFocusOrder(_sectorButtonsTabOrder),
              child: FocusTraversalGroup(
                policy: ReadingOrderTraversalPolicy(
                  requestFocusCallback: _focusInView,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: ThemeRepo.spaceMedium,
                  children: [
                    _SizeTabs(selected: size),
                    if (groups.isEmpty)
                      Text(context.strings.idleSizeEmpty).muted().small()
                    else
                      Wrap(
                        spacing: ThemeRepo.spaceSmall,
                        runSpacing: ThemeRepo.spaceSmall,
                        children: [
                          for (final (sector, _) in groups)
                            _SectorButton(
                              key: ValueKey(sector),
                              sector: sector,
                              heading: _headings[sector]!,
                              onPressed: () => _scrollTo(sector),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (!hasTwoColumns)
          ...sectors
        else
          for (var i = 0; i < sectors.length; i += 2)
            SliverCrossAxisGroup(
              slivers: [
                sectors[i],
                const SliverConstrainedCrossAxis(
                  maxExtent: ThemeRepo.spaceMedium,
                  sliver: SliverToBoxAdapter(),
                ),
                if (i + 1 < sectors.length)
                  sectors[i + 1]
                else
                  const SliverToBoxAdapter(),
              ],
            ),
      ],
    );
  }

  void _scrollTo(SicSector sector) {
    final heading = _headings[sector];
    final headingContext = heading?.context;
    if (heading == null || headingContext == null) return;
    heading.requestFocus();
    unawaited(
      Scrollable.ensureVisible(
        headingContext,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : ThemeRepo.entranceDuration,
      ),
    );
  }
}

/// The five company sizes, each with the market values it covers.
///
/// Buttons rather than [Tabs], whose tabs the keyboard cannot reach. They wrap
/// where the pane is too narrow for all five: one out of sight is not found.
class _SizeTabs extends StatelessWidget {
  const _SizeTabs({required this.selected});

  final CompanySize selected;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.muted,
        borderRadius: theme.borderRadiusLg,
      ),
      child: Padding(
        padding: const EdgeInsets.all(ThemeRepo.spaceXSmall),
        child: Wrap(
          children: [
            for (final size in CompanySize.values)
              _SizeTab(size: size, isSelected: size == selected),
          ],
        ),
      ),
    );
  }
}

class _SizeTab extends StatelessWidget {
  const _SizeTab({required this.size, required this.isSelected});

  final CompanySize size;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final background = context.theme.colorScheme.background;
    return Semantics(
      button: true,
      selected: isSelected,
      inMutuallyExclusiveGroup: true,
      child: SelectedButton(
        value: isSelected,
        onChanged: (_) =>
            context.read<MarketLeadersViewModel>().selectSize(size),
        // Filled as the picked one of [Tabs] is: an outline alone does not
        // show on the strip behind it.
        selectedStyle: const ButtonStyle.outline().withBackgroundColor(
          color: background,
          hoverColor: background,
          focusColor: background,
        ),
        child: Column(
          children: [
            Text(size.getLabel(context.strings)).small().semiBold(),
            Text(size.getRange(context.strings)).xSmall(),
          ],
        ),
      ),
    );
  }
}

class _SectorButton extends StatelessWidget {
  const _SectorButton({
    super.key,
    required this.sector,
    required this.heading,
    required this.onPressed,
  });

  final SicSector sector;

  /// Goes away with this button, and leaves nothing focused.
  final FocusNode heading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlineButton(
      size: ButtonSize.small,
      onPressed: onPressed,
      child: _FocusBequest(
        heir: heading,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: ThemeRepo.spaceSmall,
          children: [
            Icon(sector.icon).iconSmall(),
            Flexible(
              child: Text(sector.getLabel(context.strings))
                  .singleLine()
                  .ellipsis(),
            ),
          ],
        ),
      ),
    );
  }
}

/// One sector: its heading, then its companies of the chosen size.
class _SectorSliver extends StatelessWidget {
  const _SectorSliver({
    super.key,
    required this.sector,
    required this.group,
    required this.heading,
    required this.firstTabOrder,
  });

  final SicSector sector;
  final SizeGroup group;
  final FocusNode heading;

  /// Where the first company comes in the Tab order, right after the heading.
  final double firstTabOrder;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: FocusTraversalOrder(
            order: NumericFocusOrder(firstTabOrder - 0.5),
            child: Focus(
              focusNode: heading,
              child: _FocusBequest(
                heir: heading,
                child: Semantics(
                  header: true,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: ThemeRepo.spaceMedium,
                      bottom: ThemeRepo.spaceSmall,
                    ),
                    child: Row(
                      spacing: ThemeRepo.spaceSmall,
                      children: [
                        Icon(sector.icon).iconSmall().iconMutedForeground(),
                        Flexible(
                          child: Text(sector.getLabel(context.strings))
                              .small()
                              .muted()
                              .semiBold()
                              .singleLine()
                              .ellipsis(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        _SizeGroupSliver(
          group: group,
          heading: heading,
          firstTabOrder: firstTabOrder,
        ),
      ],
    );
  }
}

/// One size group's companies in a bordered table, whose rows are built as the
/// pane asks for them.
class _SizeGroupSliver extends StatelessWidget {
  const _SizeGroupSliver({
    required this.group,
    required this.heading,
    required this.firstTabOrder,
  });

  final SizeGroup group;

  /// Takes the focus from a row that goes away with it.
  final FocusNode heading;

  final double firstTabOrder;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final line = BorderSide(color: theme.colorScheme.border);
    final radius = theme.borderRadiusLg;
    final last = group.leaders.length - 1;

    Widget rowAt(int index) => _LeaderRow(
      rank: index + 1,
      leader: group.leaders[index],
      share: group.shareOf(group.leaders[index]),
      showsSector: false,
      focusHeir: heading,
    );

    return DecoratedSliver(
      position: DecorationPosition.foreground,
      decoration: BoxDecoration(
        border: Border.fromBorderSide(line),
        borderRadius: radius,
      ),
      sliver: SliverPrototypeExtentList.builder(
        // Laid out for its height and never shown, so it must not be a stop
        // for the Tab key.
        prototypeItem: ExcludeFocus(child: rowAt(0)),
        itemCount: group.leaders.length,
        // The focus stays with a company whose rank changes, and never passes
        // to the one that takes its place.
        findChildIndexCallback: (key) {
          final index = group.leaders.indexWhere(
            (leader) => ValueKey(leader.company.cik) == key,
          );
          return index < 0 ? null : index;
        },
        itemBuilder: (context, index) => FocusTraversalOrder(
          key: ValueKey(group.leaders[index].company.cik),
          order: NumericFocusOrder(firstTabOrder + index),
          child: ClipRRect(
            // A sliver cannot be clipped, so the end rows carry its corners.
            borderRadius: BorderRadius.only(
              topLeft: index == 0 ? radius.topLeft : Radius.zero,
              topRight: index == 0 ? radius.topRight : Radius.zero,
              bottomLeft: index == last ? radius.bottomLeft : Radius.zero,
              bottomRight: index == last ? radius.bottomRight : Radius.zero,
            ),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: index == 0 ? null : Border(top: line),
              ),
              child: rowAt(index),
            ),
          ),
        ),
      ),
    );
  }
}

/// A ranking in a bordered table, each row with a bar for its size against
/// the first. Placeholder rows while [leaders] is still empty.
class _LeaderTable extends StatelessWidget {
  const _LeaderTable({required this.leaders, this.showsSector = false});

  final List<MarketLeader> leaders;

  /// Whether each row carries its company's sector as a tag.
  final bool showsSector;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final rows = leaders.isEmpty
        ? [for (var i = 0; i < marketLeaderCount; i++) const _LeaderSkeleton()]
        : [
            for (final (index, leader) in leaders.indexed)
              _LeaderRow(
                rank: index + 1,
                leader: leader,
                share: leader.shareOf(leaders.first),
                showsSector: showsSector,
              ),
          ];

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.border),
        borderRadius: theme.borderRadiusLg,
      ),
      child: ClipRRect(
        borderRadius: theme.borderRadiusLg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, row) in rows.indexed) ...[
              if (index > 0) const Divider(),
              row,
            ],
          ],
        ),
      ),
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({
    required this.rank,
    required this.leader,
    required this.share,
    required this.showsSector,
    this.focusHeir,
  });

  final int rank;
  final MarketLeader leader;

  /// This company's market value as a fraction of the largest one's.
  final double share;

  final bool showsSector;

  /// Where the focus goes when this row goes away with it.
  final FocusNode? focusHeir;

  @override
  Widget build(BuildContext context) {
    final Company company = leader.company;
    // The tables clip their rows, so the focus ring is drawn inside the row
    // rather than around it, where it would be cut away.
    return ComponentTheme(
      data: const FocusOutlineTheme(align: 0),
      child: GhostButton(
        shape: ButtonShape.rectangle,
        alignment: AlignmentDirectional.centerStart,
        onPressed: () =>
            context.read<SnapshotViewModel>().search(company.ticker),
        child: _FocusBequest(
          heir: focusHeir,
          child: LayoutBuilder(
            builder: (context, constraints) => Row(
              spacing: ThemeRepo.spaceMedium,
              children: [
                SizedBox(
                  width: ThemeRepo.reportRankWidth,
                  child: Text('$rank').muted().xSmall().mono(),
                ),
                SizedBox(
                  width: ThemeRepo.reportTickerWidth,
                  child: Text(company.ticker)
                      .mono()
                      .small()
                      .semiBold()
                      .singleLine(),
                ),
                Expanded(
                  child: Row(
                    spacing: ThemeRepo.spaceSmall,
                    children: [
                      // The name gives way before the tag does: a cut name is
                      // still recognisable beside its ticker, a cut tag is not.
                      Flexible(
                        child: Text(company.name)
                            .small()
                            .singleLine()
                            .ellipsis(),
                      ),
                      if (leader.sector case final sector? when showsSector)
                        _SectorTag(sector),
                    ],
                  ),
                ),
                if (constraints.maxWidth >= ThemeRepo.leaderBarMinRowWidth)
                  _ShareBar(share),
                SizedBox(
                  width: ThemeRepo.leaderCapWidth,
                  child: Text(_formatRepo.marketValue(leader.marketCap))
                      .small()
                      .semiBold()
                      .mono()
                      .singleLine()
                      .textEnd(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hands the focus of the control around it to [heir] when that control is
/// removed.
///
/// Flutter would hand it to the control focused before: in a ranking that is
/// another company, which Enter would then open.
class _FocusBequest extends StatefulWidget {
  const _FocusBequest({required this.heir, required this.child});

  /// Left with nothing to do where this is `null`. A control can be its own
  /// heir: the focus then goes nowhere when it is removed.
  final FocusNode? heir;
  final Widget child;

  @override
  State<_FocusBequest> createState() => _FocusBequestState();
}

class _FocusBequestState extends State<_FocusBequest> {
  FocusNode? _control;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _control = Focus.maybeOf(context);
  }

  @override
  void dispose() {
    // Children are disposed before their parents, so the control still has the
    // focus here.
    if (widget.heir case final heir? when _control?.hasPrimaryFocus ?? false) {
      // Forgets the companies focused before. The scope is left with the focus
      // when the heir goes away as well.
      _control!.unfocus();
      if (heir.context?.mounted ?? false) heir.requestFocus();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A company's sector, as the sector filter names and draws it.
class _SectorTag extends StatelessWidget {
  const _SectorTag(this.sector);

  final SicSector sector;

  @override
  Widget build(BuildContext context) {
    return OutlineBadge(
      leading: Icon(sector.icon).iconXSmall(),
      child: Text(sector.getLabel(context.strings)).singleLine(),
    );
  }
}

/// How large a company is next to the largest, as a filled track.
class _ShareBar extends StatelessWidget {
  const _ShareBar(this.share);

  final double share;

  @override
  Widget build(BuildContext context) {
    final colours = context.theme.colorScheme;
    return SizedBox(
      width: ThemeRepo.leaderBarWidth,
      height: ThemeRepo.leaderBarHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colours.muted,
          borderRadius: BorderRadius.circular(ThemeRepo.leaderBarHeight / 2),
        ),
        child: FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: share.clamp(0.02, 1),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colours.primary,
              borderRadius: BorderRadius.circular(
                ThemeRepo.leaderBarHeight / 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A row-shaped stand-in while the stored prices are read.
class _LeaderSkeleton extends StatelessWidget {
  const _LeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: ThemeRepo.spaceMedium,
          vertical: ThemeRepo.spaceSmall + ThemeRepo.spaceXSmall,
        ),
        child: const Row(
          spacing: ThemeRepo.spaceMedium,
          children: [
            SizedBox(width: ThemeRepo.reportRankWidth, child: Text('00')),
            SizedBox(width: ThemeRepo.reportTickerWidth, child: Text('TICK')),
            Expanded(child: Text('Placeholder company name')),
            SizedBox(width: ThemeRepo.leaderCapWidth, child: Text(r'$0.00T')),
          ],
        ).asSkeleton(),
      ),
    );
  }
}

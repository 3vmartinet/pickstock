import 'package:equatable/equatable.dart';
import 'package:pickstock/data/snapshot/company_size.dart';
import 'package:pickstock/data/snapshot/market_leader.dart';
import 'package:pickstock/data/snapshot/sic_sector.dart';

/// The largest companies of one size within a sector.
class SizeGroup extends Equatable {
  const SizeGroup({required this.size, required this.leaders});

  final CompanySize size;

  /// Largest first, up to [marketLeaderCount] of them, and never empty.
  final List<MarketLeader> leaders;

  /// How large [leader] is next to the largest of this group. Measured
  /// against the sector's largest, the smaller groups would all read as zero.
  double shareOf(MarketLeader leader) => leader.shareOf(leaders.first);

  @override
  List<Object?> get props => [size, leaders];
}

/// One sector's largest companies, divided by [CompanySize].
class SectorRanking extends Equatable {
  const SectorRanking({required this.sector, required this.groups});

  final SicSector sector;

  /// From the largest size to the smallest, leaving out sizes no company has.
  final List<SizeGroup> groups;

  /// This sector's companies of [size], or `null` when it has none.
  SizeGroup? groupOf(CompanySize size) =>
      groups.where((group) => group.size == size).firstOrNull;

  /// Ranks [leaders] by sector and size, in the sector filter's order.
  /// Companies without a sector are left out, and so are empty sectors.
  static List<SectorRanking> rank(Iterable<MarketLeader> leaders) {
    final bySector = <SicSector, Map<CompanySize, List<MarketLeader>>>{};
    for (final leader in leaders) {
      final sector = leader.sector;
      if (sector == null) continue;
      bySector
          .putIfAbsent(sector, () => {})
          .putIfAbsent(leader.size, () => [])
          .add(leader);
    }
    return List.unmodifiable([
      for (final sector in SicSector.values)
        if (bySector[sector] case final bySize?)
          SectorRanking(
            sector: sector,
            groups: List.unmodifiable([
              for (final size in CompanySize.values)
                if (bySize[size] case final companies?)
                  SizeGroup(
                    size: size,
                    leaders: MarketLeader.largest(companies),
                  ),
            ]),
          ),
    ]);
  }

  @override
  List<Object?> get props => [sector, groups];
}

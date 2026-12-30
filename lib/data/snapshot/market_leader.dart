import 'package:equatable/equatable.dart';
import 'package:pickstock/data/quote/quote.dart';
import 'package:pickstock/data/snapshot/company.dart';
import 'package:pickstock/data/snapshot/company_size.dart';
import 'package:pickstock/data/snapshot/sic_sector.dart';

/// How many companies each ranking lists.
const int marketLeaderCount = 10;

/// One company in a ranking, valued at the last price known for it.
class MarketLeader extends Equatable {
  const MarketLeader({
    required this.company,
    required this.quote,
    required this.shares,
    required this.sector,
  });

  final Company company;
  final Quote quote;
  final double shares;

  /// The sector its industry code falls in, or `null` for none.
  final SicSector? sector;

  /// Price times shares: what the market says the equity is worth.
  double get marketCap => quote.pricePerShare * shares;

  CompanySize get size => CompanySize.of(marketCap);

  /// This company's market value as a fraction of [largest]'s.
  double shareOf(MarketLeader largest) => marketCap / largest.marketCap;

  /// The [marketLeaderCount] largest of [leaders], largest first. Companies
  /// worth the same go by ticker, so the order never flickers.
  static List<MarketLeader> largest(Iterable<MarketLeader> leaders) {
    final ranked = leaders.toList()
      ..sort((a, b) {
        final byValue = b.marketCap.compareTo(a.marketCap);
        return byValue != 0
            ? byValue
            : a.company.ticker.compareTo(b.company.ticker);
      });
    return List.unmodifiable(ranked.take(marketLeaderCount));
  }

  @override
  List<Object?> get props => [company, quote, shares, sector];
}

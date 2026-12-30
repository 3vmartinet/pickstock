import 'package:flutter_test/flutter_test.dart';
import 'package:pickstock/data/quote/quote.dart';
import 'package:pickstock/data/snapshot/company.dart';
import 'package:pickstock/data/snapshot/company_size.dart';
import 'package:pickstock/data/snapshot/market_leader.dart';
import 'package:pickstock/data/snapshot/sector_ranking.dart';
import 'package:pickstock/data/snapshot/sic_sector.dart';

void main() {
  test('divides a sector by size, from the largest down', () {
    final rankings = SectorRanking.rank([
      _leader('MICRO', 0.4),
      _leader('LARGE', 25),
      _leader('MEGA', 200),
      _leader('SMALL', 2),
      _leader('MID', 5),
    ]);

    expect(rankings.single.sector, SicSector.technology);
    expect(
      {for (final group in rankings.single.groups) group.size: _tickers(group)},
      {
        CompanySize.mega: ['MEGA'],
        CompanySize.large: ['LARGE'],
        CompanySize.mid: ['MID'],
        CompanySize.small: ['SMALL'],
        CompanySize.micro: ['MICRO'],
      },
    );
    expect([
      for (final group in rankings.single.groups) group.size,
    ], CompanySize.values);
  });

  test('lists the ten largest of each size, or all of fewer', () {
    final ranking = SectorRanking.rank([
      for (var i = 0; i < 14; i++) _leader('MID$i', 4 + i / 10),
      for (var i = 0; i < 6; i++) _leader('SMALL$i', 2 - i / 10),
    ]).single;

    final [mid, small] = ranking.groups;
    expect(_tickers(mid), [for (var i = 13; i > 3; i--) 'MID$i']);
    expect(_tickers(small), [for (var i = 0; i < 6; i++) 'SMALL$i']);
  });

  test('leaves out sizes and sectors nobody is in', () {
    final rankings = SectorRanking.rank([
      _leader('BANK', 50, sector: SicSector.financials),
      _leader('CHIP', 5),
      _leader('BANKLET', 0.5, sector: SicSector.financials),
      _leader('NOSECTOR', 500, sector: null),
    ]);

    // In the sector filter's order, whatever order they came in.
    expect(
      [for (final ranking in rankings) ranking.sector],
      [SicSector.technology, SicSector.financials],
    );
    expect(
      [for (final group in rankings.last.groups) group.size],
      [CompanySize.mega, CompanySize.micro],
    );
    expect(SectorRanking.rank([]), isEmpty);
  });

  test('measures a company against the largest of its own size', () {
    final ranking = SectorRanking.rank([
      _leader('GIANT', 4000),
      _leader('A', 8),
      _leader('B', 4),
    ]).single;

    final mid = ranking.groups.last;
    expect(mid.shareOf(mid.leaders.first), 1);
    expect(mid.shareOf(mid.leaders.last), closeTo(0.5, 1e-9));
  });

  test('finds a sector\'s companies of one size', () {
    final ranking = SectorRanking.rank([
      _leader('MEGA', 200),
      _leader('SMALL', 2),
    ]).single;

    expect(_tickers(ranking.groupOf(CompanySize.small)!), ['SMALL']);
    expect(ranking.groupOf(CompanySize.mid), isNull);
  });

  test('equal companies at equal prices make equal rankings', () {
    List<SectorRanking> rank({double b = 4}) =>
        SectorRanking.rank([_leader('A', 8), _leader('B', b)]);

    expect(rank(), rank());
    expect(rank(), isNot(rank(b: 5)));
  });

  test('companies worth the same keep one order', () {
    final a = _leader('A', 8);
    final b = _leader('B', 8);
    expect(SectorRanking.rank([a, b]), SectorRanking.rank([b, a]));
  });
}

List<String> _tickers(SizeGroup group) => [
  for (final leader in group.leaders) leader.company.ticker,
];

/// A company worth [billions], at a price of one dollar.
MarketLeader _leader(
  String ticker,
  double billions, {
  SicSector? sector = SicSector.technology,
}) => MarketLeader(
  company: Company(ticker: ticker, cik: ticker, name: ticker),
  quote: Quote(
    pricePerShare: 1,
    asOf: DateTime.utc(2026, 12, 28, 21),
    isQuoted: true,
  ),
  shares: billions * 1e9,
  sector: sector,
);

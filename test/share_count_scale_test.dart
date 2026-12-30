import 'package:flutter_test/flutter_test.dart';
import 'package:pickstock/repo/sec/company_facts_parser.dart';
import 'package:pickstock/repo/sec/share_count_scale.dart';

/// One period of one filing, with whatever that filing says about its shares.
typedef _Filing = ({
  String accession,
  String form,
  String start,
  String end,
  num diluted,
  num? cover,
  num? profit,
  num? perShare,
});

_Filing _annual(
  int year, {
  required num diluted,
  num? cover,
  num? profit,
  num? perShare,
}) => (
  accession: '10-K-$year',
  form: '10-K',
  start: '$year-01-01',
  end: '$year-12-31',
  diluted: diluted,
  cover: cover,
  profit: profit,
  perShare: perShare,
);

/// The nine months of [year], as that year's 10-Q states them or, for the
/// year before, the 10-Q of the year [filedIn].
_Filing _nineMonths(
  int year, {
  required num diluted,
  int? filedIn,
  num? cover,
  num? profit,
  num? perShare,
}) => (
  accession: '10-Q-${filedIn ?? year}',
  form: '10-Q',
  start: '$year-01-01',
  end: '$year-09-30',
  diluted: diluted,
  cover: cover,
  profit: profit,
  perShare: perShare,
);

Map<String, dynamic> _payload(List<_Filing> filings) {
  Map<String, dynamic> fact(_Filing filing, num value) => {
    'accn': filing.accession,
    'form': filing.form,
    'fy': int.parse(filing.end.substring(0, 4)),
    'fp': filing.form == '10-K' ? 'FY' : 'Q3',
    'filed': filing.end,
    'start': filing.start,
    'end': filing.end,
    'val': value,
  };
  Map<String, dynamic> concept(
    String unit,
    num? Function(_Filing filing) valueOf,
  ) => {
    'units': {
      unit: [
        for (final filing in filings)
          if (valueOf(filing) case final value?) fact(filing, value),
      ],
    },
  };

  return {
    'entityName': 'Example Corp',
    'facts': {
      'dei': {
        'EntityCommonStockSharesOutstanding': concept(
          'shares',
          (filing) => filing.cover,
        ),
      },
      'us-gaap': {
        'NetCashProvidedByUsedInOperatingActivities': concept(
          'USD',
          (_) => 500e6,
        ),
        'NetIncomeLoss': concept('USD', (filing) => filing.profit),
        'EarningsPerShareDiluted': concept(
          'USD/shares',
          (filing) => filing.perShare,
        ),
        'WeightedAverageNumberOfDilutedSharesOutstanding': concept(
          'shares',
          (filing) => filing.diluted,
        ),
      },
    },
  };
}

/// The diluted count each year reads as, oldest first.
List<double?> _counts(List<_Filing> filings) => [
  for (final year in CompanyFactsParser.parse(_payload(filings)))
    year.dilutedShares,
];

void main() {
  group('an average share count filed in the wrong units', () {
    test('in millions is put back into shares', () {
      // McDonald's: 716.4 beside 710,398,642 on the cover.
      expect(
        _counts([
          _annual(
            2025,
            diluted: 716.4,
            cover: 710398642,
            profit: 8560e6,
            perShare: 11.95,
          ),
        ]),
        [716.4e6],
      );
    });

    test('in thousands is too, with no cover count to go by', () {
      // Tempus AI: two share classes, so no cover count reaches the archive.
      expect(
        _counts([
          _annual(2024, diluted: 119800, profit: -705.8e6, perShare: -5.89),
          _annual(2025, diluted: 174300, profit: -245e6, perShare: -1.41),
        ]),
        [119.8e6, 174.3e6],
      );
    });

    test('a thousand times too large is brought down', () {
      // Repay: 85,558,300,000 shares against a loss of $3.00 on each of 86M.
      expect(
        _counts([
          _annual(2025, diluted: 85558300000, profit: -256.7e6, perShare: -3),
        ]),
        [85558300],
      );
    });

    test('is settled by the other filings where its own figures are all '
        'wrong', () {
      // Taboola: the newest 10-Q overshoots both its count and its earnings
      // per share, which on their own would call the slip a million.
      final trailing = CompanyFactsParser.parseTrailing(
        _payload([
          _annual(2024, diluted: 343e6, profit: -3.8e6, perShare: -0.01),
          _nineMonths(2025, diluted: 318600917, cover: 336208207, profit: -6e6),
          _annual(2025, diluted: 320e6, profit: 41.6e6, perShare: 0.13),
          _nineMonths(
            2025,
            filedIn: 2026,
            diluted: 318600917000,
            profit: -6e6,
            perShare: -20,
          ),
          _nineMonths(
            2026,
            diluted: 290216810000,
            profit: 81.3e6,
            perShare: 280,
          ),
        ]),
      );
      expect(trailing?.dilutedShares, 290216810);
    });

    test('is read right in the newest quarter as well as the year', () {
      final trailing = CompanyFactsParser.parseTrailing(
        _payload([
          _nineMonths(2025, diluted: 717.2, cover: 712154350),
          _annual(2025, diluted: 716.4, cover: 710398642),
          _nineMonths(2025, filedIn: 2026, diluted: 717.2),
          _nineMonths(2026, diluted: 711, cover: 705784744),
        ]),
      );
      expect(trailing?.dilutedShares, 711e6);
    });
  });

  group('a count that is right as filed', () {
    test('survives earnings per share that are not', () {
      // SoundHound and Rubrik: sound counts beside a mistagged figure per
      // share in one filing, outvoted by the filings around it.
      expect(
        _counts([
          _annual(2023, diluted: 229.3e6, profit: -91.7e6, perShare: -0.40),
          _annual(2024, diluted: 338.5e6, profit: -352e6, perShare: -1.04),
          _annual(2025, diluted: 409.5e6, profit: -300e6, perShare: -7300),
        ]),
        [229.3e6, 338.5e6, 409.5e6],
      );
    });

    test('survives a reverse split between the period and the cover', () {
      // Its own earnings per share say the count is in shares, however far
      // the cover has moved since.
      expect(
        _counts([
          _annual(
            2025,
            diluted: 900e6,
            cover: 0.9e6,
            profit: -45e6,
            perShare: -0.05,
          ),
        ]),
        [900e6],
      );
    });

    test('survives a cover that is apart by no power of a thousand', () {
      // Symbotic: one class of 131.6M beside 605M shares of every class. And
      // a one-for-thirty split, which is no slip either.
      expect(_counts([_annual(2025, diluted: 131.6e6, cover: 605e6)]), [
        131.6e6,
      ]);
      expect(_counts([_annual(2025, diluted: 90e6, cover: 3e6)]), [90e6]);
    });

    test('stands where nothing on file speaks to it', () {
      expect(_counts([_annual(2025, diluted: 12000)]), [12000]);
    });

    test('comes back as the very payload passed in', () {
      final facts = _payload([
        _annual(2025, diluted: 14.99e9, cover: 14.78e9, profit: 112e9),
      ]);
      expect(ShareCountScale.corrected(facts), same(facts));
    });
  });

  test('the payload passed in is not changed', () {
    final filings = [_annual(2025, diluted: 716.4, cover: 710398642)];
    final facts = _payload(filings);
    expect(ShareCountScale.corrected(facts), isNot(same(facts)));
    expect(facts, _payload(filings));
  });
}

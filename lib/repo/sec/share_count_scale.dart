import 'dart:math' as math;

import 'package:pickstock/data/xbrl/xbrl_metric.dart';

const String _factsKey = 'facts';
const String _usGaapKey = 'us-gaap';
const String _deiKey = 'dei';
const String _unitsKey = 'units';
const String _accessionKey = 'accn';
const String _startKey = 'start';
const String _endKey = 'end';
const String _valueKey = 'val';

const String _coverCountTag = 'EntityCommonStockSharesOutstanding';
const String _balanceSheetCountTag = 'CommonStockSharesOutstanding';
const String _perShareUnit = 'USD/shares';

/// Later entries win, so the parent's own profit is read before the group's
/// and the diluted earnings per share before the basic.
const List<String> _profitTags = ['ProfitLoss', 'NetIncomeLoss'];
const List<String> _perShareTags = [
  'EarningsPerShareBasic',
  'EarningsPerShareDiluted',
];

/// Filings are written in thousands or millions, so a slip is a power of this.
const int _thousand = 1000;

/// How far apart two counts of the same shares may be and still agree, once
/// the slip is taken out. Dilution, a second share class and a year of
/// issuance all fit inside four times; a slip of a thousand never does.
const double _agreement = 4;

/// Below this, earnings per share are rounded too coarsely to divide by.
const double _minPerShare = 0.02;

/// How far from a period's end another count still speaks for it.
const int _maxDaysApart = 800;

typedef _Period = (String? accession, String? start, String? end);

/// Puts average share counts filed in the wrong units back into shares.
///
/// A filer states its average share count in thousands or millions on the
/// page, and some tag the number as printed: McDonald's files 711 for 711
/// million, Tempus AI 180,000 for 180 million. Others overshoot — Repay files
/// 83 billion for 83 million — and Taboola changes from one filing to the
/// next. In December 2026 more than two hundred filers with a listed symbol
/// had such a slip somewhere in their recent years. Where there is no cover
/// count the average is what the market value is struck on, and earnings per
/// share divide by it everywhere.
///
/// Two witnesses in the filer's own payload settle each figure:
///
/// 1. Profit over earnings per share, for the same period of the same filing.
///    Where that agrees with the count, the count stands. It cannot condemn a
///    count by itself, because the earnings per share are mistagged too:
///    Rubrik's and SoundHound's counts are right and theirs are not.
/// 2. The count on the cover of the same filing or, where the cover has none,
///    the middle of every other count and of every profit over earnings per
///    share within [_maxDaysApart]. This says how many thousands the slip is.
///
/// A count that differs by anything but a clean power of a thousand is left
/// as filed. That is what a reverse split looks like, and those are real.
abstract final class ShareCountScale {
  /// [facts] with its average share counts in shares: the same instance where
  /// there was nothing to correct, and otherwise a copy. The payload passed
  /// in is never changed.
  static Map<String, dynamic> corrected(Map<String, dynamic> facts) {
    final namespaces = facts[_factsKey] as Map<String, dynamic>?;
    final usGaap = namespaces?[_usGaapKey] as Map<String, dynamic>?;
    if (namespaces == null || usGaap == null) return facts;

    final witnesses = _Witnesses(namespaces);
    final replaced = <String, dynamic>{};
    for (final tag in XbrlMetric.dilutedShares.tags) {
      final concept = usGaap[tag] as Map<String, dynamic>?;
      final units = concept?[_unitsKey] as Map<String, dynamic>?;
      final filed = units?[XbrlUnit.shares.key] as List<dynamic>?;
      if (concept == null || units == null || filed == null) continue;

      var hasSlip = false;
      final counts = <dynamic>[];
      for (final raw in filed) {
        final fact = raw as Map<String, dynamic>;
        final thousands = witnesses.thousandsOver(fact);
        if (thousands == 0) {
          counts.add(fact);
          continue;
        }
        hasSlip = true;
        final value = (fact[_valueKey] as num) / math.pow(_thousand, thousands);
        counts.add({...fact, _valueKey: value.roundToDouble()});
      }
      if (!hasSlip) continue;
      replaced[tag] = {
        ...concept,
        _unitsKey: {...units, XbrlUnit.shares.key: counts},
      };
    }
    if (replaced.isEmpty) return facts;

    return {
      ...facts,
      _factsKey: {
        ...namespaces,
        _usGaapKey: {...usGaap, ...replaced},
      },
    };
  }
}

/// Everything in one payload that says how many shares there really are.
class _Witnesses {
  _Witnesses(this._namespaces);

  final Map<String, dynamic> _namespaces;

  /// The count on the cover of each filing.
  late final Map<String, double> _coverByFiling = {
    for (final fact in _factsOf(_deiKey, _coverCountTag, XbrlUnit.shares.key))
      if (_positive(fact) case final count?)
        if (fact[_accessionKey] case final String accession) accession: count,
  };

  /// The share count each filing's profit and earnings per share imply.
  late final Map<_Period, double> _impliedByPeriod = _implied();

  /// Every count but the averages themselves, with the day it speaks for.
  late final List<({DateTime day, double count})> _dated = [
    for (final fact in [
      ..._factsOf(_deiKey, _coverCountTag, XbrlUnit.shares.key),
      ..._factsOf(_usGaapKey, _balanceSheetCountTag, XbrlUnit.shares.key),
    ])
      if (_positive(fact) case final count?)
        if (_dayOf(fact[_endKey]) case final day?) (day: day, count: count),
    for (final MapEntry(key: (_, _, end), value: count)
        in _impliedByPeriod.entries)
      if (_dayOf(end) case final day?) (day: day, count: count),
  ];

  /// How many thousands too large the average count in [fact] is, negative
  /// where it is too small and zero where it stands as filed.
  int thousandsOver(Map<String, dynamic> fact) {
    final count = _positive(fact);
    if (count == null) return 0;

    final implied = _impliedByPeriod[_periodOf(fact)];
    if (implied != null && _thousandsBetween(count, implied) == 0) return 0;

    final reference = _coverByFiling[fact[_accessionKey]] ?? _nearby(fact);
    if (reference == null) return 0;
    return _thousandsBetween(count, reference) ?? 0;
  }

  /// The middle of the counts dated around [fact], or `null` where none are.
  ///
  /// The middle rather than the nearest: one mistagged earnings per share
  /// would otherwise decide, and it is outvoted here.
  double? _nearby(Map<String, dynamic> fact) {
    final day = _dayOf(fact[_endKey]);
    if (day == null) return null;
    final counts = [
      for (final other in _dated)
        if (other.day.difference(day).inDays.abs() <= _maxDaysApart)
          other.count,
    ]..sort();
    return counts.isEmpty ? null : counts[counts.length ~/ 2];
  }

  Map<_Period, double> _implied() {
    final profits = <_Period, double>{
      for (final tag in _profitTags)
        for (final fact in _factsOf(_usGaapKey, tag, XbrlUnit.usd.key))
          if (fact[_valueKey] case final num profit)
            _periodOf(fact): profit.toDouble(),
    };
    final implied = <_Period, double>{};
    for (final tag in _perShareTags) {
      for (final fact in _factsOf(_usGaapKey, tag, _perShareUnit)) {
        final perShare = fact[_valueKey];
        final profit = profits[_periodOf(fact)];
        if (perShare is! num || profit == null) continue;
        if (perShare.abs() < _minPerShare) continue;
        final count = profit / perShare;
        if (count > 0) implied[_periodOf(fact)] = count;
      }
    }
    return implied;
  }

  Iterable<Map<String, dynamic>> _factsOf(
    String namespace,
    String tag,
    String unit,
  ) {
    final facts =
        _namespaces[namespace]?[tag]?[_unitsKey]?[unit] as List<dynamic>?;
    return facts?.cast<Map<String, dynamic>>() ?? const [];
  }

  static _Period _periodOf(Map<String, dynamic> fact) => (
    fact[_accessionKey] as String?,
    fact[_startKey] as String?,
    fact[_endKey] as String?,
  );

  static double? _positive(Map<String, dynamic> fact) =>
      switch (fact[_valueKey]) {
        final num value when value > 0 => value.toDouble(),
        _ => null,
      };

  static DateTime? _dayOf(Object? date) =>
      date is String ? DateTime.tryParse(date) : null;

  /// The power of a thousand between [count] and [reference], or `null` where
  /// they are apart by something that is not one.
  static int? _thousandsBetween(double count, double reference) {
    final ratio = math.log(count / reference);
    final thousands = (ratio / math.log(_thousand)).round();
    final rest = (ratio - thousands * math.log(_thousand)).abs();
    return rest <= math.log(_agreement) ? thousands : null;
  }
}

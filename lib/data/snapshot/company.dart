import 'package:equatable/equatable.dart';
import 'package:pickstock/data/snapshot/depositary_filers.dart';

/// A company as SEC EDGAR identifies it.
class Company extends Equatable {
  const Company({
    required this.ticker,
    required this.cik,
    required this.name,
    this.sic,
    this.sharesOutstanding,
    this.sharesLastFiled,
  });

  /// Upper-case exchange symbol, e.g. `AAPL`.
  final String ticker;

  /// Ten-digit, zero-padded Central Index Key, e.g. `0000320193`.
  final String cik;

  /// Registrant name as filed, e.g. `Apple Inc.`.
  final String name;

  /// Standard Industrial Classification code, e.g. `3571`. `null` where no
  /// data set covering the company was found.
  final int? sic;

  /// Shares on the cover of the newest filing. Multiplied by a share price
  /// this gives a market value; `null` where none current enough is filed.
  final double? sharesOutstanding;

  /// When a share count was last put on a cover, whether or not it was recent
  /// enough to use. Tells a filer that stopped filing one from a filer that
  /// never did — both leave [sharesOutstanding] null.
  final DateTime? sharesLastFiled;

  /// Whether the price quoted is for a depositary share standing for several
  /// of the shares the filings count, so that the two cannot be multiplied.
  bool get isQuotedPerDepositaryShare => depositaryFilerCiks.contains(cik);

  @override
  List<Object?> get props => [
    ticker,
    cik,
    name,
    sic,
    sharesOutstanding,
    sharesLastFiled,
  ];
}

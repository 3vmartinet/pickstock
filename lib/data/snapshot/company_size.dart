import 'package:get_it/get_it.dart';
import 'package:pickstock/l10n/app_localizations.dart';
import 'package:pickstock/repo/format_repo.dart';

FormatRepo get _formatRepo => GetIt.I.get<FormatRepo>();

/// How large a company is by market value, from largest to smallest.
///
/// The names have no universal definition, so the bounds are this app's own
/// and the range is shown beside the name.
enum CompanySize {
  mega(floor: 40e9),
  large(floor: 10e9),
  mid(floor: 3e9),
  small(floor: 1e9),
  micro(floor: 0);

  const CompanySize({required this.floor});

  /// The market value in US dollars this size starts at. A company worth
  /// exactly this much belongs here, except at the floor of [small], which
  /// still counts as [micro].
  final double floor;

  /// The size of a company worth [marketCap], judged on the exact figure
  /// rather than the rounded one on screen.
  static CompanySize of(double marketCap) => switch (marketCap) {
    _ when marketCap >= mega.floor => mega,
    _ when marketCap >= large.floor => large,
    _ when marketCap >= mid.floor => mid,
    _ when marketCap > small.floor => small,
    _ => micro,
  };

  String getLabel(AppLocalizations strings) => switch (this) {
    CompanySize.mega => strings.companySizeMega,
    CompanySize.large => strings.companySizeLarge,
    CompanySize.mid => strings.companySizeMid,
    CompanySize.small => strings.companySizeSmall,
    CompanySize.micro => strings.companySizeMicro,
  };

  /// The market values this size covers, such as `$3B to $10B`.
  String getRange(AppLocalizations strings) {
    String amount(CompanySize size) => _formatRepo.compactCurrency(size.floor);
    return switch (this) {
      CompanySize.mega => strings.companySizeRangeFrom(amount(this)),
      CompanySize.micro => strings.companySizeRangeUpTo(amount(small)),
      _ => strings.companySizeRangeBetween(
        amount(this),
        amount(values[index - 1]),
      ),
    };
  }
}

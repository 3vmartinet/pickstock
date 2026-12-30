import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pickstock/data/snapshot/company_size.dart';
import 'package:pickstock/l10n/app_localizations_en.dart';
import 'package:pickstock/repo/format_repo.dart';

void main() {
  const billion = 1e9;

  for (final (marketCap, size) in [
    (200 * billion, CompanySize.mega),
    (40 * billion, CompanySize.mega),
    (40 * billion - 1, CompanySize.large),
    // Shown as $40.0B, and still a large cap: the exact figure decides.
    (39.97 * billion, CompanySize.large),
    (10 * billion, CompanySize.large),
    (10 * billion - 1, CompanySize.mid),
    (3 * billion, CompanySize.mid),
    (3 * billion - 1, CompanySize.small),
    (1 * billion + 1, CompanySize.small),
    // The one threshold that belongs to the smaller size.
    (1 * billion, CompanySize.micro),
    (1 * billion - 1, CompanySize.micro),
    (1.0, CompanySize.micro),
  ]) {
    test('a company worth $marketCap is ${size.name}', () {
      expect(CompanySize.of(marketCap), size);
    });
  }

  test('runs from the largest to the smallest', () {
    final floors = [for (final size in CompanySize.values) size.floor];
    expect(floors, [40e9, 10e9, 3e9, 1e9, 0]);
  });

  test('names each size and the range it covers', () {
    GetIt.I.registerSingleton<FormatRepo>(FormatRepo());
    addTearDown(GetIt.I.reset);
    final strings = AppLocalizationsEn();
    expect(
      [
        for (final size in CompanySize.values)
          '${size.getLabel(strings)}: ${size.getRange(strings)}',
      ],
      [
        r'Mega cap: $40B or more',
        r'Large cap: $10B to $40B',
        r'Mid cap: $3B to $10B',
        r'Small cap: $1B to $3B',
        r'Micro cap: $1B or less',
      ],
    );
  });
}

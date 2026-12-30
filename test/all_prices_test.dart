import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:pickstock/data/quote/quote.dart';
import 'package:pickstock/repo/db/app_database.dart';
import 'package:pickstock/repo/price_repo.dart';

import 'support/test_directory.dart';

const String _apple = '0000320193';
const String _nvidia = '0001045810';

// Plain `test`: these await real database queries, which a widget test's fake
// clock never lets finish.

void main() {
  setUpAll(TestWidgetsFlutterBinding.ensureInitialized);

  late AppDatabase database;

  setUp(() async => database = await registerTestDependencies());

  tearDown(() async {
    await database.close();
    await GetIt.I.reset();
  });

  final quoted = Quote(
    pricePerShare: 300,
    asOf: DateTime(2026, 12, 28, 21),
    isQuoted: true,
    fetchedAt: DateTime(2026, 12, 29, 8),
  );
  final typed = Quote(
    pricePerShare: 12.5,
    asOf: DateTime(2026, 3, 2, 9),
    isQuoted: false,
  );

  for (final (name, create) in <(String, PriceRepo Function())>[
    ('the stored prices', () => const LocalPriceRepo()),
    ('the prices held in memory', MemoryPriceRepo.new),
  ]) {
    group(name, () {
      test('come back all at once, as they do one at a time', () async {
        final prices = create();
        expect(await prices.allPrices(), isEmpty);

        await prices.save(_apple, quoted);
        await prices.save(_nvidia, typed);

        final all = await prices.allPrices();
        expect(all, {_apple: quoted, _nvidia: typed});
        for (final cik in all.keys) {
          final one = await prices.priceFor(cik);
          expect(all[cik], one);
          expect(all[cik]?.fetchedAt, one?.fetchedAt);
        }
      });

      test('announce a save and a clear', () async {
        final prices = create();
        var changes = 0;
        final subscription = prices.changes.listen((_) => changes++);
        addTearDown(subscription.cancel);

        await prices.save(_apple, quoted);
        await pumpEventQueue();
        expect(changes, 1);

        await prices.clear(_apple);
        await pumpEventQueue();
        expect(changes, 2);
        expect(await prices.allPrices(), isEmpty);
      });
    });
  }

  test('a day\'s closes are announced once, not once each', () async {
    var changes = 0;
    final subscription = const LocalPriceRepo().changes.listen(
      (_) => changes++,
    );
    addTearDown(subscription.cancel);

    await database.savePrices([
      for (final cik in [_apple, _nvidia])
        SharePricesCompanion.insert(
          cik: cik,
          pricePerShare: 100,
          asOf: DateTime(2026, 12, 28, 21),
          isQuoted: const Value(true),
        ),
    ]);
    await pumpEventQueue();

    expect(changes, 1);
  });
}

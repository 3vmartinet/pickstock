import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';

/// Quitting stops the database's isolate wherever it is, also halfway through
/// closing a statement. With `sqlite3` before 3.9.2 that statement was then
/// freed twice, which crashed the app now and then on quitting.
///
/// A failure here is a crash of the whole test process, not a failed
/// expectation.
void main() {
  test(
    'an isolate stopped while it closes statements does not crash',
    () async {
      const rounds = 300;
      for (var round = 0; round < rounds; round++) {
        final started = ReceivePort();
        final stopped = ReceivePort();
        final isolate = await Isolate.spawn(
          _closeStatements,
          started.sendPort,
          onExit: stopped.sendPort,
        );
        await started.first;
        // A little later each time, to meet it at another point.
        await Future<void>.delayed(Duration(microseconds: round * 70 % 1000));
        isolate.kill(priority: Isolate.immediate);
        await stopped.first;
      }
    },
    timeout: const Timeout(Duration(seconds: 60)),
  );
}

void _closeStatements(SendPort started) {
  final database = sqlite3.openInMemory();
  // Long, so that freeing it takes a while and the stop often falls into it.
  final sql = 'SELECT ${List.generate(1500, (i) => "'value $i'").join(', ')}';
  started.send(null);
  while (true) {
    database.prepare(sql).close();
  }
}

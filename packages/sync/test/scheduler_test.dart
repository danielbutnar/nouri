import 'dart:async';

import 'package:nouri_sync/nouri_sync.dart';
import 'package:test/test.dart';

/// Manual timers: time moves only when the test says so.
class FakeTime {
  DateTime now = DateTime.utc(2026, 12, 16);
  final timers = <_FakeTimer>[];

  Timer create(Duration d, void Function() cb) {
    final t = _FakeTimer(now.add(d), cb);
    timers.add(t);
    return t;
  }

  int get pending => timers.where((t) => t.isActive).length;

  /// Advances to now + [d], firing due timers in order.
  Future<void> elapse(Duration d) async {
    final end = now.add(d);
    while (true) {
      final due = timers.where((t) => t.isActive && !t.at.isAfter(end)).toList()..sort((a, b) => a.at.compareTo(b.at));
      if (due.isEmpty) break;
      final t = due.first;
      now = t.at;
      t.fire();
      await pumpEventQueue();
    }
    now = end;
    await pumpEventQueue();
  }
}

class _FakeTimer implements Timer {
  final DateTime at;
  final void Function() cb;
  bool _active = true;
  _FakeTimer(this.at, this.cb);

  void fire() {
    if (!_active) return;
    _active = false;
    cb();
  }

  @override
  void cancel() => _active = false;
  @override
  bool get isActive => _active;
  @override
  int get tick => 0;
}

void main() {
  late FakeTime time;
  late List<DateTime> runs;
  late SyncOutcome next;
  late SyncScheduler s;
  Completer<void>? gate;

  setUp(() {
    time = FakeTime();
    runs = [];
    next = SyncOutcome.ok;
    gate = null;
    s = SyncScheduler(
      run: () async {
        runs.add(time.now);
        if (gate != null) await gate!.future;
        return SyncReport(next);
      },
      timerFactory: time.create,
      now: () => time.now,
    );
  });

  tearDown(() => s.stop());

  Duration sinceStart(DateTime t) => t.difference(DateTime.utc(2026, 12, 16));

  test('nothing runs before start; start syncs after the debounce', () async {
    s.poke();
    await time.elapse(const Duration(minutes: 1));
    expect(runs, isEmpty);
    s.start();
    await time.elapse(const Duration(seconds: 2));
    expect(runs, isEmpty);
    await time.elapse(const Duration(seconds: 1));
    expect(runs.map(sinceStart), [const Duration(minutes: 1, seconds: 3)]);
  });

  test('a burst of pokes becomes one sync', () async {
    s.start();
    for (var i = 0; i < 5; i++) {
      await time.elapse(const Duration(seconds: 1));
      s.poke();
    }
    await time.elapse(const Duration(seconds: 10));
    expect(runs, hasLength(1));
  });

  test('pokes that never stop still sync by maxDelay', () async {
    s.start();
    for (var i = 0; i < 40; i++) {
      await time.elapse(const Duration(seconds: 1));
      s.poke();
    }
    expect(runs, isNotEmpty);
    expect(sinceStart(runs.first), lessThanOrEqualTo(const Duration(seconds: 30)));
  });

  test('idle: one timer at a time, a sync every interval, never a busy loop', () async {
    s.start();
    await time.elapse(const Duration(hours: 1, seconds: 3));
    expect(runs, hasLength(5)); // at 3 s, then every 15 minutes
    expect(time.pending, 1);
    expect(time.timers.length, lessThan(10));
  });

  test('a poke during a run schedules exactly one more run after it', () async {
    s.start();
    gate = Completer();
    await time.elapse(const Duration(seconds: 3));
    expect(s.isRunning, isTrue);
    s.poke();
    s.poke();
    gate!.complete();
    gate = null;
    await pumpEventQueue();
    await time.elapse(const Duration(seconds: 3));
    expect(runs, hasLength(2));
    await time.elapse(const Duration(seconds: 30));
    expect(runs, hasLength(2));
  });

  test('offline backs off exponentially, capped at the interval, and resets on success', () async {
    next = SyncOutcome.offline;
    s.start();
    await time.elapse(const Duration(hours: 2));
    final gaps = [for (var i = 1; i < runs.length; i++) runs[i].difference(runs[i - 1]).inSeconds];
    expect(gaps.take(5), [10, 20, 40, 80, 160]);
    expect(gaps.last, 15 * 60);
    next = SyncOutcome.ok;
    final n = runs.length;
    await time.elapse(const Duration(minutes: 15));
    s.poke();
    await time.elapse(const Duration(seconds: 3));
    expect(runs.length, greaterThan(n));
    next = SyncOutcome.offline;
    final m = runs.length;
    s.poke();
    await time.elapse(const Duration(seconds: 3 + 10));
    expect(runs.length, m + 2, reason: 'backoff restarts at retryDelay');
  });

  test('signed out, account gone or disabled stop the timers until restarted', () async {
    for (final outcome in [SyncOutcome.signedOut, SyncOutcome.accountGone, SyncOutcome.disabled]) {
      next = outcome;
      s.stop();
      runs.clear();
      s.start();
      await time.elapse(const Duration(hours: 1));
      expect(runs, hasLength(1), reason: outcome.name);
      expect(time.pending, 0);
    }
  });

  test('a run that throws is reported as failed and the schedule goes on (review of A2)', () async {
    final reports = <SyncReport>[];
    var calls = 0;
    s = SyncScheduler(
      run: () async {
        calls++;
        if (calls == 1) throw StateError('bug');
        return const SyncReport(SyncOutcome.ok);
      },
      timerFactory: time.create,
      now: () => time.now,
      onReport: reports.add,
    );
    s.start();
    await time.elapse(const Duration(seconds: 3));
    expect(reports.single.outcome, SyncOutcome.failed);
    expect(time.pending, 1);
    await time.elapse(const Duration(minutes: 15));
    expect(calls, 2);
  });

  test('after signed out, pokes do nothing and start works again without stop (review of A2)', () async {
    next = SyncOutcome.signedOut;
    s.start();
    await time.elapse(const Duration(seconds: 3));
    expect(s.isStarted, isFalse);
    s.poke();
    await time.elapse(const Duration(minutes: 1));
    expect(runs, hasLength(1));
    next = SyncOutcome.ok;
    s.start();
    await time.elapse(const Duration(seconds: 3));
    expect(runs, hasLength(2));
  });

  test('syncNow runs at once and reports; stop cancels everything', () async {
    final reports = <SyncReport>[];
    s = SyncScheduler(
      run: () async => const SyncReport(SyncOutcome.ok, writes: 2),
      timerFactory: time.create,
      now: () => time.now,
      onReport: reports.add,
    );
    s.start();
    final r = await s.syncNow();
    expect(r!.writes, 2);
    expect(reports, hasLength(1));
    s.stop();
    expect(time.pending, 0);
    await time.elapse(const Duration(hours: 1));
    expect(reports, hasLength(1));
  });
}

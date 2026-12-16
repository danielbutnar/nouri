/// When to sync (phase 5 spec: "sync pulls changes on open, on focus, after a write and on a slow timer").
///
/// Event-driven, never a busy loop: at most one timer is pending at any time. [SyncScheduler.poke] (after a write,
/// on open or focus) runs a sync after a short quiet period, so a burst of saves becomes one sync and one batched
/// commit; a steady stream of saves still syncs at least every [SyncScheduler.maxDelay]. Between pokes a slow
/// [SyncScheduler.interval] timer pulls. Offline, the next try backs off exponentially up to that interval. Only one
/// sync runs at a time; a poke during a run schedules one more run after it.
library;

import 'dart:async';

import 'engine.dart';

typedef TimerFactory = Timer Function(Duration delay, void Function() callback);

class SyncScheduler {
  /// Runs one sync (usually [SyncEngine.sync]).
  final Future<SyncReport> Function() run;

  /// Quiet period after the last poke before syncing.
  final Duration debounce;

  /// The longest a poke waits while pokes keep coming.
  final Duration maxDelay;

  /// The slow timer between syncs when nothing happens.
  final Duration interval;

  /// The first retry delay after an offline sync; doubles up to [interval].
  final Duration retryDelay;

  /// Called with each report (e.g. to show "signed out" or "account deleted").
  final void Function(SyncReport report)? onReport;

  final TimerFactory _timer;
  final DateTime Function() _now;

  SyncScheduler({
    required this.run,
    this.debounce = const Duration(seconds: 3),
    this.maxDelay = const Duration(seconds: 30),
    this.interval = const Duration(minutes: 15),
    this.retryDelay = const Duration(seconds: 10),
    this.onReport,
    TimerFactory? timerFactory,
    DateTime Function()? now,
  }) : _timer = timerFactory ?? Timer.new,
       _now = now ?? DateTime.now;

  Timer? _pending;
  DateTime? _burstStart;
  bool _running = false;
  bool _again = false;
  bool _started = false;
  Duration? _backoff;

  bool get isRunning => _running;
  bool get isStarted => _started;

  /// Starts the slow timer and syncs once soon (app open).
  void start() {
    if (_started) return;
    _started = true;
    poke();
  }

  /// Stops every timer. A sync already running finishes; nothing is scheduled after it.
  void stop() {
    _started = false;
    _pending?.cancel();
    _pending = null;
    _burstStart = null;
    _again = false;
  }

  /// Something changed (a write, app focus): sync after [debounce] of quiet, but no later than [maxDelay] after the
  /// first poke of a burst.
  void poke() {
    if (!_started) return;
    if (_running) {
      _again = true;
      return;
    }
    final now = _now();
    final left = maxDelay - now.difference(_burstStart ??= now);
    _schedule(left < debounce ? (left.isNegative ? Duration.zero : left) : debounce);
  }

  /// Syncs now (e.g. "Sync now", or before an export).
  Future<SyncReport?> syncNow() => _fire();

  void _schedule(Duration delay) {
    _pending?.cancel();
    _pending = _timer(delay, () {
      _pending = null;
      unawaited(_fire());
    });
  }

  Future<SyncReport?> _fire() async {
    if (_running) {
      _again = true;
      return null;
    }
    _pending?.cancel();
    _pending = null;
    _burstStart = null;
    _running = true;
    SyncReport report;
    try {
      report = await run();
    } on Object catch (e) {
      // A run that throws must not end the schedule (review of A2): it is reported as failed and retried later.
      report = SyncReport(SyncOutcome.failed, error: e);
    } finally {
      _running = false;
    }
    onReport?.call(report);
    if (!_started) return report;
    switch (report.outcome) {
      case SyncOutcome.offline:
        final next = _backoff == null ? retryDelay : _backoff! * 2;
        _backoff = next > interval ? interval : next;
        _again = false;
        _schedule(_backoff!);
      case SyncOutcome.signedOut || SyncOutcome.accountGone || SyncOutcome.disabled:
        // Nothing to retry until the person acts; the app restarts the scheduler with [start] (pokes do nothing
        // until then).
        _backoff = null;
        _again = false;
        _started = false;
      default:
        _backoff = null;
        if (_again) {
          _again = false;
          poke();
        } else {
          _schedule(interval);
        }
    }
    return report;
  }
}

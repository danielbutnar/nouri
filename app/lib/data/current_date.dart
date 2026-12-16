// "Today" by the device's local date. It turns over at local midnight while
// the app is open, and is checked again whenever the app comes back to the
// foreground (an iPhone PWA is usually suspended overnight, so its timers
// do not fire). Everything kept "for today" (the log, water, "Not today",
// the chat's answers) watches this and starts a new day when it changes.
import 'dart:async';

import 'package:engine/engine.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'storage/records.dart';

final currentDateProvider = NotifierProvider<CurrentDate, DateTime>(CurrentDate.new);

class CurrentDate extends Notifier<DateTime> {
  Timer? _midnight;
  AppLifecycleListener? _lifecycle;

  @override
  DateTime build() {
    final clock = ref.watch(clockProvider);
    ref.onDispose(() {
      _midnight?.cancel();
      _lifecycle?.dispose();
    });
    _lifecycle = AppLifecycleListener(onResume: check);
    _schedule(clock());
    return calendarDate(clock());
  }

  /// Moves to the device's date if it changed (resume, midnight).
  void check() {
    final now = ref.read(clockProvider)();
    final date = calendarDate(now);
    if (date != state) state = date;
    _schedule(now);
  }

  void _schedule(DateTime now) {
    _midnight?.cancel();
    // A second after midnight, so the clock is surely on the new day.
    _midnight = Timer(nextLocalMidnight(now).difference(now) + const Duration(seconds: 1), check);
  }
}

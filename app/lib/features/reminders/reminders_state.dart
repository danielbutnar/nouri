// Reminders on this phone (0012 "Reminders, decided from the evidence").
// The engine decides (packages/engine/lib/src/reminders.dart); this file
// stores what it needs and feeds it what the app knows: today's log, the
// number chosen in Me, the safety gate and the emergency hold.
//
// Delivery: a due reminder always shows as a gentle banner on Today when
// the app is open at or after its time. Native builds (Android, desktop)
// also schedule it as a local notification (platform/notifications). The
// iPhone web app stays in-app only: it cannot schedule its own
// notifications, and web push needs a server that decides before it sends
// (0012 "Delivery"), which Nouri does not have yet (0005, 0009).
import 'package:engine/engine.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/current_date.dart';
import '../../data/storage/records.dart';
import '../chat_me/me_state.dart';
import '../chat_me/safety_state.dart';
import '../cut_down/cut_down_state.dart';
import '../onboarding/profile_state.dart';
import '../today_log/today_log_state.dart';

/// What is stored: the person's reminder choices besides the number a day
/// (which lives in [Settings.reminders]) and the scheduling history.
@immutable
class ReminderRecord {
  const ReminderRecord({this.settings = const ReminderSettings(), this.state = const ReminderState()});

  final ReminderSettings settings;
  final ReminderState state;

  ReminderRecord copyWith({ReminderSettings? settings, ReminderState? state}) =>
      ReminderRecord(settings: settings ?? this.settings, state: state ?? this.state);
}

/// Reminders, version 1: `{"settings": {...}, "state": {...}}` in the
/// engine's JSON forms.
final reminderRecord = RecordType<ReminderRecord>(
  key: 'reminders',
  version: 1,
  encode: (r) => {'settings': r.settings.toJson(), 'state': r.state.toJson()},
  decode: (data) => ReminderRecord(
    settings: ReminderSettings.fromJson(data['settings'] as Json),
    state: ReminderState.fromJson(data['state'] as Json),
  ),
);

/// Eating occasions in a day's log: meals and snacks, items added at the
/// same time counting once.
int eatingOccasions(TodayState day) =>
    {?day.breakfast?.time, ?day.lunch?.time, ?day.dinner?.time, for (final item in day.extras) item.time}.length;

final reminderRecordProvider = NotifierProvider<RemindersController, ReminderRecord>(RemindersController.new);

class RemindersController extends Notifier<ReminderRecord> with PersistedNotifier<ReminderRecord> {
  @override
  RecordType<ReminderRecord> get record => reminderRecord;

  DateTime _now() => ref.read(clockProvider)();

  /// The settings in force (as [reminderSettingsProvider], which watches
  /// this notifier and so cannot be read from it).
  ReminderSettings get _settings => effectiveReminderSettings(state.settings, ref.read(settingsProvider).reminders);

  @override
  ReminderRecord build() {
    final stored = loadStored() ?? const ReminderRecord();
    // Today's log is the source for today's occasions; later logs arrive
    // through the listener and are stored.
    ref.listen(todayProvider, (previous, next) {
      final count = eatingOccasions(next);
      if (count != state.state.occasions[next.date]) {
        state = state.copyWith(state: _schedule.logged(next.date, count, _now()));
      }
    });
    final today = ref.read(todayProvider);
    final count = eatingOccasions(today);
    if (count == (stored.state.occasions[today.date] ?? 0)) return stored;
    final occasions = {...stored.state.occasions};
    count > 0 ? occasions[today.date] = count : occasions.remove(today.date);
    return stored.copyWith(state: stored.state.copyWith(occasions: occasions));
  }

  /// The schedule over the stored state (not the view with today's pause
  /// folded in), so a pause set by the emergency screen is never stored as
  /// a "Not today".
  ReminderSchedule get _schedule =>
      ReminderSchedule(settings: _settings, state: state.state, context: ref.read(reminderContextProvider));

  void _setState(ReminderState next) {
    if (!identical(next, state.state)) state = state.copyWith(state: next);
  }

  /// Settles prompts whose 2 hours passed, and records [shown] as shown.
  void refresh({Reminder? shown}) {
    final now = _now();
    final schedule = _schedule;
    var next = schedule.settled(now);
    if (shown != null) {
      next = ReminderSchedule(settings: schedule.settings, state: next, context: schedule.context).showed(shown, now);
    }
    _setState(next);
  }

  /// The device delivered [reminder] as a notification at its time while
  /// the app was closed (platform/notifications): it counts as shown then,
  /// and prompts whose 2 hours passed are settled. The caller passes only
  /// one that was still due when it fired and with notifications allowed
  /// (platform/notifications/reminder_delivery.dart); recording it again
  /// changes nothing.
  ///
  /// With [settle] false the prompts are not settled yet, so answers given
  /// from the notification's buttons while the app was closed can be
  /// applied at their own time first; the caller then calls [refresh].
  void delivered(Reminder reminder, {bool settle = true}) {
    final schedule = _schedule;
    final shown = ReminderSchedule(
      settings: schedule.settings,
      state: schedule.showed(reminder, reminder.at),
      context: schedule.context,
    );
    _setState(settle ? shown.settled(_now()) : shown.state);
  }

  /// A tap on a reminder (any of its buttons).
  void answer() => _setState(_schedule.answered(_now()));

  /// "Not today": the rest of today is quiet. Today's card shows the pause.
  void notToday() {
    ref.read(todayProvider.notifier).pause();
    _setState(_schedule.notToday(ref.read(currentDateProvider), _now()));
  }

  /// A notification's "Later" or a tap on it at [at] (which may be a while
  /// ago, when Nouri was closed): it counts as an answer then.
  void answerAt(DateTime at, {Reminder? reminder}) =>
      _setState(reminder == null ? _schedule.answered(at) : _schedule.answeredPrompt(reminder, at));

  /// A notification's "Not today" at [at] for [date] (pressed on
  /// [reminder]'s notification): as the banner's "Not today", recorded when
  /// it was pressed. Today's card shows the pause when [date] is today.
  void notTodayAt(DateTime date, DateTime at, {Reminder? reminder}) {
    if (date == ref.read(currentDateProvider)) ref.read(todayProvider.notifier).pause();
    _setState(_schedule.notToday(date, at, reminder: reminder));
  }

  /// Yesterday (or another past [date]) remembered with [count] eating
  /// occasions: the day keeps whichever is more, what was logged on it or
  /// what was remembered.
  void recalled(DateTime date, int count) {
    final had = state.state.occasions[date] ?? 0;
    if (count <= had) return;
    _setState(state.state.copyWith(occasions: {...state.state.occasions, date: count}));
  }

  void undoNotToday() {
    ref.read(todayProvider.notifier).unpause();
    _setState(_schedule.undoNotToday(ref.read(currentDateProvider)));
  }

  /// How many a day, 0 to 3, within the gate. Slots follow the number.
  void setPerDay(int count) {
    final max = ref.read(gatesProvider).maxReminders;
    final n = count.clamp(0, max);
    ref.read(settingsProvider.notifier).setReminders(n);
    state = state.copyWith(settings: state.settings.copyWith(slots: ReminderSettings.slotsFor(n), fewerDays: false));
  }

  /// Moves [slot]'s meal time by [minutes].
  void moveMeal(CaptureSlot slot, int minutes) {
    final settings = _settings;
    state = state.copyWith(settings: settings.withMealMinute(slot, settings.mealMinute(slot) + minutes));
  }

  /// Moves the start or the end of quiet hours by [minutes], around the clock.
  void moveQuiet({required bool start, required int minutes}) {
    final s = state.settings;
    int wrap(int m) => (m + minutes) % (24 * 60);
    state = state.copyWith(
      settings: start ? s.copyWith(quietStart: wrap(s.quietStart)) : s.copyWith(quietEnd: wrap(s.quietEnd)),
    );
  }

  void toggleWinBack() => state = state.copyWith(settings: state.settings.copyWith(winBack: !state.settings.winBack));

  /// The person's cue reminder for their plan, or null to remove it (phase 8;
  /// stored only here). It uses the shared budget: on a cue day it takes the
  /// place of the earliest check-in (the engine's `plannedFor`).
  void setCue(CueReminder? cue) {
    if (state.settings.cue == cue) return;
    state = state.copyWith(settings: state.settings.copyWith(cue: () => cue));
  }

  /// Applies [settings] chosen through an offer (step-down, easier, "ask less").
  void _apply(ReminderSettings settings) {
    ref.read(settingsProvider.notifier).setReminders(settings.perDay);
    state = state.copyWith(settings: settings);
  }

  /// Accepts [offer]. A step-down remembers what to step back up to.
  void accept(ReminderOffer offer) {
    final before = _settings;
    final schedule = _schedule;
    final today = ref.read(currentDateProvider);
    final next = switch (offer.kind) {
      ReminderOfferKind.stepUp => schedule.steppedUp(today),
      _ => schedule.steppedDownFrom(state.state.beforeStepDown ?? before, today),
    };
    _apply(offer.settings);
    _setState(next);
  }

  void decline() => _setState(_schedule.declined(ref.read(currentDateProvider)));

  /// "Ask less" on the day-14 welcome-back message.
  void askLess() {
    final fewer = steppedDown(_settings);
    if (fewer == null) return;
    final schedule = _schedule;
    _apply(fewer);
    _setState(schedule.answered(_now()));
  }

  /// Every non-safety reminder pauses for [days].
  void pauseAll(int days) {
    final schedule = _schedule;
    final answered = ReminderSchedule(
      settings: schedule.settings,
      state: schedule.answered(_now()),
      context: schedule.context,
    );
    _setState(answered.pausedFor(ref.read(currentDateProvider), days));
  }

  /// "Pause a week" on an offer: the pause, and the offer counts as
  /// answered so it is not made again for a while.
  void pauseFromOffer(int days) {
    pauseAll(days);
    decline();
  }

  void unpause() => _setState(_schedule.unpaused());

  /// "Take a break" in Me: everything pauses for [days]; [forHealth]
  /// ("tracking isn't good for me right now") also stops welcome-back
  /// messages (0012 §3).
  void takeBreak({required int days, required bool forHealth}) {
    pauseAll(days);
    if (forHealth && state.settings.winBack) toggleWinBack();
  }

  void resume(CaptureSlot slot) => _setState(_schedule.resumed(slot));

  /// The cue reminder runs again now (0012: ignored prompts pause it).
  void resumeCue() => _setState(_schedule.resumedCue());

  /// "Keep it" on the cue's change offer after its second pause (0012).
  void keepCue() => _setState(_schedule.keptCue());

  /// Moves the cue reminder by [minutes], around the clock.
  void moveCue(int minutes) {
    final cue = state.settings.cue;
    if (cue == null) return;
    setCue(CueReminder(minute: (cue.minute + minutes) % (24 * 60), weekdays: cue.weekdays));
  }

  void keep(CaptureSlot slot) => _setState(_schedule.kept(slot));

  /// "Switch it off" on a slot that keeps being ignored: one reminder fewer,
  /// that one.
  void switchOff(CaptureSlot slot) {
    final settings = _settings;
    final slots = {...settings.slots}..remove(slot);
    _apply(settings.copyWith(slots: slots));
    _setState(_schedule.resumed(slot));
  }
}

/// The reminder settings in force: the stored ones, with the slots following
/// the number a day chosen in Me or at setup.
final reminderSettingsProvider = Provider<ReminderSettings>(
  (ref) => effectiveReminderSettings(
    ref.watch(reminderRecordProvider.select((r) => r.settings)),
    ref.watch(settingsProvider.select((s) => s.reminders)),
  ),
);

/// [stored] with its slots following [count], the number a day chosen in
/// Me or at setup.
ReminderSettings effectiveReminderSettings(ReminderSettings stored, int count) =>
    stored.perDay == count ? stored : stored.copyWith(slots: ReminderSettings.slotsFor(count), fewerDays: false);

/// What the app knows that changes reminders: when setup finished, the
/// safety gate (eating-disorder answers or under 18, 0003 parts 4 and 5),
/// the emergency hold (0003 part 2) or a part 2.1 safety pause, and the
/// cap a low period sets on offers and any extra quiet windows, plain
/// times only (profile_state.dart). Nouri has no
/// tracking of a rise in eating-disorder flags yet, so that input stays
/// off.
final reminderContextProvider = Provider<ReminderContext>((ref) {
  final profile = ref.watch(profileProvider);
  final gates = ref.watch(gatesProvider);
  return ReminderContext(
    startedOn: profile.completedOn == null ? null : calendarDate(profile.completedOn!),
    gated: gates.maxReminders < maxRemindersPerDay,
    safetyPause: ref.watch(safetyPauseProvider),
    offerCap: ref.watch(reminderStepUpCapProvider),
    extraQuiet: ref.watch(reminderExtraQuietProvider),
  );
});

/// Whether the cutting-down goal's counting is paused (≥2 lost-control tags
/// in 14 days, a 0003 part 4.4 alert, H "More fixed rules"; or a safety
/// pause or the emergency hold, 0003 parts 2 and 2.1). Its cue
/// reminder is then not planned (design "Reminders"), and comes back when
/// the pause ends. A goal of a kind this build hides counts as no goal
/// (shownCutDownGoalProvider).
final cutDownCuePausedProvider = Provider<bool>((ref) {
  final kind = ref.watch(shownCutDownGoalProvider)?.kind;
  return kind != null && ref.watch(cutDownAccessProvider(kind)).form == CutDownForm.paused;
});

/// The engine's schedule for this person. Today's pause (from "Not today"
/// or after the emergency screen) quiets today. A paused cutting-down goal
/// plans no cue reminder.
final reminderScheduleProvider = Provider<ReminderSchedule>((ref) {
  final stored = ref.watch(reminderRecordProvider.select((r) => r.state));
  final today = ref.watch(todayProvider.select((d) => (date: d.date, paused: d.paused)));
  final state = today.paused && !stored.notToday.contains(today.date)
      ? stored.copyWith(notToday: {...stored.notToday, today.date})
      : stored;
  final settings = ref.watch(reminderSettingsProvider);
  return ReminderSchedule(
    settings: ref.watch(cutDownCuePausedProvider) ? settings.copyWith(cue: () => null) : settings,
    state: state,
    context: ref.watch(reminderContextProvider),
  );
});

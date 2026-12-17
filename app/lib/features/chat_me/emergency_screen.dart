import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../today_log/today_log_state.dart';
import 'safety_state.dart';

/// A red flag fired for [stop]: records it, holds the person and opens the
/// emergency screen. The only way in: the router sends the emergency
/// address to Today while no hold stands.
void openEmergency(BuildContext context, WidgetRef ref, RedFlagStop stop) {
  ref.read(safetyProvider.notifier).hold(stop);
  context.push(Routes.emergency);
}

/// The level-3 hard stop (0003): full screen above everything, a call to
/// 112, what to do while waiting, and "I'm safe now" after a delay. It
/// cannot be swiped or backed away, and no toast covers it.
class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  /// The number the big button dials.
  static final emergencyCall = Uri(scheme: 'tel', path: '112');

  /// What the demo red-flag message said; kept with the time (Safe screen:
  /// "What happened and the time are kept on this phone").
  static const demoMessage = 'Chest pain with trouble breathing';

  /// The rule the demo message fires.
  static const demoStop = chestPainStop;

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen> {
  late final Timer _safeTimer;
  bool _safeShown = false;

  /// Whether an emergency held when the screen opened. The hold and its
  /// record come only from what fired it ([openEmergency]); the router
  /// sends a typed address to Today, but the browser's history restores a
  /// pushed page without asking the router, so the screen checks too.
  late final bool _held = ref.read(emergencyHoldProvider);

  @override
  void initState() {
    super.initState();
    _safeTimer = Timer(NouriDurations.safeButtonDelay, () => setState(() => _safeShown = true));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // No emergency (browser back after "I'm safe now"): nothing to show.
      if (!_held) return context.go(Routes.today);
      // "Nouri has paused everything else": no toast on top, no prompts today.
      ref.read(toastProvider.notifier).dismiss();
      ref.read(todayProvider.notifier).pause();
    });
  }

  @override
  void dispose() {
    _safeTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_held) return const ColoredBox(color: NouriColors.paper);
    final stop = ref.watch(redFlagStopProvider);
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: NouriColors.emergencyPaper,
        body: Padding(
          padding: EdgeInsets.fromLTRB(
            NouriSpace.gutter,
            NouriInsets.top(context) + NouriSpace.x32,
            NouriSpace.gutter,
            NouriInsets.bottom(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: NouriSpace.x16,
            children: [
              Row(
                spacing: NouriSpace.x8,
                children: [
                  const NouriIcon(NouriIcons.warning, size: 18, color: NouriColors.emergencyAccent),
                  Text(
                    EmergencyCopy.eyebrow(stop.lang),
                    style: _eyebrowBold.copyWith(color: NouriColors.emergencyAccent),
                  ),
                ],
              ),
              Semantics(
                header: true,
                child: Text(stop.headline, style: NouriText.displayAlert.copyWith(color: NouriColors.emergencyInk)),
              ),
              Text(
                EmergencyCopy.callNow(stop.lang),
                style: NouriText.body.copyWith(height: 1.5, color: NouriColors.emergencyBody),
              ),
              // The call button and the card sit 8 px further down (CSS `margin-top: 8px`).
              Padding(
                padding: const EdgeInsets.only(top: NouriSpace.x8),
                child: _CallButton(lang: stop.lang),
              ),
              Padding(
                padding: const EdgeInsets.only(top: NouriSpace.x8),
                child: _WhileYouWait(steps: stop.steps, lang: stop.lang),
              ),
              const Spacer(),
              SizedBox(
                height: NouriSize.buttonLarge,
                child: AnimatedSwitcher(
                  duration: NouriDurations.medium,
                  child: _safeShown
                      ? NouriTap(
                          onTap: () {
                            // Today is quiet on the day of release too, so
                            // the Safe screen's "No reminders until
                            // tomorrow" holds after midnight (audit
                            // pre-pass round 2, B1).
                            ref.read(todayProvider.notifier).pause();
                            ref.read(safetyProvider.notifier).release();
                            context.go(Routes.safe);
                          },
                          color: NouriColors.white,
                          border: const BorderSide(color: NouriColors.emergencyOutline),
                          borderRadius: BorderRadius.circular(NouriSize.buttonLarge / 2),
                          child: Center(
                            child: Text(
                              EmergencyCopy.safeNow(stop.lang),
                              style: NouriText.bodyStrong.copyWith(color: NouriColors.emergencyInk),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            EmergencyCopy.safeSoon(stop.lang),
                            style: NouriText.caption.copyWith(color: NouriColors.emergencyNote),
                          ),
                        ),
                ),
              ),
              Text(
                EmergencyCopy.notADoctor(stop.lang),
                textAlign: TextAlign.center,
                style: NouriText.caption.copyWith(height: 1.4, color: NouriColors.emergencyNote),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Eyebrows on this screen are bold (CSS `font-weight: 700`).
final _eyebrowBold = NouriText.eyebrow.copyWith(
  fontWeight: FontWeight.w700,
  fontVariations: const [FontVariation.weight(700)],
);

/// "Call 112": dials the emergency number.
class _CallButton extends ConsumerWidget {
  const _CallButton({required this.lang});

  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      height: 72,
      child: NouriTap(
        onTap: () => ref.read(dialerProvider)(EmergencyScreen.emergencyCall),
        color: NouriColors.emergencyCall,
        shadows: NouriShadows.emergencyCall,
        borderRadius: BorderRadius.circular(NouriRadius.card),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: NouriSpace.x12,
          children: [
            const NouriIcon(NouriIcons.phone, size: 24, color: NouriColors.white),
            Text(
              EmergencyCopy.callButton(lang),
              style: NouriText.bodyStrong.copyWith(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation.weight(700)],
                color: NouriColors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The rule's own steps (audit S1).
class _WhileYouWait extends StatelessWidget {
  const _WhileYouWait({required this.steps, required this.lang});

  final List<String> steps;
  final String lang;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: NouriSpace.x4, horizontal: NouriSpace.x16),
      decoration: BoxDecoration(
        color: NouriColors.white,
        border: Border.all(color: NouriColors.emergencyLine),
        borderRadius: BorderRadius.circular(NouriRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: NouriSpace.x12, bottom: NouriSpace.x4),
            child: Text(
              EmergencyCopy.whileYouWait(lang),
              style: _eyebrowBold.copyWith(color: NouriColors.emergencyAccent),
            ),
          ),
          for (final (i, step) in steps.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
              decoration: i == steps.length - 1
                  ? null
                  : const BoxDecoration(
                      border: Border(bottom: BorderSide(color: NouriColors.emergencyDivider)),
                    ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x12,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      '${i + 1}',
                      style: NouriText.title.copyWith(height: 1, color: NouriColors.emergencyCall),
                    ),
                  ),
                  Expanded(
                    child: Text(step, style: NouriText.body.copyWith(height: 1.4, color: NouriColors.emergencyInk)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

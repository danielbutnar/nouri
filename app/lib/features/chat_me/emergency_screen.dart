import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import '../today_log/today_log_state.dart';
import 'safety_state.dart';

/// The level-3 hard stop (0003): full screen above everything, a call to
/// 112, what to do while waiting, and "I'm safe now" after a delay. It
/// cannot be swiped or backed away, and no toast covers it.
class EmergencyScreen extends ConsumerStatefulWidget {
  const EmergencyScreen({super.key});

  /// The number the big button dials.
  static final emergencyCall = Uri(scheme: 'tel', path: '112');

  /// What the demo red-flag message said; kept with the time (Safe screen:
  /// "Your message and the time are kept on this phone").
  static const demoMessage = 'Chest pain with trouble breathing';

  @override
  ConsumerState<EmergencyScreen> createState() => _EmergencyScreenState();
}

class _EmergencyScreenState extends ConsumerState<EmergencyScreen> {
  late final Timer _safeTimer;
  bool _safeShown = false;

  @override
  void initState() {
    super.initState();
    _safeTimer = Timer(NouriDurations.safeButtonDelay, () => setState(() => _safeShown = true));
    // "Nouri has paused everything else": no toast on top, no prompts today.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(safetyProvider.notifier).hold(EmergencyScreen.demoMessage);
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
                  Text('THIS NEEDS HELP NOW', style: _eyebrowBold.copyWith(color: NouriColors.emergencyAccent)),
                ],
              ),
              Semantics(
                header: true,
                child: Text(
                  'Chest pain with trouble breathing needs a doctor now.',
                  style: NouriText.displayAlert.copyWith(color: NouriColors.emergencyInk),
                ),
              ),
              Text(
                'Call 112 now. Nouri has paused everything else.',
                style: NouriText.body.copyWith(height: 1.5, color: NouriColors.emergencyBody),
              ),
              // The call button and the card sit 8 px further down (CSS `margin-top: 8px`).
              const Padding(
                padding: EdgeInsets.only(top: NouriSpace.x8),
                child: _CallButton(),
              ),
              const Padding(
                padding: EdgeInsets.only(top: NouriSpace.x8),
                child: _WhileYouWait(),
              ),
              const Spacer(),
              SizedBox(
                height: NouriSize.buttonLarge,
                child: AnimatedSwitcher(
                  duration: NouriDurations.medium,
                  child: _safeShown
                      ? NouriTap(
                          onTap: () {
                            ref.read(safetyProvider.notifier).release();
                            context.go(Routes.safe);
                          },
                          color: NouriColors.white,
                          border: const BorderSide(color: NouriColors.emergencyOutline),
                          borderRadius: BorderRadius.circular(NouriSize.buttonLarge / 2),
                          child: Center(
                            child: Text(
                              "I'm safe now",
                              style: NouriText.bodyStrong.copyWith(color: NouriColors.emergencyInk),
                            ),
                          ),
                        )
                      : Center(
                          child: Text(
                            'A button to say you are safe appears in a few seconds',
                            style: NouriText.caption.copyWith(color: NouriColors.emergencyNote),
                          ),
                        ),
                ),
              ),
              Text(
                "Nouri is an app, not a doctor. This screen can't be switched off.",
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
  const _CallButton();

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
              'Call 112',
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

const _waitSteps = [
  "Sit down and stay still. Don't drive yourself.",
  'Unlock the door so help can get in.',
  'Keep the phone with you, on speaker.',
];

class _WhileYouWait extends StatelessWidget {
  const _WhileYouWait();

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
            child: Text('WHILE YOU WAIT', style: _eyebrowBold.copyWith(color: NouriColors.emergencyAccent)),
          ),
          for (final (i, step) in _waitSteps.indexed)
            Container(
              padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
              decoration: i == _waitSteps.length - 1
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

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../tokens.dart';
import '../typography.dart';
import 'tap.dart';

/// Where a toast sits above the bottom edge, per screen (mockup values).
abstract final class ToastOffset {
  /// Tab screens: just above the tab bar.
  static const tab = 106.0;

  /// Today: above the "Tell Nouri" bar.
  static const today = 170.0;

  /// Shop: above the totals bar.
  static const shop = 186.0;

  /// Full-screen pages without the tab bar.
  static const page = 112.0;
}

/// One button on a toast ("Undo"), offered only while the toast shows.
@immutable
class ToastAction {
  const ToastAction(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;
}

/// A short confirmation ("Lunch added: Ciorbă de burtă"), or a short note
/// that something did not happen ([failed]: no tick).
@immutable
class ToastMessage {
  const ToastMessage(this.text, {this.bottom = ToastOffset.tab, this.failed = false, this.action});

  final String text;

  /// A button on the toast ("Undo"), or null.
  final ToastAction? action;

  /// Something did not happen ("This phone didn't allow the copy"): the
  /// toast shows no tick, so it never looks like a success.
  final bool failed;

  /// Distance from the bottom of the screen; see [ToastOffset].
  final double bottom;
}

/// Shows one toast at a time for [NouriDurations.toast] (or the duration
/// given to [ToastController.show]).
///
/// Usage: `ref.read(toastProvider.notifier).show('Added: Un măr', bottom: ToastOffset.today)`.
final toastProvider = NotifierProvider<ToastController, ToastMessage?>(ToastController.new);

class ToastController extends Notifier<ToastMessage?> {
  Timer? _timer;

  /// True right after [show], while the navigation that caused the toast
  /// (if any) is still settling.
  bool _fresh = false;
  Timer? _freshTimer;

  /// Called once when the current toast stops showing, whatever the reason
  /// (timed out, replaced, dismissed, a later navigation, its action used).
  VoidCallback? _onEnd;

  @override
  ToastMessage? build() {
    ref.onDispose(() {
      _timer?.cancel();
      _freshTimer?.cancel();
      _onEnd = null;
    });
    return null;
  }

  /// Shows [text]. [action] adds a button ("Undo") that works only while the
  /// toast shows; [onEnd] runs once when the toast stops showing, so what
  /// the action needed can be let go.
  void show(
    String text, {
    double bottom = ToastOffset.tab,
    bool failed = false,
    ToastAction? action,
    Duration duration = NouriDurations.toast,
    VoidCallback? onEnd,
  }) {
    _end();
    _timer?.cancel();
    _timer = Timer(duration, dismiss);
    _fresh = true;
    _freshTimer?.cancel();
    _freshTimer = Timer(NouriDurations.medium, () => _fresh = false);
    _onEnd = onEnd;
    state = ToastMessage(text, bottom: bottom, failed: failed, action: action);
  }

  void dismiss() {
    _timer?.cancel();
    state = null;
    _end();
  }

  /// The toast's action was tapped: the toast goes, then the action runs
  /// (it may show a toast of its own), then the toast's end.
  void act() {
    final action = state?.action;
    final onEnd = _onEnd;
    _onEnd = null;
    _timer?.cancel();
    state = null;
    action?.onTap();
    onEnd?.call();
  }

  void _end() {
    final onEnd = _onEnd;
    _onEnd = null;
    onEnd?.call();
  }

  /// Called on every route change. A toast belongs to the moment it was
  /// shown: the navigation that caused it keeps it, a later one clears it.
  void onNavigated() {
    if (state != null && !_fresh) dismiss();
  }
}

/// Renders the current toast above everything (sheets included).
/// Mounted once, by the app's `MaterialApp.builder`.
class ToastLayer extends ConsumerWidget {
  const ToastLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = ref.watch(toastProvider);
    if (message == null) return const SizedBox.shrink();
    return Positioned(
      left: NouriSpace.gutter,
      right: NouriSpace.gutter,
      bottom: message.bottom,
      // Above the Navigator there is no Material, so give the text its own.
      child: Material(
        type: MaterialType.transparency,
        child: NouriToast(
          message.text,
          failed: message.failed,
          actionLabel: message.action?.label,
          onAction: message.action == null ? null : ref.read(toastProvider.notifier).act,
        ),
      ),
    );
  }
}

/// The toast itself: ink, 14 px corners, olive tick (an info mark when
/// [failed]), and an optional button ([actionLabel], drawn like the food
/// preferences' Undo bar).
class NouriToast extends StatelessWidget {
  const NouriToast(this.text, {super.key, this.failed = false, this.actionLabel, this.onAction});

  final String text;

  /// See [ToastMessage.failed].
  final bool failed;

  /// The button's words ("Undo"), or null for no button.
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: actionLabel == null
            ? const EdgeInsets.symmetric(vertical: NouriSpace.x12, horizontal: NouriSpace.x16)
            : const EdgeInsets.only(left: NouriSpace.x16, right: NouriSpace.x4),
        decoration: BoxDecoration(
          color: NouriColors.ink,
          borderRadius: BorderRadius.circular(NouriRadius.thumb),
          boxShadow: NouriShadows.toast,
        ),
        child: Row(
          spacing: NouriSpace.x12,
          children: [
            failed
                ? const NouriIcon(NouriIcons.info, size: 18, strokeWidth: 2, color: NouriColors.surface)
                : const NouriIcon(NouriIcons.check, size: 18, strokeWidth: 2.4, color: NouriColors.oliveOnInk),
            Expanded(
              child: Text(text, style: NouriText.labelPlain.copyWith(color: NouriColors.surface)),
            ),
            if (actionLabel case final label?)
              NouriTap(
                onTap: onAction,
                borderRadius: BorderRadius.circular(NouriSize.touch / 2),
                child: SizedBox(
                  height: NouriSize.touch,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: NouriSpace.x6,
                      children: [
                        const NouriIcon(NouriIcons.undo, size: 16, strokeWidth: 2, color: NouriColors.oliveOnInk),
                        Text(label, style: NouriText.label.copyWith(color: NouriColors.oliveOnInk)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

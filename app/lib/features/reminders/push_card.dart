// Me › Reminders › On this phone: reminders as notifications through the push
// Worker (0012 "Delivery"; docs/design/push-worker.md section 11). Shown only
// in a build with a push Worker (push_config.dart), so the default build and
// the live site are unchanged.
//
// Behaviour evidence: 0012 "Delivery" (Apple requires a tap on a button and
// the Home Screen app, iOS 16.4+, before a web app may ask; so the
// permission is asked only when the person taps here, never on open) and
// 0012 section 2 (the skip signal and the push address are personal data,
// so this card says what goes to the server before anything is sent). No
// study tests the wording of a notification-permission card; it follows the
// consent pattern of the sync screen (0003 part 6).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../platform/push/push_client.dart';
import '../../platform/push/push_controller.dart';

/// What goes to the reminder server, in the words of the design's "Data held" table (section 5).
const pushDataNotice =
    "Nouri's reminder server (on Cloudflare) gets this phone's push address, your time zone, your reminder times, "
    'quiet hours and pauses, the date of your last log, and a note when a reminder is no longer needed today. Never '
    'what you eat or anything about your health. Turning it off removes this phone; with no phone left, the server '
    'keeps nothing.';

const pushInstallHint =
    'On iPhone, notifications work only from the Home Screen app: in Safari, tap Share, then Add to Home Screen, '
    'and open Nouri from there.';

String? pushProblemText(PushEnableResult? problem) => switch (problem) {
  PushEnableResult.denied =>
    'Notifications are off for Nouri. Allow them in your browser or phone settings, then try again.',
  PushEnableResult.offline => "No connection, so nothing changed. Try again when you're online.",
  PushEnableResult.failed => "Couldn't turn them on. Try again.",
  PushEnableResult.unsupported => "This browser can't show Nouri's notifications.",
  PushEnableResult.needsInstall => pushInstallHint,
  PushEnableResult.on || null => null,
};

class PushCard extends ConsumerWidget {
  const PushCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final push = ref.watch(pushControllerProvider);
    final controller = ref.read(pushControllerProvider.notifier);
    final problem = pushProblemText(push.problem);
    final children = <Widget>[
      const Eyebrow('Notifications'),
      if (push.on) ...[
        Text('Reminders on this phone: on', style: NouriText.title),
        Text(
          'They arrive at their time even when Nouri is closed, and still show on Today when you open it.',
          style: NouriText.caption.copyWith(color: NouriColors.textSecondary),
        ),
        NouriButton(
          label: 'Turn off on this phone',
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: push.busy
              ? null
              : () async {
                  final toast = ref.read(toastProvider.notifier);
                  final done = await controller.disable();
                  toast.show(
                    done ? 'Notifications off on this phone.' : 'No connection, so nothing changed. Try again.',
                    bottom: ToastOffset.page,
                  );
                },
        ),
      ] else if (push.needsInstall) ...[
        Text('Get reminders on this phone', style: NouriText.title),
        Text(pushInstallHint, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
      ] else if (!push.signedIn) ...[
        Text('Get reminders on this phone', style: NouriText.title),
        Text(
          'Sign in first (Me, Account): the reminder server knows this phone only through your sign-in.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
      ] else ...[
        Text('Get reminders on this phone', style: NouriText.title),
        Text(
          'As notifications at their time, even when Nouri is closed. Your phone asks you to allow them.',
          style: NouriText.body.copyWith(color: NouriColors.textSecondary),
        ),
        const NouriNote(text: pushDataNotice),
        NouriButton(
          label: push.busy ? 'Turning on…' : 'Get reminders on this phone',
          expand: true,
          onPressed: push.busy ? null : controller.enable,
        ),
      ],
      if (problem != null && !push.on && !push.needsInstall)
        Text(problem, style: NouriText.caption.copyWith(color: NouriColors.textSecondary)),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
      child: NouriCard(
        padding: const EdgeInsets.all(NouriSpace.x16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: NouriSpace.x12, children: children),
      ),
    );
  }
}

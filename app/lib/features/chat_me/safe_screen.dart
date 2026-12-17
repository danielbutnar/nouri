import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/clipboard.dart';
import '../../design/design.dart';
import '../../router.dart';
import 'household_state.dart';
import 'me_state.dart';
import 'safe_copy.dart';
import 'safety_state.dart';
import 'widgets/sheets.dart';

/// After "I'm safe now": a calm follow-up. What is paused and how it ends,
/// an offer to tell someone (the household's other adult in the demo
/// build), and a record kept for the doctor. It opens only after today's
/// emergency (router, [safeScreenOpens]) and speaks the emergency's
/// language, in the person's form of address ([SafeCopy]).
///
/// Behaviour evidence: research/behaviour/05 S3 sets "one-tap route to human
/// help and crisis lines (Romania: 112)" as a design rule of a bounded coach
/// (S3 is B for short-term help from chatbots, C long-term; the rule itself
/// is not tested), and the 112 line here repeats it. 0012 §1 keeps safety
/// messages (0003's only) outside the reminder budget, and 0012 §3's "Not
/// today" day-pause is the mechanism behind "No reminders until tomorrow"
/// (grade C design choice). "Tell someone" leans on 05 S4 (close ties help,
/// B, for weight, never forced): not about emergencies. No behaviour study
/// tests a follow-up screen after an emergency; the rest (what is paused,
/// the kept record) follows 0003, not behaviour evidence.
class SafeScreen extends ConsumerWidget {
  const SafeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = ref.watch(_safeCopyProvider);
    return Scaffold(
      backgroundColor: NouriColors.paper,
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
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: NouriColors.oliveTint, shape: BoxShape.circle),
                child: const NouriIcon(NouriIcons.heart, size: 26, color: NouriColors.oliveDeep),
              ),
            ),
            Semantics(header: true, child: Text(copy.headline, style: NouriText.display.copyWith(letterSpacing: 0))),
            Text(copy.body, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
            const _FollowUpCard(),
            const Spacer(),
            NouriButton(label: copy.backToToday, expand: true, onPressed: () => context.go(Routes.today)),
          ],
        ),
      ),
    );
  }
}

/// The Safe screen's words: the latest emergency's language, and the
/// person's form of address for Romanian.
final _safeCopyProvider = Provider.autoDispose<SafeCopy>(
  (ref) => SafeCopy(
    lang: ref.watch(latestEmergencyProvider)?.lang ?? 'en',
    address: ref.watch(settingsProvider.select((s) => s.address)),
    // The tab bar's own label for Me (shell/app_shell.dart).
    meTab: ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian ? 'Eu' : 'Me',
  ),
);

class _FollowUpCard extends ConsumerWidget {
  const _FollowUpCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final adult = ref.watch(householdAdultProvider);
    final told = ref.watch(toldHouseholdProvider);
    final copy = ref.watch(_safeCopyProvider);
    // A part 2.1 emergency (0003) started a pause with no end date.
    final paused = ref.watch(safetyProvider.select((s) => s.pause != null));
    return NouriCard(
      padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _FollowUpRow(
            icon: NouriIcons.clock,
            padding: NouriSpace.x16,
            child: Text(copy.quiet(paused: paused)),
          ),
          const CardDivider(),
          _FollowUpRow(
            icon: NouriIcons.person,
            padding: NouriSpace.x12,
            child: told
                ? ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: NouriSize.touch),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(copy.told(adult?.name), style: const TextStyle(color: NouriColors.oliveDeep)),
                    ),
                  )
                : Row(
                    spacing: NouriSpace.x12,
                    children: [
                      Expanded(child: Text(copy.ask(adult?.name))),
                      NouriButton(
                        label: copy.tell(adult?.name),
                        variant: NouriButtonVariant.dark,
                        size: NouriButtonSize.small,
                        onPressed: () => showNouriSheet(context, _TellSheet(name: adult?.name)),
                      ),
                    ],
                  ),
          ),
          const CardDivider(),
          _FollowUpRow(icon: NouriIcons.document, padding: NouriSpace.x16, child: Text(copy.kept)),
        ],
      ),
    );
  }
}

/// The note, shown in full, for the person to send themselves: in their
/// message or email app, or copied (audit S2). Nouri has no channel to
/// anyone and never claims to have sent anything; if the phone cannot open
/// the app, nothing is marked as done.
class _TellSheet extends ConsumerWidget {
  const _TellSheet({required this.name});

  /// Who the note is for, when the household has another adult (demo
  /// build); null: whoever the person chooses.
  final String? name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final copy = ref.watch(_safeCopyProvider);
    final note = householdNote(copy.lang);
    final safety = ref.read(safetyProvider.notifier);
    final toast = ref.read(toastProvider.notifier);
    final dial = ref.read(dialerProvider);
    final navigator = Navigator.of(context);
    void done() {
      safety.tellHousehold();
      navigator.pop();
    }

    Future<void> open(Uri link) async {
      final opened = await dial(link).catchError((Object _) => false);
      if (opened) {
        done();
      } else {
        toast.show(copy.couldNotOpen, bottom: ToastOffset.page, failed: true);
      }
    }

    return NouriSheet(
      title: copy.sheetTitle(name),
      subtitle: copy.sheetSubtitle(name),
      children: [
        NouriNote(text: '„$note”'),
        NouriButton(label: copy.openMessages, expand: true, onPressed: () => open(smsLink(note))),
        NouriButton(
          label: copy.openEmail,
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () => open(mailLink(note, copy.lang)),
        ),
        NouriButton(
          label: copy.copyNote,
          variant: NouriButtonVariant.secondary,
          expand: true,
          onPressed: () async {
            if (!await copyText(note)) {
              toast.show(copy.couldNotCopy, bottom: ToastOffset.page, failed: true);
              return;
            }
            done();
            toast.show(copy.copied(name), bottom: ToastOffset.page);
          },
        ),
      ],
    );
  }
}

/// An olive icon beside 15 px text.
class _FollowUpRow extends StatelessWidget {
  const _FollowUpRow({required this.icon, required this.padding, required this.child});

  final NouriIconData icon;

  /// Top and bottom padding (16, or 12 around a 44 px button).
  final double padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: padding),
      child: Row(
        spacing: NouriSpace.x12,
        children: [
          NouriIcon(icon, size: 22, strokeWidth: 1.8, color: NouriColors.olive),
          Expanded(
            child: DefaultTextStyle.merge(style: NouriText.body, child: child),
          ),
        ],
      ),
    );
  }
}

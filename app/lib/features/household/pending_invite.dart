// A household invite link opened before it could be used (F3): before setup
// is finished (the router sends every address to setup first, so the link
// would be lost) or before the person signed in. The code is kept on this
// phone, setup opens the join screen (with its consent screen, 0014
// decision 7) as soon as it is finished, and Me offers the invite until the
// person joins, says "Not now", or the invite turns out not to work.
//
// Device-only in the sync policy: an invite code is a secret for one
// household (phase 5 spec, "invites"), meant for this person on this phone.
//
// Behaviour evidence (the note on Me: "A household invite you opened is
// waiting", "Open the invite", "Not now"): research/behaviour/05 S1
// (autonomy: the invite is offered with a plain "Not now", never pushed or
// repeated after it) and S4 (support from people the person chooses). No
// study covers keeping an invite across setup or sign-in; that part rests on
// no behaviour evidence (review round 2).
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nouri_sync/nouri_sync.dart';

import '../../data/storage/records.dart';
import '../../data/sync/sync_config.dart';
import '../../design/design.dart';
import '../../router.dart';
import 'household_sync.dart';

/// The kept invite code, version 1: `{"code": "<26 base32 characters>"}`.
final pendingInviteRecord = RecordType<String>(
  key: 'pendingInvite',
  version: 1,
  encode: (code) => {'code': code},
  decode: (data) => normalizeInviteCode('${data['code']}') ?? (throw const FormatException('Not an invite code')),
);

/// The invite waiting on this phone, or null.
final pendingInviteProvider = NotifierProvider<PendingInvite, String?>(PendingInvite.new);

class PendingInvite extends Notifier<String?> {
  @override
  String? build() => ref.watch(userRecordsProvider).load(pendingInviteRecord);

  /// Keeps [code] (as typed or linked) until it is used or set aside.
  void keep(String code) {
    final normal = normalizeInviteCode(code);
    if (normal == null || normal == state) return;
    state = normal;
    unawaited(ref.read(userRecordsProvider).save(pendingInviteRecord, normal).catchError(_report));
  }

  /// Forgets the kept invite ([code]: only when it is that one).
  void forget([String? code]) {
    final kept = state;
    if (kept == null || (code != null && normalizeInviteCode(code) != kept)) return;
    state = null;
    unawaited(ref.read(userRecordsProvider).repository.delete(pendingInviteRecord.key).catchError(_report));
  }

  static void _report(Object error) => debugPrint('Nouri: could not store the household invite ($error).');
}

/// For the router: [location] is a join link opened before setup is finished, so its code is kept (after this
/// frame: the router may be asking while widgets build).
void keepInviteFromLocation(ProviderContainer container, String location) {
  if (!location.startsWith('/join/')) return;
  final code = location.substring('/join/'.length);
  scheduleMicrotask(() => container.read(pendingInviteProvider.notifier).keep(code));
}

/// For the router: where setup leads once it is finished: the kept invite's join screen, or null.
String? pendingJoinLocation(ProviderContainer container) {
  final code = container.read(pendingInviteProvider);
  return code == null ? null : Routes.join(code);
}

/// On Me, under Account: "A household invite is waiting", with the way to it. Only in a build with a backend.
class PendingInviteNote extends ConsumerWidget {
  const PendingInviteNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = ref.watch(pendingInviteProvider);
    if (code == null || !ref.watch(firebaseConfigProvider.select((c) => c.enabled))) return const SizedBox.shrink();
    final signedIn = ref.watch(householdSyncProvider.select((v) => v.available));
    return Padding(
      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x12, NouriSpace.gutter, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: NouriSpace.x8,
        children: [
          NouriNote(
            text: signedIn
                ? 'A household invite you opened is waiting. Nothing is shared until you agree on the next screen.'
                : 'A household invite you opened is waiting. Sign in above to use it; nothing is shared until you '
                      'agree.',
          ),
          NouriButton(
            label: 'Open the invite',
            variant: NouriButtonVariant.secondary,
            expand: true,
            onPressed: () => context.go(Routes.join(code)),
          ),
        ],
      ),
    );
  }
}

// PLACEHOLDER. OWNER: today_log agent, who replaces this file (mockup: Today).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/format.dart';
import '../../data/demo_repository.dart';
import '../../design/design.dart';
import '../placeholder.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = ref.watch(repositoryProvider).today;
    return PlaceholderTabScreen(
      eyebrow: formatLongDate(today),
      title: 'Today',
      owner: 'today_log',
      trailing: NouriPill(
        label: const Text('Not today'),
        textStyle: NouriText.labelQuiet,
        onPressed: () => ref
            .read(toastProvider.notifier)
            .show('No prompts today. Nouri is back tomorrow morning.', bottom: ToastOffset.today),
      ),
    );
  }
}

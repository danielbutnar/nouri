// What the family build shows while its data files load at start (the food
// table, the recipes and the shopping classes, data/catalog.dart): the
// paper background, the name and one quiet line, so no screen ever shows
// demo content first. If a file cannot be read, one plain sentence with
// "Try again", and Export and Delete, which need no data file (0003 part 6;
// phase 3 review finding 11). All in the app's language (the settings are
// read before the data files). An emergency hold never waits for this
// screen (app.dart).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/catalog.dart';
import '../design/design.dart';
import '../features/chat_me/me_state.dart';
import '../features/chat_me/widgets/sheets.dart';

/// The loading line and the failure sentence, in English or Romanian.
String dataLoadingText({required bool failed, bool romanian = false}) => romanian
    ? (failed
          ? 'Nouri nu a putut citi rețetele și datele despre alimente. Încearcă din nou sau închide aplicația și '
                'deschide-o din nou; nimic din ce e al tău nu s-a pierdut.'
          : 'Îți pregătim rețetele')
    : failed
    ? 'Nouri could not read its recipes and food data. Try again, or close the app and open it again; '
          'nothing of yours is lost.'
    : 'Getting your recipes ready';

class DataLoadingScreen extends ConsumerWidget {
  const DataLoadingScreen({super.key, this.failed = false, this.actions = const []});

  /// The data could not be read: say so instead of a spinner.
  final bool failed;

  /// Buttons under the sentence ([DataLoadingFailure]).
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final romanian = ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;
    return ColoredBox(
      color: NouriColors.paper,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: NouriSpace.x16,
            children: [
              Text('Nouri', style: NouriText.display),
              if (!failed)
                const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2, color: NouriColors.olive),
                ),
              Semantics(
                liveRegion: true,
                child: Text(
                  dataLoadingText(failed: failed, romanian: romanian),
                  textAlign: TextAlign.center,
                  style: NouriText.body.copyWith(color: NouriColors.textSecondary),
                ),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// The words of [DataLoadingFailure]'s buttons, in English or Romanian.
({String retry, String export, String delete}) dataFailureActions({bool romanian = false}) => romanian
    ? (retry: 'Încearcă din nou', export: 'Exportă datele mele', delete: 'Șterge toate datele mele')
    : (retry: 'Try again', export: 'Export my data', delete: 'Delete all my data on this phone');

/// A data file could not be read: the sentence, "Try again" (reads the
/// files again), and Me's Export and Delete sheets, which work on the
/// person's stored records only. Its own navigator holds the sheets, since
/// the app's router is not shown; so the system back (Android) reaches this
/// navigator first and closes an open sheet instead of leaving the app
/// (review finding 4). With no sheet open, back leaves the app as on any
/// first screen.
class DataLoadingFailure extends ConsumerStatefulWidget {
  const DataLoadingFailure({super.key});

  @override
  ConsumerState<DataLoadingFailure> createState() => _DataLoadingFailureState();
}

class _DataLoadingFailureState extends ConsumerState<DataLoadingFailure> with WidgetsBindingObserver {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // The router's back button dispatcher only listens while the router is
  // shown, and it is not here, so nothing else would take the back.
  @override
  Future<bool> didPopRoute() async {
    final navigator = _navigator.currentState;
    if (navigator == null || !navigator.canPop()) return false;
    await navigator.maybePop();
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final romanian = ref.watch(settingsProvider.select((s) => s.language)) == Language.romanian;
    final words = dataFailureActions(romanian: romanian);
    return Stack(
      children: [
        Navigator(
          key: _navigator,
          pages: [
            MaterialPage<void>(
              child: Material(
                type: MaterialType.transparency,
                child: Builder(
                  builder: (context) => DataLoadingScreen(
                    failed: true,
                    actions: [
                      NouriButton(label: words.retry, onPressed: () => ref.invalidate(publicDataProvider)),
                      NouriButton(
                        label: words.export,
                        variant: NouriButtonVariant.secondary,
                        onPressed: () => showNouriSheet(context, const ExportSheet()),
                      ),
                      NouriButton(
                        label: words.delete,
                        variant: NouriButtonVariant.secondary,
                        onPressed: () => showNouriSheet(context, const DeleteSheet()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          onDidRemovePage: (_) {},
        ),
        const ToastLayer(),
      ],
    );
  }
}

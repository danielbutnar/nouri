import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../router.dart';
import 'today_log_state.dart';
import 'widgets/viewfinder.dart';

/// Photo of your meal: a viewfinder with the plate in frame and a shutter
/// (mockup A, Camera). The demo "photo" is the ciorbă illustration.
///
/// Behaviour evidence: propose, confirm, learn (0011 #6); a photo as a first
/// draft the person corrects (research/behaviour/02 S4: accuracy B− with
/// customised prompts, adherence C); rung 4 of the capture ladder, free
/// capture with one confirmation (02 S2, C). Recognition itself is not
/// built: the photo and the guess are labelled examples.
class CameraScreen extends ConsumerWidget {
  const CameraScreen({super.key});

  /// Space the shutter row keeps below the viewfinder on short screens.
  static const _shutterRow = 140.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = NouriInsets.top(context);
    final bottom = NouriInsets.bottom(context);
    return Scaffold(
      backgroundColor: NouriColors.camera,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: top),
          SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x12),
              child: Row(
                spacing: NouriSpace.x8,
                children: [
                  NouriIconButton(
                    icon: NouriIcons.close,
                    semanticLabel: 'Close camera',
                    color: NouriColors.onPicture,
                    onPressed: () => context.canPop() ? context.pop() : context.go(Routes.today),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 52),
                      child: Text(
                        'Photo of your meal',
                        textAlign: TextAlign.center,
                        style: NouriText.bodyStrong.copyWith(color: NouriColors.onPicture),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final height = (constraints.maxHeight - NouriSpace.x8 - bottom - _shutterRow).clamp(0.0, 520.0);
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x8, NouriSpace.gutter, 0),
                      child: SizedBox(height: height, child: const Viewfinder()),
                    ),
                    Expanded(
                      child: Center(
                        child: Shutter(
                          onTap: () {
                            ref.read(photoLogProvider.notifier).reset();
                            context.push(Routes.guess);
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: bottom),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

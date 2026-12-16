import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// The on/off switch: 51 x 31 track, olive when on, 27 px white knob.
///
/// Usually the whole settings row is the button; then leave [onChanged] null
/// and give the row the semantics. With [onChanged] the switch is its own
/// 44 px tall toggle labelled [semanticLabel].
class NouriSwitch extends StatelessWidget {
  const NouriSwitch({super.key, required this.value, this.onChanged, this.semanticLabel});

  final bool value;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final track = AnimatedContainer(
      duration: NouriDurations.short,
      width: 51,
      height: 31,
      decoration: BoxDecoration(
        color: value ? NouriColors.olive : NouriColors.switchOff,
        borderRadius: BorderRadius.circular(16),
      ),
      child: AnimatedAlign(
        duration: NouriDurations.short,
        curve: Curves.easeOut,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.all(2),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: NouriColors.white,
              shape: BoxShape.circle,
              boxShadow: NouriShadows.knob,
            ),
            child: const SizedBox.square(dimension: 27),
          ),
        ),
      ),
    );
    final onChanged = this.onChanged;
    if (onChanged == null) return ExcludeSemantics(child: track);
    return Semantics(
      toggled: value,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: SizedBox(height: NouriSize.touch, child: Center(widthFactor: 1, child: track)),
      ),
    );
  }
}

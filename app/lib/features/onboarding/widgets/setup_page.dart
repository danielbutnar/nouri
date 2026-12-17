// The frame of every setup step (design A): back button and progress at the
// top, an eyebrow, a Newsreader question, what it is for ("Why Nouri asks",
// 0002: every screen says why it asks), the answers, and one paprika
// action at the bottom with "Skip" beside it where skipping is allowed.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design/design.dart';
import '../setup_flow.dart';
import '../setup_restore.dart';

/// One setup step as a full page.
class SetupPage extends ConsumerWidget {
  const SetupPage({
    super.key,
    required this.step,
    required this.editing,
    required this.title,
    this.why,
    required this.children,
    required this.onContinue,
    this.lead,
    this.continueLabel,
    this.onSkip,
    this.eyebrow,
    this.fullWidth,
    this.actions,
  });

  /// Buttons that replace Continue and Skip at the bottom (the Start and Account steps, S5.2), one under another;
  /// an empty list shows no bottom bar.
  final List<Widget>? actions;

  final SetupStep step;

  /// Opened from Me to change one answer: "Save" instead of "Continue", no
  /// progress, back returns to Me.
  final bool editing;
  final String title;

  /// A sentence under the title.
  final String? lead;

  /// Why Nouri asks: what the answer changes.
  final String? why;
  final List<Widget> children;

  /// Null while the answer is not complete enough to go on.
  final VoidCallback? onContinue;
  final String? continueLabel;

  /// Moves on without an answer; null where the step cannot be skipped.
  final VoidCallback? onSkip;
  final String? eyebrow;

  /// Content that brings its own 20 px side margins (the food picker),
  /// after [children].
  final Widget? fullWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final steps = ref.watch(setupStepsProvider);
    final index = steps.indexOf(step);
    final canGoBack = editing || previousStep(steps, step) != null;
    final skip = editing ? null : onSkip;
    final restore = editing ? null : ref.watch(setupRestoreProvider);
    // After a restore at Start (S5.2): Consent says its switches came from the account; a step asked because its kind
    // does not sync says why it is asked again.
    final restoreNote = restore == null || !restore.restored
        ? null
        : (step == SetupStep.consent
              ? consentFromAccountNote
              : (restore.setupFromAccount && restore.notSynced.contains(stepKind(step)) ? askedAgainNote : null));
    return Scaffold(
      backgroundColor: NouriColors.paper,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: NouriInsets.top(context)),
          SizedBox(
            height: 56,
            child: Padding(
              padding: const EdgeInsets.only(left: NouriSpace.x8, right: NouriSpace.gutter),
              child: Row(
                children: [
                  if (canGoBack)
                    NouriIconButton(
                      icon: NouriIcons.back,
                      semanticLabel: 'Back',
                      onPressed: () => goBack(context, ref, step, editing: editing),
                    )
                  else
                    const SizedBox(width: NouriSize.touch),
                  const Spacer(),
                  if (!editing && index >= 0)
                    Text(
                      '${index + 1} of ${steps.length}',
                      style: NouriText.caption.copyWith(color: NouriColors.textMuted),
                    ),
                ],
              ),
            ),
          ),
          if (!editing && index >= 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
              child: _Progress(value: (index + 1) / steps.length),
            ),
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(top: NouriSpace.x24, bottom: NouriSpace.x24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.gutter),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Semantics(
                          header: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: NouriSpace.x8,
                            children: [
                              Eyebrow(eyebrow ?? (editing ? 'Your answers' : 'Setting up Nouri')),
                              Text(title, style: NouriText.display),
                            ],
                          ),
                        ),
                        if (lead case final text?) ...[
                          const SizedBox(height: NouriSpace.x8),
                          Text(text, style: NouriText.body.copyWith(color: NouriColors.textSecondary)),
                        ],
                        if (restoreNote case final text?) ...[
                          const SizedBox(height: NouriSpace.x12),
                          NouriNote(text: text),
                        ],
                        const SizedBox(height: NouriSpace.x24),
                        ...children,
                      ],
                    ),
                  ),
                  ?fullWidth,
                  if (why case final text?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(NouriSpace.gutter, NouriSpace.x24, NouriSpace.gutter, 0),
                      child: WhyNote(text),
                    ),
                ],
              ),
            ),
          ),
          if (actions case final buttons?)
            if (buttons.isNotEmpty)
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: NouriColors.paper,
                  border: Border(top: BorderSide(color: NouriColors.lineRule)),
                ),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    NouriSpace.gutter,
                    NouriSpace.x12,
                    NouriSpace.gutter,
                    NouriInsets.bottom(context),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: NouriSpace.x12,
                    children: buttons,
                  ),
                ),
              )
            else
              SizedBox(height: NouriInsets.bottom(context))
          else
            DecoratedBox(
              decoration: const BoxDecoration(
                color: NouriColors.paper,
                border: Border(top: BorderSide(color: NouriColors.lineRule)),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  NouriSpace.gutter,
                  NouriSpace.x12,
                  NouriSpace.gutter,
                  NouriInsets.bottom(context),
                ),
                child: Row(
                  spacing: NouriSpace.x12,
                  children: [
                    if (skip != null)
                      Expanded(
                        child: NouriButton(
                          label: 'Skip',
                          variant: NouriButtonVariant.secondary,
                          expand: true,
                          onPressed: skip,
                        ),
                      ),
                    Expanded(
                      flex: skip == null ? 1 : 2,
                      child: NouriButton(
                        label: continueLabel ?? (editing ? 'Save' : 'Continue'),
                        expand: true,
                        onPressed: onContinue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Setup progress',
    value: '${(value * 100).round()}%',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(2),
      child: SizedBox(
        height: 4,
        child: Stack(
          children: [
            const Positioned.fill(child: ColoredBox(color: NouriColors.lineRule)),
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value.clamp(0, 1),
                heightFactor: 1,
                child: const ColoredBox(color: NouriColors.olive),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// "Why Nouri asks": the reason for a question, in a quiet note.
class WhyNote extends StatelessWidget {
  const WhyNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => NouriNote(
    text: 'Why Nouri asks: $text',
    leading: const NouriIcon(NouriIcons.info, size: 18, strokeWidth: 1.8, color: NouriColors.textNote),
  );
}

/// One option of a single-choice list.
typedef Option<T> = ({T value, String label, String? detail});

/// A card of options; the chosen one is ticked. Each row is a 56 px button.
class OptionList<T> extends StatelessWidget {
  const OptionList({super.key, required this.options, required this.selected, required this.onChanged});

  final List<Option<T>> options;
  final T? selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => NouriCard(
    padding: const EdgeInsets.symmetric(horizontal: NouriSpace.x16),
    child: Column(
      children: [
        for (final (i, option) in options.indexed) ...[
          if (i > 0) const CardDivider(),
          OptionRow(
            label: option.label,
            detail: option.detail,
            selected: option.value == selected,
            onTap: () => onChanged(option.value),
          ),
        ],
      ],
    ),
  );
}

/// A row with a label, an optional detail and a tick when selected.
class OptionRow extends StatelessWidget {
  const OptionRow({super.key, required this.label, required this.selected, required this.onTap, this.detail});

  final String label;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => NouriTap(
    onTap: onTap,
    selected: selected,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56, minWidth: double.infinity),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: NouriSpace.x12),
        child: Row(
          spacing: NouriSpace.x12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: NouriSpace.x2,
                children: [
                  Text(label, style: NouriText.bodyStrong.inButton),
                  if (detail case final text?)
                    Text(text, style: NouriText.caption.inButton.copyWith(color: NouriColors.textMuted)),
                ],
              ),
            ),
            _Tick(on: selected),
          ],
        ),
      ),
    ),
  );
}

class _Tick extends StatelessWidget {
  const _Tick({required this.on});

  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: on ? NouriColors.olive : Colors.transparent,
      border: Border.all(color: on ? NouriColors.olive : NouriColors.outlineDraft, width: 1.5),
    ),
    child: on ? const NouriIcon(NouriIcons.check, size: 16, strokeWidth: 2.4, color: NouriColors.surface) : null,
  );
}

/// Several choices as tick chips.
class ChipChoices<T> extends StatelessWidget {
  const ChipChoices({super.key, required this.options, required this.selected, required this.onToggle});

  final List<(T, String)> options;
  final Set<T> selected;
  final ValueChanged<T> onToggle;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: NouriSpace.x8,
    runSpacing: NouriSpace.x8,
    children: [
      for (final (value, label) in options)
        NouriCheckChip(label: label, checked: selected.contains(value), onTap: () => onToggle(value)),
    ],
  );
}

/// A labelled text field in Nouri's input style.
class SetupField extends StatelessWidget {
  const SetupField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.suffix,
    this.onSubmitted,
    this.error,
    this.width,
    this.obscureText = false,
    this.autofillHints,
  });

  final String label;
  final TextEditingController controller;

  /// Hides what is typed (passwords).
  final bool obscureText;
  final Iterable<String>? autofillHints;
  final String? hint;
  final TextInputType? keyboardType;

  /// A unit after the text ("cm").
  final String? suffix;
  final ValueChanged<String>? onSubmitted;

  /// Shown under the field in paprika text.
  final String? error;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(NouriRadius.small),
      borderSide: BorderSide(color: error == null ? NouriColors.outline : NouriColors.paprikaText),
    );
    final field = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: NouriSpace.x6,
      children: [
        // The field itself carries the label (review round 1: screen readers announced the hint, or nothing for a
        // password); the visible label is not read twice.
        ExcludeSemantics(child: Text(label, style: NouriText.label)),
        SizedBox(
          height: NouriSize.touch + 4,
          child: Semantics(
            label: label,
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              obscureText: obscureText,
              autocorrect: !obscureText,
              enableSuggestions: !obscureText,
              autofillHints: autofillHints,
              style: NouriText.body,
              cursorColor: NouriColors.ink,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                filled: true,
                fillColor: NouriColors.surface,
                isCollapsed: true,
                hintText: hint,
                hintStyle: NouriText.body.copyWith(color: NouriColors.textMuted),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                suffixText: suffix,
                suffixStyle: NouriText.body.copyWith(color: NouriColors.textMuted),
                border: border,
                enabledBorder: border,
                focusedBorder: border.copyWith(borderSide: const BorderSide(color: NouriColors.ink)),
              ),
            ),
          ),
        ),
        if (error case final text?) Text(text, style: NouriText.caption.copyWith(color: NouriColors.paprikaText)),
      ],
    );
    return width == null ? field : SizedBox(width: width, child: field);
  }
}

/// A small heading inside a step ("Fasting").
class StepLabel extends StatelessWidget {
  const StepLabel(this.text, {super.key, this.top = NouriSpace.x24});

  final String text;
  final double top;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(top: top, bottom: NouriSpace.x8),
    child: Text(text, style: NouriText.title),
  );
}

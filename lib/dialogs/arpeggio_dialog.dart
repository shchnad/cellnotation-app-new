import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../enums/hand.dart';
import '../utils/app_style.dart';

/// The choices of the "Set Arpeggio" dialog.
enum ArpeggioChoice {
  left('Left Hand', {Hand.left}),
  right('Right Hand', {Hand.right}),
  both('Both Hands', {Hand.left, Hand.right});

  final String label;
  final Set<Hand> hands;
  const ArpeggioChoice(this.label, this.hands);
}

/// "Set Arpeggio" for the chord at [tick], in the app's common design
/// (see app_style.dart): three choice pills (left hand, right hand,
/// both hands — the current one blue), with Delete (light red) and
/// Close at the bottom. In edit mode a wavy line is drawn at the start
/// of the beat; in playback mode the chord's notes are played one
/// after another (lowest first) with equal durations.
void arpeggioDialog({
  required BuildContext context,
  required CompositionController controller,
  required int tick,
}) {
  final hands = controller.arpeggioAt(tick)?.hands ?? const <Hand>{};
  final ArpeggioChoice? current =
  hands.contains(Hand.left) && hands.contains(Hand.right)
      ? ArpeggioChoice.both
      : hands.contains(Hand.left)
      ? ArpeggioChoice.left
      : hands.contains(Hand.right)
      ? ArpeggioChoice.right
      : null;

  void apply(BuildContext dialogContext, Set<Hand> newHands) {
    final error = controller.setArpeggio(tick, newHands);
    Navigator.pop(dialogContext);
    if (error != null && context.mounted) {
      showAppMessage(context, error);
    }
  }

  // One choice pill (the current choice blue).
  Widget choiceButton(BuildContext dialogContext, ArpeggioChoice choice) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: AppChoice(
        choice.label,
        selected: choice == current,
        onTap: () => apply(dialogContext, choice.hands),
      ),
    );
  }

  showDialog(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: 'Set Arpeggio',
      width: 340,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Left hand and right hand side by side…
          Row(
            children: [
              Expanded(
                child: choiceButton(dialogContext, ArpeggioChoice.left),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: choiceButton(dialogContext, ArpeggioChoice.right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // …and both hands on its own row underneath.
          choiceButton(dialogContext, ArpeggioChoice.both),
        ],
      ),
      actions: [
        // Greyed out when this chord has no arpeggio.
        AppButton(
          'Delete',
          kind: AppButtonKind.danger,
          onPressed: current == null
              ? null
              : () => apply(dialogContext, const <Hand>{}),
        ),
        AppButton(
          'Close',
          kind: AppButtonKind.secondary,
          onPressed: () => Navigator.pop(dialogContext),
        ),
      ],
    ),
  );
}
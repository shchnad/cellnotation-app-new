import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';
import 'measure_range_dialog.dart';

/// Which marks the "Clean" button of a dialog removes.
enum CleanMarks { pedal, dynamics, dynamicChanges }

/// Asks for a range of measures (all measures by default) and removes
/// the [kind] marks in it: the pedal, the dynamics (pp, p, mf, f …) or
/// the dynamic changes (crescendo / diminuendo).
void cleanMarksRangeDialog({
  required BuildContext context,
  required CompositionController controller,
  required CleanMarks kind,
}) {
  final String title;
  switch (kind) {
    case CleanMarks.pedal:
      title = 'Clean Pedal';
      break;
    case CleanMarks.dynamics:
      title = 'Clean Dynamics';
      break;
    case CleanMarks.dynamicChanges:
      title = 'Clean Dynamic Changes';
      break;
  }
  measureRangeDialog(
    context: context,
    controller: controller,
    title: title,
    actionLabel: 'Clean',
    actionColor: Colors.red,
    onConfirm: (from, to) {
      switch (kind) {
        case CleanMarks.pedal:
          controller.cleanPedalInMeasureRange(from, to);
          break;
        case CleanMarks.dynamics:
          controller.cleanDynamicsInMeasureRange(from, to);
          break;
        case CleanMarks.dynamicChanges:
          controller.cleanDynamicChangesInMeasureRange(from, to);
          break;
      }
    },
  );
}

/// The "Clean" button for the action row of the Set Pedal, Set Dynamic
/// and Select Dynamic Change dialogs: closes that dialog and opens
/// [cleanMarksRangeDialog]. [context] is the context the dialog was
/// opened with (it stays valid after the dialog closes).
///
/// In the app's common design (see app_style.dart): a light red pill,
/// like Delete — it removes marks.
Widget cleanMarksButton({
  required BuildContext context,
  required CompositionController controller,
  required CleanMarks kind,
}) {
  return AppButton(
    'Clean',
    kind: AppButtonKind.danger,
    onPressed: () {
      Navigator.pop(context);
      cleanMarksRangeDialog(
        context: context,
        controller: controller,
        kind: kind,
      );
    },
  );
}
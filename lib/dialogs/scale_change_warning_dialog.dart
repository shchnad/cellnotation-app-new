import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';

/// Shown right before saving if any measure's scale has been
/// raised/lowered away from its original. Since raiseAllScales/
/// lowerAllScales always move every measure by the same amount in the
/// same direction, all drifted measures share the same delta — so this
/// just reports one summary figure instead of listing each measure.
/// Returns:
///  - `true`  → user chose to KEEP the changes (they become the new
///              baseline before saving)
///  - `false` → user chose to REVERT every drifted measure back to its
///              original scale before saving
///  - `null`  → user cancelled the save entirely
///
/// In the app's common design (see app_style.dart): an arrow icon
/// showing the direction, the question, and Cancel (outlined), Revert
/// and Save (light red), Keep and Save (blue).
Future<bool?> scaleChangeWarningDialog({
  required BuildContext context,
  required CompositionController controller,
  required List<int> driftMeasureIndices,
}) {
  // All drifted measures should carry the same delta (see the doc
  // above) — the first one is representative.
  final delta = driftMeasureIndices.isEmpty
      ? 0
      : controller.semitoneDeltaForMeasure(driftMeasureIndices.first);
  final direction = delta > 0 ? 'up' : 'down';
  final amount = delta.abs();
  final unit = amount == 1 ? 'semitone' : 'semitones';

  return showDialog<bool?>(
    context: context,
    builder: (_) {
      return AppDialog(
        title: 'Scale Changed',
        width: 540,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              delta > 0 ? Icons.arrow_upward : Icons.arrow_downward,
              size: 52,
              color: AppStyle.primary,
            ),
            const SizedBox(height: 10),
            Text(
              'The initial scale was changed by $amount $unit $direction. '
                  'Keep the change, or revert back to the original scale '
                  'before saving?',
              textAlign: TextAlign.center,
              style: AppStyle.body,
            ),
          ],
        ),
        actions: [
          AppButton(
            'Cancel',
            kind: AppButtonKind.secondary,
            onPressed: () => Navigator.pop(context, null),
          ),
          AppButton(
            'Revert and Save',
            kind: AppButtonKind.danger,
            onPressed: () => Navigator.pop(context, false),
          ),
          AppButton(
            'Keep and Save',
            kind: AppButtonKind.primary,
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      );
    },
  );
}
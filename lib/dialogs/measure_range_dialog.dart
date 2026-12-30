import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';

/// Generic "from measure / to measure" range picker — used for
/// Duplicate Range, Delete Range, Clean Range and many more. [title] and
/// [actionLabel] customize the dialog's wording, and [onConfirm] is
/// called with 0-based (fromIndex, toIndex) once a valid range is
/// entered. The range starts as the whole composition.
///
/// In the app's common design (see app_style.dart): two rounded number
/// fields with their labels above, Cancel (outlined) and the action
/// button. [actionColor] chooses the action button's look: a red colour
/// (a destructive action — Delete, Clean…) gives a light red button,
/// any other colour the blue main button.
void measureRangeDialog({
  required BuildContext context,
  required CompositionController controller,
  required String title,
  required String actionLabel,
  required Color actionColor,
  required void Function(int fromIndex, int toIndex) onConfirm,
}) {
  final totalMeasures = controller.measures.length;
  if (totalMeasures == 0) return;

  final fromController = TextEditingController(text: '1');
  final toController = TextEditingController(text: '$totalMeasures');

  // Red (much more red than green and blue) = destructive.
  final isDestructive = actionColor.r > 0.6 &&
      actionColor.g < 0.45 &&
      actionColor.b < 0.45;

  showDialog(
    context: context,
    builder: (dialogContext) {
      void confirm() {
        final from = int.tryParse(fromController.text);
        final to = int.tryParse(toController.text);
        final valid = from != null &&
            to != null &&
            from >= 1 &&
            from <= totalMeasures &&
            to >= 1 &&
            to <= totalMeasures;

        if (!valid) {
          showAppMessage(
            dialogContext,
            'Enter measure numbers between 1 and $totalMeasures',
          );
          return;
        }

        // Shown/entered as 1-based; callers work in 0-based indices
        // and tolerate from/to being given in either order.
        onConfirm(from! - 1, to! - 1);
        Navigator.pop(dialogContext);
      }

      return AppDialog(
        title: title,
        width: 420,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Composition has in total $totalMeasures '
                  'measure${totalMeasures == 1 ? '' : 's'}.',
              textAlign: TextAlign.center,
              style: AppStyle.small,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppField(
                    label: 'From Measure',
                    controller: fromController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: AppField(
                    label: 'To Measure',
                    controller: toController,
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          AppButton(
            'Cancel',
            kind: AppButtonKind.secondary,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          AppButton(
            actionLabel,
            kind: isDestructive ? AppButtonKind.danger : AppButtonKind.primary,
            onPressed: confirm,
          ),
        ],
      );
    },
  );
}
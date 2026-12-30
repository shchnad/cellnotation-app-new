import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';

/// Asks for a "from measure" / "to measure" range (1-based, as shown
/// to the person) and duplicates that whole inclusive range as one
/// new contiguous block — see CompositionController.duplicateMeasureRange.
///
/// In the app's common design (see app_style.dart): two rounded number
/// fields side by side, Cancel (outlined) and Duplicate (blue).
void duplicateMeasuresDialog(
    BuildContext context,
    CompositionController controller,
    ) {
  final totalMeasures = controller.measures.length;
  if (totalMeasures == 0) return;

  final fromController = TextEditingController(text: '1');
  final toController = TextEditingController(text: '$totalMeasures');

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AppDialog(
        title: 'Duplicate Measures',
        width: 400,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'This composition has $totalMeasures '
                  'measure${totalMeasures == 1 ? '' : 's'}.',
              textAlign: TextAlign.center,
              style: AppStyle.small,
            ),
            const SizedBox(height: 16),
            Row(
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
            'Duplicate',
            kind: AppButtonKind.primary,
            onPressed: () {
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

              // Shown/entered as 1-based; the controller works in
              // 0-based indices and tolerates from/to being given in
              // either order.
              controller.duplicateMeasureRange(from! - 1, to! - 1);
              Navigator.pop(dialogContext);
            },
          ),
        ],
      );
    },
  );
}
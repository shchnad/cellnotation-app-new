import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';
import '../utils/scale_resolver.dart';
import 'measure_range_dialog.dart';
import 'scale_dialog.dart';

/// "Set Scale": for this measure, or for a range of measures (From/To,
/// then the scale) — like "Change Subdivision".
///
/// In the app's common design (see app_style.dart): two big pill
/// buttons with icons, Close (outlined) at the bottom.
void setScaleDialog({
  required BuildContext context,
  required CompositionController controller,
  required int measureIndex,
}) {
  void chooseScale(int from, int to) {
    scaleDialog(
      context: context,
      controller: controller,
      currentScale: ScaleResolver.normalizeScaleName(
        controller.measures[from].scaleName,
      ),
      onSelected: (scale) =>
          controller.updateMeasureScaleRange(from, to, scale),
    );
  }

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AppDialog(
        title: 'Set Scale',
        width: 340,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              'This measure',
              icon: Icons.looks_one_outlined,
              onPressed: () {
                Navigator.pop(dialogContext);
                chooseScale(measureIndex, measureIndex);
              },
            ),
            const SizedBox(height: 10),
            AppButton(
              'Measure range',
              icon: Icons.view_column_outlined,
              onPressed: () {
                Navigator.pop(dialogContext);
                measureRangeDialog(
                  context: context,
                  controller: controller,
                  title: 'Set Scale',
                  actionLabel: 'Next',
                  actionColor: AppStyle.primary,
                  // The range picker closes itself right AFTER this
                  // call — so the scale list opens once it has closed
                  // (otherwise it would be closed with it).
                  onConfirm: (from, to) => Future.delayed(
                    Duration.zero,
                        () {
                      if (context.mounted) chooseScale(from, to);
                    },
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          AppButton(
            'Close',
            kind: AppButtonKind.secondary,
            onPressed: () => Navigator.pop(dialogContext),
          ),
        ],
      );
    },
  );
}
import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';
import 'measure_range_dialog.dart';

/// "Change to Triplet": splits a beat into 2–13 equal columns
/// (triplet = 3, quintuplet = 5…), for this beat only, for all beats of
/// this measure, or for all beats of a range of measures — or reverses
/// the split (one column again) for the same three choices. See
/// CompositionController.setBeatDivision.
///
/// In the app's common design (see app_style.dart): the numbers are
/// choice pills (the chosen one blue), "Apply to" are grey pill
/// buttons, "Reverse the split" light red ones, Close at the bottom.
void beatSplitDialog({
  required BuildContext context,
  required CompositionController controller,
  required int measureIndex,
  required int beatIndex,
}) {
  final current = controller.measures[measureIndex].beatDivisions[beatIndex];
  int columns = current ?? 3;

  void report(List<String> warnings) {
    if (warnings.isEmpty) return;
    showAppMessage(context, warnings.join('\n'), seconds: 3);
  }

  Widget heading(String text) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 8),
    child: Text(text, style: AppStyle.bodyBold),
  );

  Widget action(
      String label,
      IconData icon,
      AppButtonKind kind,
      VoidCallback onPressed,
      ) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: AppButton(
          label,
          icon: icon,
          kind: kind,
          onPressed: onPressed,
        ),
      );

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setState) {
          return AppDialog(
            title: 'Split beat into columns',
            width: 400,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading('Number of columns'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (int n = 2; n <= 13; n++)
                      AppChoice(
                        '$n',
                        width: 64,
                        selected: n == columns,
                        onTap: () => setState(() => columns = n),
                      ),
                  ],
                ),
                const Divider(height: 32),
                heading('Apply to'),
                action(
                  'This beat',
                  Icons.looks_one_outlined,
                  AppButtonKind.plain,
                      () {
                    Navigator.pop(dialogContext);
                    final w = controller.setBeatDivision(
                        measureIndex, beatIndex, columns);
                    report([if (w != null) w]);
                  },
                ),
                action(
                  'All beats of this measure',
                  Icons.view_week_outlined,
                  AppButtonKind.plain,
                      () {
                    Navigator.pop(dialogContext);
                    report(controller.setBeatDivisionForMeasureRange(
                        measureIndex, measureIndex, columns));
                  },
                ),
                action(
                  'All beats of a measure range',
                  Icons.view_column_outlined,
                  AppButtonKind.plain,
                      () {
                    Navigator.pop(dialogContext);
                    final n = columns;
                    measureRangeDialog(
                      context: context,
                      controller: controller,
                      title: 'Change to Triplet ($n)',
                      actionLabel: 'Apply',
                      actionColor: AppStyle.primary,
                      onConfirm: (from, to) => report(controller
                          .setBeatDivisionForMeasureRange(from, to, n)),
                    );
                  },
                ),
                // REVERSE THE SPLIT — the beats become one column again
                // (notes stay where they are).
                const Divider(height: 32),
                heading('Reverse the split (one column)'),
                action(
                  'This beat',
                  Icons.looks_one_outlined,
                  AppButtonKind.danger,
                      () {
                    Navigator.pop(dialogContext);
                    controller.setBeatDivision(measureIndex, beatIndex, 1);
                  },
                ),
                action(
                  'All beats of this measure',
                  Icons.view_week_outlined,
                  AppButtonKind.danger,
                      () {
                    Navigator.pop(dialogContext);
                    controller.setBeatDivisionForMeasureRange(
                        measureIndex, measureIndex, 1);
                  },
                ),
                action(
                  'All beats of a measure range',
                  Icons.view_column_outlined,
                  AppButtonKind.danger,
                      () {
                    Navigator.pop(dialogContext);
                    measureRangeDialog(
                      context: context,
                      controller: controller,
                      title: 'Reverse the split',
                      actionLabel: 'Reverse',
                      actionColor: Colors.red,
                      onConfirm: (from, to) => controller
                          .setBeatDivisionForMeasureRange(from, to, 1),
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
    },
  );
}
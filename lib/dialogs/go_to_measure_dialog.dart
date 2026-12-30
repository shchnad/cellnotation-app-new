import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';

/// A single "go to measure" number picker — used by the toolbar's
/// "Go to Measure" button (right under Scroll to Start) to let the
/// person jump the grid straight to any measure by number, rather
/// than scrolling there by hand. [onConfirm] is called with the
/// 0-based measure index (grid position) once a valid measure number
/// is entered.
///
/// The number typed is the measure number as shown on the grid (see
/// CompositionController.measureNumbers): in playback mode the
/// temporary reprise copies show the numbers of the measures they copy.
/// When that number occurs more than once (1st time, 2nd time…),
/// choice pills let the person pick which time through to go to.
///
/// In the app's common design (see app_style.dart): a rounded number
/// field, Cancel (outlined) and Go (blue).
void goToMeasureDialog({
  required BuildContext context,
  required CompositionController controller,
  required void Function(int measureIndex) onConfirm,
}) {
  final totalMeasures = controller.measures.length;
  if (totalMeasures == 0) return;

  final numbers = controller.measureNumbers();
  final highest = numbers.reduce((a, b) => a > b ? a : b);
  final hasRepeats = highest != totalMeasures;

  final measureController = TextEditingController();
  int timeThrough = 0; // which occurrence of the number (0 = 1st time)

  /// Grid positions showing [number], in order.
  List<int> occurrences(int? number) => [
    for (int i = 0; i < numbers.length; i++)
      if (numbers[i] == number) i
  ];

  String ordinal(int n) {
    const names = ['1st', '2nd', '3rd'];
    return n < names.length ? names[n] : '${n + 1}th';
  }

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final found = occurrences(int.tryParse(measureController.text));
          if (timeThrough >= found.length) timeThrough = 0;

          void go() {
            if (found.isEmpty) {
              showAppMessage(
                dialogContext,
                'Enter a measure number between 1 and $highest',
              );
              return;
            }
            // The caller works in 0-based grid positions, same
            // convention as measureRangeDialog.
            onConfirm(found[timeThrough]);
            Navigator.pop(dialogContext);
          }

          // A narrow dialog: the text wraps instead of stretching it
          // across the screen.
          return AppDialog(
            title: 'Go to Measure',
            width: 380,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  hasRepeats
                      ? 'Measures are numbered 1–$highest '
                      '($totalMeasures with the repeats played out — '
                      'the repeated ones have green numbers).'
                      : 'Composition has in total $totalMeasures '
                      'measure${totalMeasures == 1 ? '' : 's'}.',
                  textAlign: TextAlign.center,
                  style: AppStyle.small,
                ),
                const SizedBox(height: 16),
                AppField(
                  label: 'Measure Number',
                  controller: measureController,
                  keyboardType: TextInputType.number,
                  autofocus: true,
                  onChanged: (_) => setState(() => timeThrough = 0),
                ),
                // The number is played more than once: which time?
                if (found.length > 1) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (int k = 0; k < found.length; k++)
                        AppChoice(
                          '${ordinal(k)} time',
                          selected: k == timeThrough,
                          onTap: () => setState(() => timeThrough = k),
                        ),
                    ],
                  ),
                ],
              ],
            ),
            actions: [
              AppButton(
                'Cancel',
                kind: AppButtonKind.secondary,
                onPressed: () => Navigator.pop(dialogContext),
              ),
              AppButton(
                'Go',
                kind: AppButtonKind.primary,
                onPressed: go,
              ),
            ],
          );
        },
      );
    },
  );
}
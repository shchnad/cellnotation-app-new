import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';
import '../utils/scale_resolver.dart';

/// "Composition scale map": an info pop-up, opened by tapping the
/// scale (pitch) column next to the grid, listing in order every scale
/// the composition uses, with its degrees as the grid shows them
/// (e.g. "1 2 3 4+ 5 6 7") and the measures it covers.
///
/// Consecutive measures with the same scale form one entry; a scale
/// that comes back later gets a new entry, so the list reads like the
/// piece from start to end. The scale is the one actually shown on the
/// grid, i.e. after raising or lowering (pitchOffsetSemitones), the
/// same as getPitchNameForRow. The entry holding the current measure
/// is blue ([currentMeasureIndex] when given — the measure on screen —
/// otherwise the last tapped measure). Tapping an entry closes the
/// pop-up and calls [onGoToMeasure] with the entry's first measure
/// (0-based).
///
/// In the app's common design (see app_style.dart): each scale is a
/// rounded grey card with its number in a blue circle; the current one
/// is a blue card with white text.
void scaleMapDialog({
  required BuildContext context,
  required CompositionController controller,
  ValueChanged<int>? onGoToMeasure,
  int? currentMeasureIndex,
}) {
  final measures = controller.measures;
  if (measures.isEmpty) return;

  // Build the runs of equal scale.
  final entries = <({String scale, int from, int to})>[];
  for (int i = 0; i < measures.length; i++) {
    final m = measures[i];
    final scale = ScaleResolver.transposeScale(
      m.scaleName,
      m.pitchOffsetSemitones,
    );
    if (entries.isNotEmpty && entries.last.scale == scale) {
      final last = entries.removeLast();
      entries.add((scale: last.scale, from: last.from, to: i));
    } else {
      entries.add((scale: scale, from: i, to: i));
    }
  }

  final current = (currentMeasureIndex ?? controller.selectedMeasureIndex)
      .clamp(0, measures.length - 1);

  showDialog(
    context: context,
    builder: (dialogContext) {
      final screen = MediaQuery.of(dialogContext).size;

      Widget entryTile(int index) {
        final e = entries[index];
        final degrees = ScaleResolver.getScale(e.scale);
        final isCurrent = current >= e.from && current <= e.to;
        final fg = isCurrent ? Colors.white : AppStyle.text;
        final range = e.from == e.to
            ? 'Measure ${e.from + 1}'
            : 'Measures ${e.from + 1}–${e.to + 1}';
        final count = e.to - e.from + 1;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Material(
            color: isCurrent ? AppStyle.primary : AppStyle.pill,
            borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
              onTap: onGoToMeasure == null
                  ? null
                  : () {
                Navigator.pop(dialogContext);
                onGoToMeasure(e.from);
              },
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    // The entry's number in a circle.
                    Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isCurrent ? Colors.white : AppStyle.primary,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${index + 1}',
                        style: AppStyle.bodyBold.copyWith(
                          color: isCurrent ? AppStyle.primary : Colors.white,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.scale,
                              style: AppStyle.bodyBold.copyWith(color: fg)),
                          Text(
                            degrees.isEmpty ? '?' : degrees.join('  '),
                            style: AppStyle.body.copyWith(
                              color: isCurrent ? Colors.white : AppStyle.primary,
                            ),
                          ),
                          Text(
                            '$range  ($count measure${count == 1 ? '' : 's'})',
                            style: AppStyle.small.copyWith(
                              color: isCurrent
                                  ? Colors.white70
                                  : AppStyle.textSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return AppDialog(
        title: 'Composition scale map',
        width: (screen.width * 0.8).clamp(280.0, 640.0),
        footnote: onGoToMeasure != null
            ? 'Tap a scale to go to its first measure.'
            : null,
        content: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: screen.height * 0.6),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < entries.length; i++) entryTile(i),
              ],
            ),
          ),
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
import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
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
/// is blue. Tapping an entry closes the pop-up and calls
/// [onGoToMeasure] with the entry's first measure (0-based).
void scaleMapDialog({
  required BuildContext context,
  required CompositionController controller,
  ValueChanged<int>? onGoToMeasure,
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

  final current = controller.selectedMeasureIndex.clamp(0, measures.length - 1);

  const headStyle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  showDialog(
    context: context,
    builder: (dialogContext) {
      final screen = MediaQuery.of(dialogContext).size;

      Widget entryTile(int index) {
        final e = entries[index];
        final degrees = ScaleResolver.getScale(e.scale);
        final isCurrent = current >= e.from && current <= e.to;
        final color = isCurrent ? Colors.blue : Colors.black;
        final range = e.from == e.to
            ? 'Measure ${e.from + 1}'
            : 'Measures ${e.from + 1}–${e.to + 1}';
        final count = e.to - e.from + 1;

        return InkWell(
          onTap: onGoToMeasure == null
              ? null
              : () {
            Navigator.pop(dialogContext);
            onGoToMeasure(e.from);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 40,
                  child: Text('${index + 1}.', style: headStyle),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.scale,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      Text(
                        degrees.isEmpty ? '?' : degrees.join('  '),
                        style: TextStyle(fontSize: 22, color: color),
                      ),
                      Text(
                        '$range  ($count measure${count == 1 ? '' : 's'})',
                        style: TextStyle(
                          fontSize: 20,
                          color: isCurrent ? Colors.blue : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Composition scale map',
          textAlign: TextAlign.center,
          style: headStyle,
        ),
        content: SizedBox(
          width: (screen.width * 0.8).clamp(280.0, 640.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: screen.height * 0.6),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: entries.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) => entryTile(i),
            ),
          ),
        ),
        actions: [
          if (onGoToMeasure != null)
            const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Text(
                'Tap a scale to go to its first measure.',
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Close', style: headStyle),
              ),
            ],
          ),
        ],
      );
    },
  );
}
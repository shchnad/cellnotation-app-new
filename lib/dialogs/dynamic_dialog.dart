import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../enums/musical_dynamic.dart';
import '../models/dynamic_event.dart';
import 'clean_marks_dialog.dart';

/// Set Dynamic: a grid of the dynamics (pp, p, mp, mf, f, ff …) for
/// the beat at [tick], with Delete (this beat's dynamic), Clean (the
/// dynamics of a range of measures, all by default) and Close — the
/// same shape as dynamicChangeDialog and pedalDialog.
void dynamicDialog(
    BuildContext context,
    CompositionController controller,
    int tick,
    ) {
  showDialog(
    context: context,
    builder: (_) {
      DynamicEvent? currentEvent;
      for (final event in controller.timeline.dynamicEvents) {
        if (event.tick == tick) {
          currentEvent = event;
          break;
        }
      }

      return AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,

        title: const Text(
          "Select Dynamic",
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),

        content: SizedBox(
          width: 320,
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            childAspectRatio: 2,
            children: MusicalDynamic.values.map((level) {
              final selected = currentEvent?.musical_dynamic == level;
              return ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade300,
                  minimumSize: const Size(0, 36),
                  padding: EdgeInsets.zero,
                ),
                onPressed: () {
                  controller.updateDynamicEvent(tick, level);
                  Navigator.pop(context);
                },
                child: SizedBox.expand(
                  child: Center(
                    child: Text(
                      level.abbreviation,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold,
                        color: selected ? Colors.blue : Colors.black,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: currentEvent == null
                    ? null
                    : () {
                  controller.deleteDynamicEvent(tick);
                  Navigator.pop(context);
                },
                child: const Text(
                  "Delete",
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              // Remove the dynamics from a range of measures (all by
              // default).
              cleanMarksButton(
                context: context,
                controller: controller,
                kind: CleanMarks.dynamics,
              ),

              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text(
                  "Close",
                  style: TextStyle(
                    fontSize: 22,
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    },
  );
}
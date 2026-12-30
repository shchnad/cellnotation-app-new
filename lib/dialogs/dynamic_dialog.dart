import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../enums/musical_dynamic.dart';
import '../models/dynamic_event.dart';
import '../utils/app_style.dart';
import 'clean_marks_dialog.dart';

/// Set Dynamic: the dynamics (pp, p, mp, mf, f, ff …) for the beat at
/// [tick], with Delete (this beat's dynamic), Clean (the dynamics of a
/// range of measures, all by default) and Close — the same shape as
/// dynamicChangeDialog and pedalDialog.
///
/// In the app's common design (see app_style.dart): the dynamics are
/// pills in three columns, written in italics as in printed music (the
/// current one blue); Delete and Clean are light red, Close outlined.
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

      Widget levelButton(MusicalDynamic level) {
        final selected = currentEvent?.musical_dynamic == level;
        return SizedBox(
          width: 104,
          height: 64,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: selected ? AppStyle.primary : AppStyle.pill,
              foregroundColor: selected ? Colors.white : AppStyle.text,
              elevation: 0,
              shape: const StadiumBorder(),
              padding: EdgeInsets.zero,
              textStyle: AppStyle.bodyBold.copyWith(
                fontStyle: FontStyle.italic,
                fontSize: 26,
              ),
            ),
            onPressed: () {
              controller.updateDynamicEvent(tick, level);
              Navigator.pop(context);
            },
            child: Text(level.abbreviation, textAlign: TextAlign.center),
          ),
        );
      }

      return AppDialog(
        title: 'Select Dynamic',
        width: 360,
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final level in MusicalDynamic.values) levelButton(level),
          ],
        ),
        actions: [
          AppButton(
            'Delete',
            kind: AppButtonKind.danger,
            onPressed: currentEvent == null
                ? null
                : () {
              controller.deleteDynamicEvent(tick);
              Navigator.pop(context);
            },
          ),
          // Remove the dynamics from a range of measures (all by
          // default).
          cleanMarksButton(
            context: context,
            controller: controller,
            kind: CleanMarks.dynamics,
          ),
          AppButton(
            'Close',
            kind: AppButtonKind.secondary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}
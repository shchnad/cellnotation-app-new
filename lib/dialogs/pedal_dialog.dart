import 'package:flutter/material.dart';
import 'package:music_composer/enums/dynamic_change.dart';
import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';
import 'clean_marks_dialog.dart';
import '../models/dynamic_change_event.dart';

/// Same shape as dynamicChangeDialog (value pills + Delete + Clean +
/// Close), scoped to just [DynamicChange.pedalDown] and
/// [DynamicChange.pedalUp] — pedal shares the same
/// DynamicChangeEvent/timeline.dynamicChangeEvents storage as
/// crescendo/diminuendo, but is set through this separate dialog
/// (opened from editMeasureBeatDialog's "Set Pedal") rather than
/// dynamicChangeDialog, which excludes pedal values from its own
/// picker for exactly this reason.
///
/// In the app's common design (see app_style.dart): two big pills with
/// icons (the current one blue), Delete and Clean light red, Close
/// outlined.
void pedalDialog(
    BuildContext context,
    CompositionController controller,
    int tick,
    ) {
  showDialog(
    context: context,
    builder: (_) {
      DynamicChangeEvent? currentEvent;

      // Only ever considers a pedal event at this tick — a
      // crescendo/diminuendo event can independently exist at the
      // exact same tick and must never be picked up here instead.
      for (final event in controller.timeline.dynamicChangeEvents) {
        if (event.tick == tick &&
            (event.dynamic_change == DynamicChange.pedalDown ||
                event.dynamic_change == DynamicChange.pedalUp)) {
          currentEvent = event;
          break;
        }
      }

      Widget pedalButton(DynamicChange dChange, IconData icon) {
        final selected = currentEvent?.dynamic_change == dChange;
        return Expanded(
          child: SizedBox(
            height: 72,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: selected ? AppStyle.primary : AppStyle.pill,
                foregroundColor: selected ? Colors.white : AppStyle.text,
                elevation: 0,
                shape: const StadiumBorder(),
                textStyle: AppStyle.bodyBold,
              ),
              onPressed: () {
                controller.updateDynamicChangeEvent(tick, dChange);
                Navigator.pop(context);
              },
              icon: Icon(icon, size: 28),
              label: Text(dChange.label, textAlign: TextAlign.center),
            ),
          ),
        );
      }

      return AppDialog(
        title: 'Set Pedal',
        width: 380,
        content: Row(
          children: [
            pedalButton(DynamicChange.pedalDown, Icons.arrow_circle_down),
            const SizedBox(width: 10),
            pedalButton(DynamicChange.pedalUp, Icons.arrow_circle_up),
          ],
        ),
        actions: [
          AppButton(
            'Delete',
            kind: AppButtonKind.danger,
            onPressed: currentEvent == null
                ? null
                : () {
              controller.deleteDynamicChangeEvent(
                tick,
                isPedal: true,
              );
              Navigator.pop(context);
            },
          ),
          // Remove the pedal marks from a range of measures (all by
          // default).
          cleanMarksButton(
            context: context,
            controller: controller,
            kind: CleanMarks.pedal,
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
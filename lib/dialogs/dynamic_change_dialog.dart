import 'package:flutter/material.dart';
import 'package:music_composer/enums/dynamic_change.dart';
import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';
import 'clean_marks_dialog.dart';
import '../models/dynamic_change_event.dart';

/// "Select Dynamic Change" (crescendo / diminuendo start and finish),
/// in the app's common design (see app_style.dart): the choices are
/// pills in two columns (the current one blue), with Delete and Clean
/// (light red) and Close at the bottom.
void dynamicChangeDialog(
    BuildContext context,
    CompositionController controller,
    int tick,
    ) {
  showDialog(
    context: context,
    builder: (_) {
      DynamicChangeEvent? currentEvent;

      // Only ever considers a crescendo/diminuendo event at this tick
      // — a pedal event can independently exist at the exact same
      // tick (see CompositionController.updateDynamicChangeEvent's
      // doc) and must never be picked up here instead.
      for (final event in controller.timeline.dynamicChangeEvents) {
        if (event.tick == tick &&
            event.dynamic_change != DynamicChange.pedalDown &&
            event.dynamic_change != DynamicChange.pedalUp) {
          currentEvent = event;
          break;
        }
      }

      // Pedal marks (pedalDown/pedalUp) share this same enum/event
      // storage but are set in their own dialog — excluded here so
      // there's exactly one way to set the pedal.
      final pickableValues = DynamicChange.values
          .where(
              (d) => d != DynamicChange.pedalDown && d != DynamicChange.pedalUp)
          .toList();

      return AppDialog(
        title: 'Select Dynamic Change',
        width: 380,
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final dChange in pickableValues)
              SizedBox(
                height: 64,
                child: AppChoice(
                  dChange.label,
                  width: 180,
                  selected: currentEvent?.dynamic_change == dChange,
                  onTap: () {
                    controller.updateDynamicChangeEvent(tick, dChange);
                    Navigator.pop(context);
                  },
                ),
              ),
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
                isPedal: false,
              );
              Navigator.pop(context);
            },
          ),
          // Remove the crescendos / diminuendos from a range of
          // measures (all by default).
          cleanMarksButton(
            context: context,
            controller: controller,
            kind: CleanMarks.dynamicChanges,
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
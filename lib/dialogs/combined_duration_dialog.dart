import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../enums/note_duration.dart';
import '../models/note.dart';
import '../models/note_import.dart';
import '../utils/app_style.dart';

/// Lets the person build up [note]'s duration as the SUM of two or
/// more standard NoteDuration values — for a note that's really a tie
/// across a barline (or any other combined duration standard notation
/// can't express as one symbol). This app's grid is duration-based
/// rather than glyph-based, so a tie doesn't need two separate Note
/// objects — one Note with the combined duration is both simpler and
/// more accurate to what's actually sustained. Each tap on a duration
/// adds one instance of it to the running combination; the same
/// duration can be added more than once (e.g. two tied quarter
/// notes). Applying calls
/// CompositionController.setNoteDurationTicks with the sum, then
/// closes BOTH this dialog and the NoteDialog it was opened from
/// (using [context], the caller's own context — see the Apply button
/// below) — the whole point of combining is to finish editing that
/// note's duration, so there's nothing left to do in either dialog
/// once it's set.
///
/// In the app's common design (see app_style.dart): the durations are
/// pills (the ones in the combination blue), the combination is a row
/// of blue pills with a × to remove one, and Clear (light red), Cancel
/// and Apply (blue) are at the bottom.
void combinedDurationDialog({
  required BuildContext context,
  required CompositionController controller,
  required Note note,
}) {
  // Pre-seeded with the note's CURRENT duration, decomposed back into
  // whichever standard durations sum to it — reopening this dialog
  // shows what's already set, the same way every other field's
  // picker shows its currentValue, now including combinations (not
  // just a single matching value).
  final combination = decomposeDurationTicks(note.durationTicks);

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (dialogContext, setState) {
          final totalTicks =
          combination.fold<int>(0, (sum, d) => sum + d.ticks);

          return AppDialog(
            title: 'Set Duration',
            width: 400,
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // CURRENT COMBINATION — readable summary, updates live
                // as durations are added/removed below.
                Text(
                  combination.isEmpty
                      ? 'none'
                      : combination.map((d) => d.label).join(' + '),
                  textAlign: TextAlign.center,
                  style: AppStyle.valueStyle,
                ),
                const SizedBox(height: 14),

                // PICKER — tapping a duration ADDS it (never replaces
                // the running combination). A duration already part of
                // the combination is blue.
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    for (final d in NoteDuration.values)
                      AppChoice(
                        d.label,
                        width: 118,
                        selected: combination.contains(d),
                        onTap: () => setState(() => combination.add(d)),
                      ),
                  ],
                ),

                const SizedBox(height: 16),

                // THE COMBINATION — tap one to remove just that one
                // instance (not every instance of that duration, if it
                // was added more than once).
                if (combination.isNotEmpty) ...[
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (int i = 0; i < combination.length; i++)
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppStyle.primarySoft,
                            foregroundColor: AppStyle.primary,
                            elevation: 0,
                            shape: const StadiumBorder(),
                            minimumSize: const Size(0, 44),
                            textStyle: AppStyle.bodyBold,
                          ),
                          onPressed: () =>
                              setState(() => combination.removeAt(i)),
                          icon: const Icon(Icons.close, size: 22),
                          label: Text(combination[i].label),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap a duration in the line to delete it',
                    textAlign: TextAlign.center,
                    style: AppStyle.small,
                  ),
                ] else
                  const Text(
                    'No durations added yet.',
                    textAlign: TextAlign.center,
                    style: AppStyle.small,
                  ),
              ],
            ),
            actions: [
              AppButton(
                'Clear',
                kind: AppButtonKind.danger,
                onPressed: combination.isEmpty
                    ? null
                    : () => setState(() => combination.clear()),
              ),
              AppButton(
                'Cancel',
                kind: AppButtonKind.secondary,
                onPressed: () => Navigator.pop(dialogContext),
              ),
              AppButton(
                'Apply',
                kind: AppButtonKind.primary,
                onPressed: () {
                  if (totalTicks == 0) {
                    showAppMessage(dialogContext, 'Please choose some duration');
                    return;
                  }
                  controller.setNoteDurationTicks(note, totalTicks);
                  // Closes this dialog, then the NoteDialog it was
                  // opened from too (via the caller's own context) —
                  // setting the combination finishes the whole editing
                  // flow rather than dropping back to NoteDialog.
                  Navigator.pop(dialogContext);
                  Navigator.pop(context);
                },
              ),
            ],
          );
        },
      );
    },
  );
}
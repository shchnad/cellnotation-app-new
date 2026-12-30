import 'package:flutter/material.dart';
import 'package:music_composer/dialogs/tempo_dialog.dart';

import '../controllers/composition_controller.dart';
import 'arpeggio_dialog.dart';
import 'beat_subdivision_dialog.dart';
import 'beat_split_dialog.dart';
import 'clean_hands_dialog.dart';
import 'dynamic_change_dialog.dart';
import 'dynamic_dialog.dart';
import 'measure_range_dialog.dart';
import 'pedal_dialog.dart';
import 'set_scale_dialog.dart';
import '../utils/app_style.dart';

/// Asks how many ordinary beats long a fermata-stretched beat should
/// last, then applies it via CompositionController.applyFermataToBeat
/// — a few common preset options (2/3/5/10 beats) plus a free-form
/// number field for anything else, per request. Public (not
/// file-private) so grid_widget.dart can open this directly when the
/// blue "fz" label on an already-stretched beat is tapped. If a
/// fermata is already applied to this beat (see
/// CompositionController.getFermataMultiplier), a "Delete Fermata"
/// option is also shown, reverting the beat back to its normal width
/// via CompositionController.deleteFermata.
void fermataDialog({
  required BuildContext context,
  required CompositionController controller,
  required int measureIndex,
  required int beatIndex,
}) {
  final customController = TextEditingController();
  final currentMultiplier = controller.getFermataMultiplier(
    measureIndex,
    beatIndex,
  );

  void apply(BuildContext dialogContext, int n) {
    controller.applyFermataToBeat(measureIndex, beatIndex, n);
    Navigator.pop(dialogContext);
  }

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AppDialog(
        title: 'Set Fermata',
        width: 340,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'How many beats long should this beat be held?',
              textAlign: TextAlign.center,
              style: AppStyle.body,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final n in [2, 3, 5, 10])
                  AppChoice(
                    '$n beats',
                    width: 150,
                    selected: n == currentMultiplier,
                    onTap: () => apply(dialogContext, n),
                  ),
              ],
            ),
            const Divider(height: 28),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: AppField(
                    label: 'Other number of beats',
                    controller: customController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 10),
                AppButton(
                  'Set',
                  kind: AppButtonKind.primary,
                  onPressed: () {
                    final n = int.tryParse(customController.text.trim());
                    if (n == null || n <= 1) return;
                    apply(dialogContext, n);
                  },
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Greyed out when this beat has no fermata.
          AppButton(
            'Delete',
            kind: AppButtonKind.danger,
            onPressed: currentMultiplier == null
                ? null
                : () {
              controller.deleteFermata(measureIndex, beatIndex);
              Navigator.pop(dialogContext);
            },
          ),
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

/// Duplicating works in edit mode only (in playback mode the repeats
/// are played out with extra measures).
void _editModeFirst(BuildContext context) {
  showAppMessage(context, 'Go back to edit mode first (pen icon).');
}

/// How an entry of the beat-and-measure dialog looks.
enum _Kind {
  /// An ordinary action — grey pill, dark text.
  plain,

  /// Delete — light red pill, red text.
  danger,

  /// Tempo, fermata, arpeggio — grey pill, the app blue.
  accent,

  /// Dynamics and pedal — grey pill, green (like their marks on the grid).
  green,
}

/// One entry of the beat-and-measure dialog: a compact rounded pill
/// with an icon, in the app's common design (see app_style.dart).
Widget _item({
  required IconData icon,
  required String label,
  required _Kind kind,
  required VoidCallback onTap,
}) {
  final (Color bg, Color fg) = switch (kind) {
    _Kind.plain => (AppStyle.pill, AppStyle.text),
    _Kind.danger => (AppStyle.dangerSoft, AppStyle.danger),
    _Kind.accent => (AppStyle.pill, AppStyle.primary),
    _Kind.green => (AppStyle.pill, AppStyle.green),
  };
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Material(
      color: bg,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: SizedBox(
          height: 42,
          child: Row(
            children: [
              const SizedBox(width: 14),
              Icon(icon, size: 24, color: fg),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyle.bodyBold.copyWith(color: fg, fontSize: 20),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A column heading ("Measure 3", "Beat 2").
Widget _heading(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 6),
  child: Text(
    text,
    textAlign: TextAlign.center,
    style: AppStyle.title.copyWith(fontSize: 22),
  ),
);

void editMeasureBeatDialog({
  required BuildContext context,
  required CompositionController controller,
  required int measureIndex,
  required int beatIndex,
}) {
  showDialog(
    context: context,
    builder: (_) {
      // Read once at build time — the dialog is rebuilt fresh each
      // time it's opened, so this reflects the current state and the
      // "Delete Fermata" option below only needs to be correct at
      // open time (the dialog closes after any action anyway, same
      // as every other ListTile here).
      final currentFermataMultiplier = controller.getFermataMultiplier(
        measureIndex,
        beatIndex,
      );

      return AlertDialog(
        backgroundColor: AppStyle.background,
        surfaceTintColor: AppStyle.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppStyle.dialogRadius),
        ),

        // Tight explicit padding on every side — AlertDialog's own
        // DEFAULT padding (contentPadding/actionsPadding/insetPadding)
        // is fairly generous and was never overridden here before,
        // adding real height on top of the content itself even with
        // every ListTile already as compact as possible.
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        contentPadding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
        actionsPadding: const EdgeInsets.fromLTRB(16, 6, 16, 14),

        // FIXED size, rather than computing an exact width from the
        // longest label — that approach kept causing edge cases
        // (text wrapping when the estimate was too tight, then a
        // genuine RenderFlex overflow when the sum of both columns'
        // measured widths exceeded what AlertDialog actually had
        // available). A fixed size is simple and predictable instead.
        // Each column gets its own SingleChildScrollView as a safety
        // net in case content ever doesn't fit within 560 — normally
        // this never engages and nothing looks scrollable at all.
        content: SizedBox(
          width: 560,
          height: 590,
          child: Theme(
            data: Theme.of(context).copyWith(
              listTileTheme: const ListTileThemeData(
                dense: true,
                visualDensity: VisualDensity(horizontal: -4, vertical: -4),
                contentPadding: EdgeInsets.symmetric(horizontal: 8),
                minVerticalPadding: 0,
                minLeadingWidth: 24,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // LEFT COLUMN
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _heading("Measure ${measureIndex + 1}"),

                        _item(
                          icon: Icons.playlist_add,
                          label: 'Insert Measure',
                          kind: _Kind.plain,
                          onTap: () {
                            final measure = controller.measures[measureIndex];
                            controller.insertMeasureAt(
                              measureIndex,
                              measure.timeSignature,
                              measure.scaleName,
                            );
                            Navigator.pop(context);
                          },
                        ),

                        _item(
                          icon: Icons.copy,
                          label: 'Duplicate Measure',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            if (controller.playbackExpanded) {
                              _editModeFirst(context);
                              return;
                            }
                            // The copy goes right after this measure.
                            controller.copyMeasure(measureIndex);
                          },
                        ),

                        _item(
                          icon: Icons.library_books_outlined,
                          label: 'Duplicate Range',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            measureRangeDialog(
                              context: context,
                              controller: controller,
                              title: 'Duplicate Measures',
                              actionLabel: 'Duplicate',
                              actionColor: AppStyle.primary,
                              onConfirm: (from, to) {
                                if (controller.playbackExpanded) {
                                  _editModeFirst(context);
                                  return;
                                }
                                // The copy goes right after the range.
                                controller.duplicateMeasureRange(from, to);
                              },
                            );
                          },
                        ),

                        _item(
                          icon: Icons.cleaning_services_outlined,
                          label: 'Clean Measure',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            // First: which hand to clean.
                            cleanHandsDialog(
                              context: context,
                              title: 'Clean Measure',
                              onChosen: (hands) => controller.clearMeasureNotes(
                                measureIndex,
                                hands: hands,
                              ),
                            );
                          },
                        ),

                        _item(
                          icon: Icons.cleaning_services,
                          label: 'Clean Range',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            measureRangeDialog(
                              context: context,
                              controller: controller,
                              title: 'Clean Measures',
                              actionLabel: 'Clean',
                              actionColor: Colors.black,
                              onConfirm: (from, to) {
                                // Then: which hand to clean. (Deferred:
                                // measureRangeDialog calls onConfirm
                                // before closing itself.)
                                Future.delayed(Duration.zero, () {
                                  if (!context.mounted) return;
                                  cleanHandsDialog(
                                    context: context,
                                    title:
                                    'Clean Measures ${from + 1}–${to + 1}',
                                    onChosen: (hands) =>
                                        controller.clearMeasureRangeNotes(
                                          from,
                                          to,
                                          hands: hands,
                                        ),
                                  );
                                });
                              },
                            );
                          },
                        ),

                        // Finger numbers only (the notes stay), in a
                        // range of measures — all measures by default —
                        // then for which hand(s).
                        _item(
                          icon: Icons.back_hand_outlined,
                          label: 'Clean Fingers',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            if (controller.playbackExpanded) {
                              _editModeFirst(context);
                              return;
                            }
                            measureRangeDialog(
                              context: context,
                              controller: controller,
                              title: 'Clean Fingers',
                              actionLabel: 'Clean',
                              actionColor: Colors.black,
                              onConfirm: (from, to) {
                                // (deferred: measureRangeDialog calls
                                // onConfirm before closing itself)
                                Future.delayed(Duration.zero, () {
                                  if (!context.mounted) return;
                                  cleanHandsDialog(
                                    context: context,
                                    title:
                                    'Clean Fingers ${from + 1}–${to + 1}',
                                    onChosen: (hands) =>
                                        controller.cleanFingersInMeasureRange(
                                          from,
                                          to,
                                          hands: hands,
                                        ),
                                  );
                                });
                              },
                            );
                          },
                        ),

                        _item(
                          icon: Icons.delete_outline,
                          label: 'Delete Measure',
                          kind: _Kind.danger,
                          onTap: () {
                            controller.deleteMeasure(measureIndex);
                            Navigator.pop(context);
                          },
                        ),

                        _item(
                          icon: Icons.delete_sweep_outlined,
                          label: 'Delete Range',
                          kind: _Kind.danger,
                          onTap: () {
                            Navigator.pop(context);
                            measureRangeDialog(
                              context: context,
                              controller: controller,
                              title: 'Delete Measures',
                              actionLabel: 'Delete',
                              actionColor: Colors.red,
                              onConfirm: (from, to) {
                                controller.deleteMeasureRange(from, to);
                              },
                            );
                          },
                        ),

                        const Divider(height: 14),

                        _item(
                          icon: Icons.lock_clock,
                          label: 'Set Tempo',
                          kind: _Kind.accent,
                          onTap: () {
                            Navigator.pop(context);
                            tempoDialog(
                              context,
                              controller,
                              controller.getBeatTick(measureIndex, beatIndex),
                            );
                          },
                        ),

                        const Divider(height: 14),

                        _item(
                          icon: Icons.music_note,
                          label: 'Set Scale',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            // This measure or a range of measures.
                            setScaleDialog(
                              context: context,
                              controller: controller,
                              measureIndex: measureIndex,
                            );
                          },
                        ),

                        const Divider(height: 14),

                        // CHANGE SUBDIVISION — doubles the beat
                        // count and halves each beat's own duration
                        // (e.g. 3 beats of 1/4 -> 6 beats of 1/8),
                        // per request. Offers "this measure" or a
                        // measure-range picker (see
                        // beatSubdivisionDialog).
                        _item(
                          icon: Icons.call_split,
                          label: 'Edit Time Signature',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            beatSubdivisionDialog(
                              context: context,
                              controller: controller,
                              measureIndex: measureIndex,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const VerticalDivider(thickness: 1),

                // RIGHT COLUMN
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _heading("Beat ${beatIndex + 1}"),

                        _item(
                          icon: Icons.playlist_add,
                          label: 'Insert Beat',
                          kind: _Kind.plain,
                          onTap: () {
                            controller.addBeatToMeasure(measureIndex);
                            Navigator.pop(context);
                          },
                        ),

                        _item(
                          icon: Icons.copy,
                          label: 'Duplicate Beat',
                          kind: _Kind.plain,
                          onTap: () {
                            controller.copyBeat(measureIndex, beatIndex);
                            Navigator.pop(context);
                          },
                        ),

                        _item(
                          icon: Icons.cleaning_services_outlined,
                          label: 'Clean Beat',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            // First: which hand to clean.
                            cleanHandsDialog(
                              context: context,
                              title: 'Clean Beat',
                              onChosen: (hands) => controller.clearBeatNotes(
                                measureIndex,
                                beatIndex,
                                hands: hands,
                              ),
                            );
                          },
                        ),

                        _item(
                          icon: Icons.delete_outline,
                          label: 'Delete Beat',
                          kind: _Kind.danger,
                          onTap: () {
                            controller.removeBeatFromMeasure(
                              measureIndex,
                              beatIndex,
                            );
                            Navigator.pop(context);
                          },
                        ),
                        const Divider(height: 14),
                        // FERMATA — moved into the beat column, per
                        // request (previously in the measure column
                        // under Set Tempo). Opens a small picker
                        // asking how many beats long to stretch this
                        // beat, then applies it via
                        // CompositionController.applyFermataToBeat.
                        _item(
                          icon: Icons.pause_circle_outline,
                          label: 'Set Fermata',
                          kind: _Kind.accent,
                          onTap: () {
                            Navigator.pop(context);
                            fermataDialog(
                              context: context,
                              controller: controller,
                              measureIndex: measureIndex,
                              beatIndex: beatIndex,
                            );
                          },
                        ),

                        // ARPEGGIO — wavy line before the chord on this
                        // beat; played spread out in playback mode.
                        _item(
                          icon: Icons.waves,
                          label: 'Set Arpeggio',
                          kind: _Kind.accent,
                          onTap: () {
                            Navigator.pop(context);
                            arpeggioDialog(
                              context: context,
                              controller: controller,
                              tick: controller.getBeatTick(
                                measureIndex,
                                beatIndex,
                              ),
                            );
                          },
                        ),

                        const Divider(height: 14),

                        _item(
                          icon: Icons.campaign_outlined,
                          label: 'Set Dynamic',
                          kind: _Kind.green,
                          onTap: () {
                            Navigator.pop(context);
                            dynamicDialog(
                              context,
                              controller,
                              controller.getBeatTick(measureIndex, beatIndex),
                            );
                          },
                        ),

                        _item(
                          icon: Icons.bar_chart_outlined,
                          label: 'Set Dynamic Change',
                          kind: _Kind.green,
                          onTap: () {
                            Navigator.pop(context);
                            dynamicChangeDialog(
                              context,
                              controller,
                              controller.getBeatTick(measureIndex, beatIndex),
                            );
                          },
                        ),

                        // PEDAL — same pattern as "Set Dynamic Change"
                        // above: opens a dedicated grid-of-options
                        // dialog (pedalDialog) with Delete/Close
                        // actions, rather than toggling in place.
                        _item(
                          icon: Icons.arrow_circle_down,
                          label: 'Set Pedal',
                          kind: _Kind.green,
                          onTap: () {
                            Navigator.pop(context);
                            pedalDialog(
                              context,
                              controller,
                              controller.getBeatTick(measureIndex, beatIndex),
                            );
                          },
                        ),

                        const Divider(height: 14),

                        // SPLIT BEAT — triplet, quintuplet… (2–13
                        // equal columns), see beatSplitDialog.
                        _item(
                          icon: Icons.view_week_outlined,
                          label: 'Split beat',
                          kind: _Kind.plain,
                          onTap: () {
                            Navigator.pop(context);
                            beatSplitDialog(
                              context: context,
                              controller: controller,
                              measureIndex: measureIndex,
                              beatIndex: beatIndex,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        actions: [
          Center(
            child: AppButton(
              'Close',
              width: 220,
              kind: AppButtonKind.secondary,
              onPressed: () => Navigator.pop(context),
            ),
          ),
        ],
      );
    },
  );
}
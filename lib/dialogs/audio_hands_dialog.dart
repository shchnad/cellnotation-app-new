import 'package:flutter/material.dart';
import '../controllers/composition_controller.dart';
import '../enums/hand.dart';
import '../enums/instrument.dart';
import '../utils/app_style.dart';
import 'note_values_dialog.dart';

/// Opens from the Audio icon, in the app's common design (see
/// app_style.dart). Three columns, each with Right hand, Left hand,
/// Additional hand and All hands:
/// * Off — the chosen ones are red pills (these hands are silent);
/// * On — the chosen ones are blue pills (these hands are heard);
/// * Instrument — the instrument each hand is played with (by default
///   the Target Instrument), in blue on a grey field; tapping it opens
///   the instrument list. "All hands" gives all three the same one.
/// Taps only change the choice shown here; Set applies the sound
/// choice and the instruments together and closes the dialog. Close
/// leaves everything as it was.
void audioHandsDialog(
    BuildContext context,
    CompositionController controller,
    ) {
  // The silent hands as chosen in this dialog (applied by Set).
  final muted = <Hand>{
    for (final h in Hand.values)
      if (controller.isHandMuted(h)) h,
  };

  // The instrument of each hand as chosen in this dialog (applied by
  // Set).
  final instruments = <Hand, Instrument>{
    for (final h in Hand.values) h: controller.instrumentForHand(h),
  };

  const rows = <(String, List<Hand>)>[
    ('Right hand', [Hand.right]),
    ('Left hand', [Hand.left]),
    ('Additional hand', [Hand.additional]),
    ('All hands', [Hand.right, Hand.left, Hand.additional]),
  ];

  // Red for the "Off" choices.
  const offColor = Color(0xFFD32F2F);

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          // A choice pill: grey, the chosen one filled with [color] and
          // white text.
          Widget choice(String label, bool selected, Color color,
              VoidCallback onTap) =>
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: selected ? color : AppStyle.pill,
                    foregroundColor: selected ? Colors.white : AppStyle.text,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    minimumSize: const Size(220, AppStyle.buttonHeight),
                    padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    textStyle: AppStyle.bodyBold,
                  ),
                  onPressed: onTap,
                  child: Text(label, textAlign: TextAlign.center),
                ),
              );

          // A grey field showing an instrument in blue.
          Widget instrumentField(String label, VoidCallback onTap) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppStyle.pill,
                foregroundColor: AppStyle.primary,
                elevation: 0,
                shape: const StadiumBorder(),
                minimumSize: const Size(220, AppStyle.buttonHeight),
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                textStyle: AppStyle.valueStyle,
              ),
              onPressed: onTap,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(label, textAlign: TextAlign.center),
                  ),
                  const Icon(Icons.arrow_drop_down),
                ],
              ),
            ),
          );

          Widget heading(String text) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(text, style: AppStyle.small),
          );

          // INSTRUMENT column: each hand's instrument; tapping opens the
          // instrument list. "All hands" gives all three the same one.
          Widget instrumentColumn() => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              heading('Instrument'),
              for (final (_, hands) in rows)
                instrumentField(
                  hands.length == 1
                      ? instruments[hands.first]!.label
                      : (hands.map((h) => instruments[h]).toSet().length ==
                      1
                      ? instruments[hands.first]!.label
                      : 'All hands'),
                      () => noteValuesDialog<Instrument>(
                    context: context,
                    allowToCloseNextWindow: false,
                    title: hands.length == 1
                        ? 'Instrument'
                        : 'Instrument for all hands',
                    currentValue: instruments[hands.first]!,
                    values: Instrument.values
                        .where((i) => i != Instrument.any)
                        .toList(),
                    labelBuilder: (i) => i.label,
                    numberOfColumns: 3,
                    onSelected: (instrument) => setState(() {
                      for (final h in hands) {
                        instruments[h] = instrument;
                      }
                    }),
                  ),
                ),
            ],
          );

          Widget column(String title, bool silent) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              heading(title),
              for (final (label, hands) in rows)
                choice(
                  label,
                  hands.every((h) => muted.contains(h) == silent),
                  silent ? offColor : AppStyle.primary,
                      () => setState(() {
                    for (final h in hands) {
                      silent ? muted.add(h) : muted.remove(h);
                    }
                  }),
                ),
            ],
          );

          return AppDialog(
            title: 'Audio',
            content: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                column('Off', true),
                const SizedBox(width: 16),
                column('On', false),
                const SizedBox(width: 16),
                instrumentColumn(),
              ],
            ),
            actions: [
              AppButton(
                'Close',
                kind: AppButtonKind.secondary,
                onPressed: () => Navigator.pop(dialogContext),
              ),
              AppButton(
                'Set',
                kind: AppButtonKind.primary,
                onPressed: () {
                  Navigator.pop(dialogContext);
                  controller.setMutedHandsTo(muted);
                  controller.setHandInstruments(instruments);
                },
              ),
            ],
          );
        },
      );
    },
  );
}
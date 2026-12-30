import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../enums/hand.dart';
import '../models/note.dart';
import '../utils/app_colors.dart';
import '../utils/app_style.dart';

/// Lets the person choose which hand to use — Right, Left or
/// Additional — in the app's common design (see app_style.dart): one
/// pill per hand with a hand icon in that hand's colour (right black,
/// left blue, additional green, as on the toolbar); the current hand is
/// a blue pill. Right and Left share the first row, Additional is on
/// the second.
///
/// Serves two callers:
/// - The toolbar's "Hand" button (composition_screen.dart), with
///   [note] left null — picks set
///   [CompositionController.currentHand] via
///   [CompositionController.setCurrentHand], the hand newly created
///   notes will use.
/// - NoteDialog's own "Hand" field, with [note] set to the note being
///   edited — picks set THAT note's hand via
///   [CompositionController.setNoteHand] instead, and this dialog
///   also closes NoteDialog itself on selection, matching every
///   other field's picker there.
void handDialog({
  required BuildContext context,
  required CompositionController controller,
  Note? note,
}) {
  final currentHand = note?.hand ?? controller.currentHand;

  String handLabel(Hand hand) =>
      '${hand.name[0].toUpperCase()}${hand.name.substring(1)} hand';

  Widget handButton(Hand hand) {
    final selected = hand == currentHand;
    return SizedBox(
      width: 210,
      height: 64,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: selected ? AppStyle.primary : AppStyle.pill,
          foregroundColor: selected ? Colors.white : AppStyle.text,
          elevation: 0,
          shape: const StadiumBorder(),
          textStyle: AppStyle.bodyBold,
        ),
        onPressed: () {
          if (note != null) {
            controller.setNoteHand(note, hand);
          } else {
            controller.setCurrentHand(hand);
          }
          Navigator.pop(context);
          // Also closes NoteDialog itself when editing a specific
          // note's hand — with no note (the toolbar caller), there's no
          // parent dialog to close.
          if (note != null) Navigator.pop(context);
        },
        // In the colour of this hand's notes in the current theme.
        icon: HandIcon(
          hand: hand,
          isDarkMode: controller.isDarkMode,
          size: 26,
        ),
        label: Text(handLabel(hand)),
      ),
    );
  }

  showDialog(
    context: context,
    builder: (_) => AppDialog(
      title: 'Hand',
      width: 440,
      content: Wrap(
        alignment: WrapAlignment.center,
        spacing: 10,
        runSpacing: 10,
        children: [for (final hand in Hand.values) handButton(hand)],
      ),
      actions: [
        AppButton(
          'Close',
          kind: AppButtonKind.secondary,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}
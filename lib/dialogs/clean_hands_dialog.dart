import 'package:flutter/material.dart';

import '../enums/hand.dart';
import '../utils/app_style.dart';

/// Asks which hand's notes to clean: Right hand, Left hand,
/// Additional hand or All hands. Tapping a choice closes the dialog and
/// calls [onChosen] with the hands to clean — null for All hands (which
/// also removes the dynamics and pedal marks, as before).
///
/// Used by Clean Beat, Clean Measure and Clean Range in the
/// beat-and-measure dialog.
///
/// In the app's common design (see app_style.dart): grey pill buttons,
/// All hands light red (it removes the most), Close at the bottom.
void cleanHandsDialog({
  required BuildContext context,
  required String title,
  required void Function(Set<Hand>? hands) onChosen,
}) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      Widget button(
          String label,
          Set<Hand>? hands, {
            AppButtonKind kind = AppButtonKind.plain,
          }) =>
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: AppButton(
              label,
              kind: kind,
              onPressed: () {
                Navigator.pop(dialogContext);
                onChosen(hands);
              },
            ),
          );

      return AppDialog(
        title: title,
        width: 320,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Which notes to clean?',
              textAlign: TextAlign.center,
              style: AppStyle.body,
            ),
            const SizedBox(height: 10),
            button('Right hand', {Hand.right}),
            button('Left hand', {Hand.left}),
            button('Additional hand', {Hand.additional}),
            button('All hands', null, kind: AppButtonKind.danger),
          ],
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
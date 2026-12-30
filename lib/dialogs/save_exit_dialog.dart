import 'package:flutter/material.dart';

import '../utils/app_style.dart';

/// "Save changes?" when leaving a composition — in the app's common
/// design (see app_style.dart): a save icon and the question, then
/// Close (stay), No (leave without saving, light red) and Yes (save and
/// leave, blue).
void saveExitDialog(
    BuildContext context, {
      required Future<bool> Function() onSave,
    }) {
  showDialog(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: 'Save changes?',
      width: 380,
      content: const Icon(
        Icons.save_outlined,
        size: 56,
        color: AppStyle.primary,
      ),
      actions: [
        AppButton(
          'Close',
          kind: AppButtonKind.secondary,
          onPressed: () => Navigator.pop(dialogContext),
        ),
        AppButton(
          'No',
          kind: AppButtonKind.danger,
          onPressed: () {
            Navigator.pop(dialogContext);
            Navigator.pop(context);
          },
        ),
        AppButton(
          'Yes',
          kind: AppButtonKind.primary,
          onPressed: () async {
            Navigator.pop(dialogContext);
            // Only leave the composition screen if the save actually
            // went through — onSave can return false (e.g. the person
            // cancelled a confirmation prompt partway through), in
            // which case we stay put.
            final proceeded = await onSave();
            if (context.mounted && proceeded) {
              Navigator.pop(context);
            }
          },
        ),
      ],
    ),
  );
}
import 'package:flutter/material.dart';

import '../utils/app_style.dart';

/// "Delete Composition?" — in the app's common design (see
/// app_style.dart): a red warning sign, the question, and Close
/// (outlined) / Delete (light red) at the bottom.
void confirmDeleteCompositionDialog(
    BuildContext context, {
      required String title,
      required VoidCallback onDelete,
    }) {
  showDialog(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: 'Delete Composition?',
      width: 380,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.delete_forever_outlined,
            size: 56,
            color: AppStyle.danger,
          ),
          const SizedBox(height: 10),
          Text(
            'This will permanently delete "$title". This cannot be undone.',
            textAlign: TextAlign.center,
            style: AppStyle.body,
          ),
        ],
      ),
      actions: [
        AppButton(
          'Close',
          kind: AppButtonKind.secondary,
          onPressed: () => Navigator.pop(dialogContext),
        ),
        AppButton(
          'Delete',
          kind: AppButtonKind.danger,
          onPressed: () {
            Navigator.pop(dialogContext); // close confirmation only
            onDelete();
          },
        ),
      ],
    ),
  );
}
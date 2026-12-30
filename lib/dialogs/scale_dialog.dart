import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';
import 'scale_help_dialog.dart';

/// Select Scale — in the app's common design (see app_style.dart): the
/// major and the minor scales as pills under their headings (the
/// current one blue); Close (outlined) and Help at the bottom.
Future<void> scaleDialog({
  required BuildContext context,
  required CompositionController controller,
  required String currentScale,
  required ValueChanged<String> onSelected,
}) async {
  Widget heading(String text) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 10),
    child: Text(text, style: AppStyle.bodyBold),
  );

  Widget scales(String mode) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final scale in controller.availableScales
          .where((scale) => scale.endsWith(mode)))
        AppChoice(
          scale.replaceFirst(RegExp(' $mode\$'), ''),
          selected: scale == currentScale,
          onTap: () {
            onSelected(scale);
            Navigator.pop(context);
          },
        ),
    ],
  );

  showDialog(
    context: context,
    builder: (dialogContext) {
      return AppDialog(
        title: 'Select Scale',
        width: 620,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            heading('Major'),
            scales('major'),
            const Divider(height: 36),
            heading('Minor'),
            scales('minor'),
          ],
        ),
        // HELP — opens scale_help_dialog.dart, a combined major+minor
        // reference list showing each scale's actual degree spelling
        // and key signature. Choosing a scale there applies it (via the
        // SAME onSelected callback) and closes both dialogs.
        actions: [
          AppButton(
            'Close',
            kind: AppButtonKind.secondary,
            onPressed: () => Navigator.pop(dialogContext),
          ),
          AppButton(
            'Help',
            icon: Icons.help_outline,
            onPressed: () {
              scaleHelpDialog(
                context: context,
                controller: controller,
                currentScale: currentScale,
                onSelected: onSelected,
              );
            },
          ),
        ],
      );
    },
  );
}
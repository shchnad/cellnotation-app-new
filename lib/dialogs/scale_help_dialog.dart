import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';
import '../utils/scale_resolver.dart';

/// A reference popup, opened from scale_dialog.dart's own "Help"
/// button, showing every available scale with its actual degree
/// spelling (from ScaleResolver.getScale, the SAME source
/// scale_dialog.dart's own picker buttons use) and its key signature,
/// computed directly from that degree data rather than hardcoded
/// (sharp count if any degree carries a '+', flat count if any
/// carries a '-').
///
/// In the app's common design (see app_style.dart): each scale is a
/// rounded grey card — its name and key signature, then its degrees in
/// blue; the current scale is a blue card with white text.
///
/// Responsive to the device's own orientation, but the ORDER of
/// scales is always the same — every major scale, then every minor
/// scale:
/// - Portrait: one column — the majors, then the minors.
/// - Landscape: two columns — majors left, minors right.
///
/// Tapping a scale here calls the SAME [onSelected] callback passed
/// into the underlying scale_dialog.dart, then closes BOTH this
/// dialog and that one — [context] must be scale_dialog's own
/// BuildContext (not this dialog's builder context) so that second
/// pop actually reaches it.
void scaleHelpDialog({
  required BuildContext context,
  required CompositionController controller,
  required String currentScale,
  required ValueChanged<String> onSelected,
}) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      final majors =
      controller.availableScales.where((s) => s.endsWith('major')).toList();
      final minors =
      controller.availableScales.where((s) => s.endsWith('minor')).toList();

      Widget buildRow(String scale) {
        final degrees = ScaleResolver.getScale(scale);
        final sharpCount = degrees.where((d) => d.endsWith('+')).length;
        final flatCount = degrees.where((d) => d.endsWith('-')).length;
        final keySignature = sharpCount > 0
            ? '($sharpCount#)'
            : (flatCount > 0 ? '(${flatCount}b)' : '()');
        final isCurrent = scale == currentScale;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Material(
            color: isCurrent ? AppStyle.primary : AppStyle.pill,
            borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
              onTap: () {
                onSelected(scale);
                // Closes THIS dialog, then scale_dialog.dart's own
                // dialog too — choosing a scale here finishes the whole
                // picking flow.
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$scale $keySignature   ',
                        style: AppStyle.bodyBold.copyWith(
                          color: isCurrent ? Colors.white : AppStyle.text,
                        ),
                      ),
                      TextSpan(
                        text: degrees.join('  '),
                        style: AppStyle.body.copyWith(
                          color: isCurrent ? Colors.white : AppStyle.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }

      Widget heading(String text) => Padding(
        padding: const EdgeInsets.only(left: 6, top: 4, bottom: 6),
        child: Text(text, style: AppStyle.bodyBold),
      );

      return LayoutBuilder(
        builder: (context, _) {
          final screenSize = MediaQuery.of(context).size;
          final isLandscape = screenSize.width >= screenSize.height;
          final maxDialogHeight = screenSize.height * 0.7;
          final maxDialogWidth = screenSize.width * 0.85;

          final Widget listContent;

          if (isLandscape) {
            // Two columns, side by side — majors on the left, minors on
            // the right.
            listContent = Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      heading('Major'),
                      for (final s in majors) buildRow(s),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      heading('Minor'),
                      for (final s in minors) buildRow(s),
                    ],
                  ),
                ),
              ],
            );
          } else {
            listContent = Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                heading('Major'),
                for (final s in majors) buildRow(s),
                const SizedBox(height: 16),
                heading('Minor'),
                for (final s in minors) buildRow(s),
              ],
            );
          }

          return AppDialog(
            title: 'Scale Reference',
            width: maxDialogWidth,
            content: SizedBox(
              height: maxDialogHeight,
              child: SingleChildScrollView(child: listContent),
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
    },
  );
}
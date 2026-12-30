import 'package:flutter/material.dart';

import '../utils/app_style.dart';

/// The app's general "pick one value" dialog (accidental, finger,
/// articulation, ornament, instrument, style, duration…), in the app's
/// common design (see app_style.dart): every value is a round pill,
/// the current one blue; Delete (light red, when [onClear] is given)
/// and Close at the bottom.
void noteValuesDialog<T>({
  required BuildContext context,
  required T? currentValue,
  required ValueChanged<T> onSelected,
  required String title,
  required List<T> values,
  required String Function(T) labelBuilder,
  required int numberOfColumns,
  required bool allowToCloseNextWindow,
  VoidCallback? onClear,
}) {
  const spacing = 8.0;
  final screenWidth = MediaQuery.of(context).size.width;
  final screenHeight = MediaQuery.of(context).size.height;
  // In landscape, the available height is naturally shorter — thinner
  // buttons let more rows fit without scrolling.
  final isLandscape = screenWidth >= screenHeight;
  final buttonHeight = isLandscape ? 46.0 : 56.0;

  double textWidth(String text) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: AppStyle.bodyBold),
      textDirection: TextDirection.ltr,
    )..layout();
    return painter.width;
  }

  // Sized to the single WIDEST label among all values, so every button
  // in the grid is the same width and wide enough to show its own label
  // on one line in full — nothing gets cut off.
  final maxWidth = values
      .map((v) => textWidth(labelBuilder(v)))
      .reduce((a, b) => a > b ? a : b);

  final buttonWidth = maxWidth + 44;

  // How much width the requested numberOfColumns of full-size buttons
  // (plus the spacing between them) needs.
  final desiredContentWidth =
      buttonWidth * numberOfColumns + spacing * (numberOfColumns - 1);

  // The dialog is capped to a comfortable part of the screen — the
  // BUTTONS are never shrunk to fit inside that cap: if the full width
  // doesn't fit, buttons wrap onto more rows instead.
  final dialogWidth = desiredContentWidth.clamp(0.0, screenWidth * 0.85);

  showDialog(
    context: context,
    builder: (_) => AppDialog(
      title: title,
      width: dialogWidth,
      content: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.6),
        child: SingleChildScrollView(
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final value in values)
                SizedBox(
                  height: buttonHeight,
                  child: AppChoice(
                    labelBuilder(value),
                    width: buttonWidth,
                    selected: value == currentValue,
                    onTap: () {
                      onSelected(value);
                      Navigator.pop(context);
                      if (allowToCloseNextWindow) Navigator.pop(context);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        if (onClear != null)
          AppButton(
            'Delete',
            kind: AppButtonKind.danger,
            onPressed: () {
              onClear();
              Navigator.pop(context);
            },
          ),
        AppButton(
          'Close',
          kind: AppButtonKind.secondary,
          onPressed: () => Navigator.pop(context),
        ),
      ],
    ),
  );
}
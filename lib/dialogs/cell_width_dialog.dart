import 'package:flutter/material.dart';
import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';

/// Set Cell Width — in the app's common design (see app_style.dart):
/// the width in big blue numbers between a round "−" and "+" button,
/// then Min, Reset and Set at the bottom. Every tap changes the grid at
/// once; Set closes the dialog.
void cellWidthDialog(
    BuildContext context,
    CompositionController controller,
    ) {
  // A big round blue button with an icon (− or +).
  Widget roundButton(IconData icon, VoidCallback onPressed) => SizedBox(
    width: 72,
    height: 72,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppStyle.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: const CircleBorder(),
        padding: EdgeInsets.zero,
      ),
      onPressed: onPressed,
      child: Icon(icon, size: 40),
    ),
  );

  showDialog(
    context: context,
    builder: (_) {
      return AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return AppDialog(
            title: 'Set Cell Width',
            content: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                roundButton(Icons.remove, () => controller.changeCellWidth(-2)),
                SizedBox(
                  width: 150,
                  child: Text(
                    '${controller.pixelsPerTick.toStringAsFixed(0)} px',
                    textAlign: TextAlign.center,
                    style: AppStyle.title.copyWith(
                      color: AppStyle.primary,
                      fontSize: 34,
                    ),
                  ),
                ),
                roundButton(Icons.add, () => controller.changeCellWidth(2)),
              ],
            ),
            actions: [
              AppButton(
                'Min',
                onPressed: controller.setMinimumCellWidth,
              ),
              AppButton(
                'Reset',
                onPressed: controller.resetCellWidth,
              ),
              AppButton(
                'Set',
                kind: AppButtonKind.primary,
                onPressed: () => Navigator.pop(context),
              ),
            ],
          );
        },
      );
    },
  );
}
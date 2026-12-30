import 'package:flutter/material.dart';
import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';

/// Opens from the Play icon (see CompositionScreen): lets the person
/// choose how fast to scroll before playback starts. One button per
/// speed: the left column slows down (125, 150, 175, 200, 300, 400 and
/// 500 % slower), the right column speeds up (the same, faster), and the
/// button in the middle is the tempo (100 %). The chosen speed is
/// highlighted. Play closes the dialog and starts playback via
/// [onPlay]; the chosen speed is kept, so the dialog opens at the same
/// value next time.
///
/// Tapping a speed only changes this dialog (fast); the composition
/// gets the new speed once, when the dialog closes (Play or Close).
///
/// Built with the app's common design (see app_style.dart).
void scrollSpeedDialog(
    BuildContext context,
    CompositionController controller, {
      required VoidCallback onPlay,
    }) {
  int level = controller.playbackSpeedLevel;

  showDialog(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Widget speedButton(int l) {
            final percent = CompositionController.percentForLevel(l);
            return Padding(
              // (tight, so the 7 speeds of a column fit on the screen)
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: AppChoice(
                '$percent %',
                width: 130,
                selected: l == level,
                onTap: () => setState(() => level = l),
              ),
            );
          }

          Widget column(String label, List<Widget> buttons) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(label, style: AppStyle.small),
              const SizedBox(height: 6),
              ...buttons,
            ],
          );

          return AppDialog(
            title: 'Set Scroll Speed',
            content: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                column('Slower', [
                  for (int l = -1;
                  l >= CompositionController.minPlaybackSpeedLevel;
                  l--)
                    speedButton(l),
                ]),
                const SizedBox(width: 16),
                column('Tempo', [speedButton(0)]),
                const SizedBox(width: 16),
                column('Faster', [
                  for (int l = 1;
                  l <= CompositionController.maxPlaybackSpeedLevel;
                  l++)
                    speedButton(l),
                ]),
              ],
            ),
            actions: [
              AppButton(
                'Close',
                kind: AppButtonKind.secondary,
                onPressed: () {
                  Navigator.pop(dialogContext);
                  controller.setPlaybackSpeedLevel(level);
                },
              ),
              AppButton(
                'Play',
                kind: AppButtonKind.primary,
                icon: Icons.play_arrow,
                onPressed: () {
                  Navigator.pop(dialogContext);
                  controller.setPlaybackSpeedLevel(level);
                  onPlay();
                },
              ),
            ],
          );
        },
      );
    },
  );
}
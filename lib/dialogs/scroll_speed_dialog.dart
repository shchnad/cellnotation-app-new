import 'package:flutter/material.dart';
import '../controllers/composition_controller.dart';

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
            final selected = l == level;
            final percent = CompositionController.percentForLevel(l);
            return Padding(
              // (tight, so the 7 speeds of a column fit on the screen)
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: SizedBox(
                width: 130,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: selected ? Colors.blue : Colors.white,
                    side: const BorderSide(color: Colors.blue, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 6),
                  ),
                  onPressed: () => setState(() => level = l),
                  child: Text(
                    '$percent %',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: selected ? Colors.white : Colors.blue,
                    ),
                  ),
                ),
              ),
            );
          }

          const labelStyle = TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          );

          return AlertDialog(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            title: const Center(
              child: Text(
                "Set Scroll Speed",
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            content: SingleChildScrollView(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // SLOWER
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Slower', style: labelStyle),
                      const SizedBox(height: 6),
                      for (int l = -1;
                      l >= CompositionController.minPlaybackSpeedLevel;
                      l--)
                        speedButton(l),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // TEMPO (reset)
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Tempo', style: labelStyle),
                      const SizedBox(height: 6),
                      speedButton(0),
                    ],
                  ),
                  const SizedBox(width: 16),
                  // FASTER
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Faster', style: labelStyle),
                      const SizedBox(height: 6),
                      for (int l = 1;
                      l <= CompositionController.maxPlaybackSpeedLevel;
                      l++)
                        speedButton(l),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              const Divider(thickness: 1.0),
              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      controller.setPlaybackSpeedLevel(level);
                    },
                    child: const Text(
                      "Close",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      controller.setPlaybackSpeedLevel(level);
                      onPlay();
                    },
                    child: const Text(
                      "Play",
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
}
import 'package:flutter/material.dart';
import '../controllers/composition_controller.dart';
import '../enums/tempo.dart';
import '../models/tempo_event.dart';
import '../utils/app_style.dart';

void tempoDialog(
    BuildContext context,
    CompositionController controller,
    int tick,
    ) {
  showDialog(
    context: context,
    builder: (_) {
      final screen = MediaQuery.of(context).size;

      // A tempo change placed exactly at this tick, if any.
      TempoEvent? currentEvent;

      for (final event in controller.timeline.tempoEvents) {
        if (event.tick == tick) {
          currentEvent = event;
          break;
        }
      }

      // The tempo actually playing at this tick — the change placed
      // here, or else the latest one before it. Its pill is blue.
      final Tempo? currentTempo =
          currentEvent?.tempo ?? controller.getActiveTempoAtTick(tick)?.tempo;

      return AppDialog(
        title: 'Select Tempo',
        width: screen.width * 0.75,
        content: GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 3.2,
          children: Tempo.values.map((tempo) {
            final selected = currentTempo == tempo;
            return ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: selected ? AppStyle.primary : AppStyle.pill,
                foregroundColor: selected ? Colors.white : AppStyle.text,
                elevation: 0,
                shape: const StadiumBorder(),
                minimumSize: const Size(0, 44),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                textStyle: AppStyle.bodyBold,
              ),
              onPressed: () {
                controller.updateTempoEvent(tick, tempo);
                Navigator.pop(context);
              },
              // Shrinks a long name to fit its pill instead of wrapping.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(tempo.label),
              ),
            );
          }).toList(),
        ),
        // No Delete button: a tempo must always be chosen. To change
        // it, simply tap another tempo.
        actions: [
          AppButton(
            'Close',
            kind: AppButtonKind.secondary,
            onPressed: () => Navigator.pop(context),
          ),
        ],
      );
    },
  );
}
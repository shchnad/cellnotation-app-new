import 'package:flutter/material.dart';
import '../controllers/composition_controller.dart';
import '../enums/note_duration.dart';
import '../utils/app_style.dart';

/// Select Duration (for newly entered notes), in the app's common
/// design (see app_style.dart): the durations are pills, three per row
/// (the current one blue); tapping one sets it and closes the dialog.
void globalDurationDialog(
    BuildContext context,
    CompositionController controller,
    ) {
  showDialog(
    context: context,
    builder: (_) {
      return AppDialog(
        title: 'Select Duration',
        width: 400,
        content: Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final d in NoteDuration.values)
              SizedBox(
                height: 60,
                child: AppChoice(
                  d.label,
                  width: 124,
                  selected: controller.currentDuration == d,
                  onTap: () {
                    controller.setDuration(d);
                    Navigator.pop(context);
                  },
                ),
              ),
          ],
        ),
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
import 'package:flutter/material.dart';
import 'package:music_composer/dialogs/scale_dialog.dart';
import 'package:music_composer/utils/scale_resolver.dart';

import '../controllers/composition_controller.dart';

import '../models/composition.dart';
import '../models/time_signature.dart';

import '../enums/note_duration.dart';

import '../utils/app_style.dart';
import '../utils/default_values.dart';
import 'simple_message_dialog.dart';
import 'note_values_dialog.dart';

/// Add Measures — in the app's common design (see app_style.dart):
/// big blue title, every choice a rounded grey field with its label
/// above, Close (outlined) and Add (blue) at the bottom.
class AddMeasuresDialog extends StatefulWidget {
  final Composition targetComposition;
  final CompositionController controller;
  final VoidCallback onMeasuresAppended;

  const AddMeasuresDialog({
    super.key,
    required this.targetComposition,
    required this.controller,
    required this.onMeasuresAppended,
  });

  @override
  State<AddMeasuresDialog> createState() => _AddMeasuresDialogState();
}

class _AddMeasuresDialogState extends State<AddMeasuresDialog> {
  final _formKey = GlobalKey<FormState>();

  final _measuresController =
  TextEditingController(text: DefaultValues.defaultNumberOfMeasures);

  int _beatsPerMeasure = DefaultValues.defaultBeatsPerMeasure;

  NoteDuration _selectedBeatUnit = DefaultValues.defaultDuration;

  late String _selectedScale;

  @override
  void initState() {
    super.initState();

    if (widget.controller.measures.isNotEmpty) {
      _selectedScale = ScaleResolver.normalizeScaleName(
        widget.controller.measures.last.scaleName,
      );
    } else {
      _selectedScale = ScaleResolver.normalizeScaleName(DefaultValues.scale);
    }
  }

  @override
  void dispose() {
    _measuresController.dispose();
    super.dispose();
  }

  /// A small label above a field.
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 6),
    child: Text(text, style: AppStyle.small),
  );

  /// A rounded grey field showing [valueText] (in the app blue) that
  /// opens a picker when tapped.
  Widget _selectionField({
    required String valueText,
    IconData? icon,
    required VoidCallback onTap,
    bool centered = false,
  }) {
    return Material(
      color: AppStyle.pill,
      borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
        onTap: () {
          FocusScope.of(context).unfocus();
          onTap();
        },
        child: Container(
          height: AppStyle.buttonHeight,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 26, color: AppStyle.textSoft),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  valueText,
                  textAlign: centered ? TextAlign.center : TextAlign.start,
                  style: AppStyle.valueStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(Icons.arrow_drop_down, color: AppStyle.primary),
            ],
          ),
        ),
      ),
    );
  }

  void _add() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final count = int.parse(_measuresController.text);
    if (count > DefaultValues.maxOfMeasuresToAddAtOnce) {
      simpleMessageDialog(
        context,
        'Invalid input',
        'You cannot create more than ${DefaultValues.maxOfMeasuresToAddAtOnce} measures at once.',
      );
      return;
    }

    for (int i = 0; i < count; i++) {
      widget.controller.addMeasure(
        TimeSignature(
          beats: _beatsPerMeasure,
          beatDuration: _selectedBeatUnit,
        ),
        _selectedScale,
      );
    }
    widget.onMeasuresAppended();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    // _selectedScale is normalized to "<root> <mode>" the moment it's
    // set (see initState / scaleDialog callback), so it's already the
    // display format we want here.
    final scaleDisplayLabel = _selectedScale;

    // No alignment: the dialog opens in the middle of the screen and
    // rises above the keyboard when the number is typed.
    return SafeArea(
      child: AppDialog(
        title: 'Add Measures',
        width: (MediaQuery.of(context).size.width * .35).clamp(320.0, 520.0),
        content: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // SCALE
              _label('Scale'),
              _selectionField(
                valueText: scaleDisplayLabel,
                icon: Icons.music_note,
                onTap: () {
                  scaleDialog(
                    context: context,
                    controller: widget.controller,
                    currentScale: _selectedScale,
                    onSelected: (scale) {
                      setState(() {
                        _selectedScale = scale;
                      });
                    },
                  );
                },
              ),

              const SizedBox(height: AppStyle.gap + 4),

              // TIME SIGNATURE — beats per measure and beat duration
              _label('Time Signature'),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: AppStyle.buttonHeight,
                      child: DropdownButtonFormField<int>(
                        value: _beatsPerMeasure,
                        isExpanded: true,
                        borderRadius:
                        BorderRadius.circular(AppStyle.fieldRadius),
                        dropdownColor: Colors.white,
                        iconEnabledColor: AppStyle.primary,
                        // Filled, rounded, no lines — from the app theme.
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        items: DefaultValues.possibleNumberOfBeatsInMeasure
                            .map((b) {
                          return DropdownMenuItem<int>(
                            value: b,
                            child: Center(
                              child: Text('$b', style: AppStyle.valueStyle),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _beatsPerMeasure = value!;
                          });
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('×', style: AppStyle.bodyBold),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _selectionField(
                      valueText: _selectedBeatUnit.label,
                      centered: true,
                      onTap: () {
                        noteValuesDialog<NoteDuration>(
                          allowToCloseNextWindow: false,
                          context: context,
                          title: 'Beat Duration',
                          currentValue: _selectedBeatUnit,
                          values: NoteDuration.values,
                          labelBuilder: (d) => d.label,
                          numberOfColumns: 3,
                          onSelected: (duration) {
                            setState(() {
                              _selectedBeatUnit = duration;
                            });
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppStyle.gap + 4),

              // HOW MANY
              _label('Measures to Add'),
              TextFormField(
                textAlign: TextAlign.center,
                controller: _measuresController,
                style: AppStyle.valueStyle,
                keyboardType: TextInputType.number,
                // Filled, rounded, no lines — from the app theme.
                decoration: const InputDecoration(),
                validator: (value) {
                  final n = int.tryParse(value ?? '');
                  if (n == null || n <= 0) {
                    return 'Enter number';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          AppButton(
            'Close',
            kind: AppButtonKind.secondary,
            onPressed: () => Navigator.pop(context),
          ),
          AppButton(
            'Add',
            kind: AppButtonKind.primary,
            onPressed: _add,
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/composition.dart';
import '../models/timeline.dart';
import '../models/measure.dart';
import '../models/note.dart';
import '../enums/music_style.dart';
import '../enums/instrument.dart';
import '../utils/app_style.dart';
import '../utils/default_values.dart';
import 'note_values_dialog.dart';
import '../widgets/complexity_selector.dart';

import 'package:firebase_auth/firebase_auth.dart';

/// The height of the content of the New Composition dialog and the
/// Profile panel — the same for both, so they are the same size.
const double kDialogContentHeight = 360;

/// Turns everything typed into capital letters (title, composer).
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) => newValue.copyWith(text: newValue.text.toUpperCase());
}

/// Create Composition — in the app's common design (see
/// app_style.dart), the same layout as Edit Composition Data: rounded
/// grey fields with their labels above, the level, the Cloud Library
/// switch, and Close (outlined) / Create (blue) at the bottom.
class NewCompositionDialog extends StatefulWidget {
  final Function(Composition) onCompositionCreated;

  const NewCompositionDialog({super.key, required this.onCompositionCreated});

  @override
  State<NewCompositionDialog> createState() => _NewCompositionDialogState();
}

class _NewCompositionDialogState extends State<NewCompositionDialog> {
  final currentUserId = FirebaseAuth.instance.currentUser!.uid;

  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController(
    text: DefaultValues.title.toUpperCase(),
  );
  final _composerController = TextEditingController(
    text: DefaultValues.composer.toUpperCase(),
  );

  MusicStyle _selectedStyle = DefaultValues.style;
  Instrument _selectedInstrument = DefaultValues.instrument;
  bool _isPublic = false;
  int _complexity = 1;

  @override
  void dispose() {
    _titleController.dispose();
    _composerController.dispose();
    super.dispose();
  }

  /// A small label above a field.
  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(left: 6, bottom: 6),
    child: Text(text, style: AppStyle.small),
  );

  /// A rounded grey text field in capital letters, with [label] above.
  Widget _textField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _label(label),
        TextFormField(
          controller: controller,
          // Always in capital letters.
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [UpperCaseTextFormatter()],
          style: AppStyle.valueStyle,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, size: 26, color: AppStyle.textSoft),
            errorStyle: AppStyle.small.copyWith(color: AppStyle.danger),
          ),
          validator: (value) =>
          value == null || value.trim().isEmpty ? 'Required' : null,
        ),
      ],
    );
  }

  /// A rounded grey field showing [valueText] (in the app blue) that
  /// opens a picker when tapped, with [label] above.
  Widget _selectionField({
    required String label,
    required String valueText,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _label(label),
        Material(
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
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(icon, size: 26, color: AppStyle.textSoft),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      valueText,
                      style: AppStyle.valueStyle,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: AppStyle.primary),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _create() {
    if (!_formKey.currentState!.validate()) return;
    final baseComposition = Composition(
      title: _titleController.text.trim(),
      composer: _composerController.text.trim(),
      style: _selectedStyle.label,
      instrument: _selectedInstrument.label,
      userId: currentUserId,
      numberOfOctaves: 8,
      scaleName: DefaultValues.scale,
      isPublic: _isPublic,
      complexity: _complexity,
      timeline: Timeline(measures: <Measure>[]),
      notes: <Note>[],
    );
    Navigator.pop(context);
    widget.onCompositionCreated(baseComposition);
  }

  @override
  Widget build(BuildContext context) {
    // In the middle of the screen. When the keyboard comes up, the
    // dialog moves up above it and its content scrolls, so everything
    // stays reachable. The same width as the Profile panel.
    return AppDialog(
      title: 'Create Composition',
      width: (MediaQuery.of(context).size.width - 48).clamp(0.0, 560.0),
      content: Container(
        constraints: const BoxConstraints(minHeight: kDialogContentHeight),
        alignment: Alignment.topCenter,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _textField(
                          label: 'Composition Title',
                          controller: _titleController,
                          icon: Icons.title,
                        ),
                        const SizedBox(height: AppStyle.gap + 4),
                        _textField(
                          label: 'Composer',
                          controller: _composerController,
                          icon: Icons.person,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _selectionField(
                          label: 'Musical Style',
                          valueText: _selectedStyle.label,
                          icon: Icons.palette,
                          onTap: () {
                            noteValuesDialog<MusicStyle>(
                              context: context,
                              allowToCloseNextWindow: false,
                              title: 'Select Style',
                              currentValue: _selectedStyle,
                              values: MusicStyle.values,
                              labelBuilder: (s) => s.label,
                              numberOfColumns: 3,
                              onSelected: (style) =>
                                  setState(() => _selectedStyle = style),
                            );
                          },
                        ),
                        const SizedBox(height: AppStyle.gap + 4),
                        _selectionField(
                          label: 'Target Instrument',
                          valueText: _selectedInstrument.label,
                          icon: Icons.piano,
                          onTap: () {
                            noteValuesDialog<Instrument>(
                              context: context,
                              allowToCloseNextWindow: false,
                              title: 'Select Instrument',
                              currentValue: _selectedInstrument,
                              values: Instrument.values,
                              labelBuilder: (i) => i.label,
                              numberOfColumns: 3,
                              onSelected: (inst) =>
                                  setState(() => _selectedInstrument = inst),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppStyle.gap + 4),
              ComplexitySelector(
                value: _complexity,
                color: AppStyle.primary,
                onChanged: (level) => setState(() => _complexity = level),
              ),
              const SizedBox(height: AppStyle.gap),
              // CLOUD LIBRARY — on a light grey card.
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppStyle.pill,
                  borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.public,
                      size: 26,
                      color: AppStyle.textSoft,
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Visible to all users in Cloud Library',
                        style: AppStyle.body,
                      ),
                    ),
                    Switch(
                      value: _isPublic,
                      activeColor: Colors.white,
                      activeTrackColor: AppStyle.primary,
                      onChanged: (value) => setState(() => _isPublic = value),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        AppButton(
          'Close',
          kind: AppButtonKind.secondary,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton('Create', kind: AppButtonKind.primary, onPressed: _create),
      ],
    );
  }
}
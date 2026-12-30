import 'package:flutter/material.dart';
import '../controllers/composition_controller.dart';
import '../models/composition.dart';
import '../enums/music_style.dart';
import '../enums/instrument.dart';
import '../utils/app_style.dart';
import 'confirm_delete_dialog.dart';
import 'note_values_dialog.dart';
import '../widgets/complexity_selector.dart';
import 'new_composition_dialog.dart'
    show kDialogContentHeight, UpperCaseTextFormatter;

/// Edit Composition Data — in the app's common design (see
/// app_style.dart): big blue title, rounded grey fields with their
/// labels above, the level, the Cloud Library switch, and Delete (light
/// red), Close (outlined) and Save (blue) at the bottom.
class EditCompositionDialog extends StatefulWidget {
  final Composition composition;
  final ValueChanged<Composition> onSaved;
  final VoidCallback? onDelete;
  final bool allowDelete;

  const EditCompositionDialog({
    super.key,
    required this.composition,
    required this.onSaved,
    this.onDelete,
    required this.allowDelete,
  });

  @override
  State<EditCompositionDialog> createState() => _EditCompositionDialogState();
}

class _EditCompositionDialogState extends State<EditCompositionDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _composerController;

  late MusicStyle _selectedStyle;
  late Instrument _selectedInstrument;
  late bool _isPublic;
  late int _complexity;

  @override
  void initState() {
    super.initState();
    _titleController =
        TextEditingController(text: widget.composition.title.toUpperCase());
    _composerController =
        TextEditingController(text: widget.composition.composer.toUpperCase());

    // The composition stores style/instrument as label strings, so we
    // resolve back to the matching enum value (falling back to "any"
    // if the stored label doesn't match anything, just in case).
    _selectedStyle = MusicStyle.values.firstWhere(
          (s) => s.label == widget.composition.style,
      orElse: () => MusicStyle.any,
    );
    _selectedInstrument = Instrument.values.firstWhere(
          (i) => i.label == widget.composition.instrument,
      orElse: () => Instrument.any,
    );
    _isPublic = widget.composition.isPublic;
    _complexity = widget.composition.complexity;
  }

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

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final updated = widget.composition.copyWith(
      title: _titleController.text.trim(),
      composer: _composerController.text.trim(),
      style: _selectedStyle.label,
      instrument: _selectedInstrument.label,
      isPublic: _isPublic,
      complexity: _complexity,
      editedAt: DateTime.now(),
    );
    Navigator.pop(context);
    widget.onSaved(updated);
  }

  @override
  Widget build(BuildContext context) {
    // In the middle of the screen, moving up above the keyboard — like
    // the New Composition dialog. The same size as the New Composition
    // dialog and the Profile.
    return AppDialog(
      title: 'Edit Composition Data',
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
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: AppStyle.pill,
                  borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.public, size: 26, color: AppStyle.textSoft),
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
        if (widget.onDelete != null && widget.allowDelete)
          AppButton(
            'Delete',
            kind: AppButtonKind.danger,
            onPressed: () => confirmDeleteCompositionDialog(
              context,
              title: widget.composition.title,
              onDelete: () {
                Navigator.pop(context);
                widget.onDelete?.call();
              },
            ),
          ),
        AppButton(
          'Close',
          kind: AppButtonKind.secondary,
          onPressed: () => Navigator.pop(context),
        ),
        AppButton(
          'Save',
          kind: AppButtonKind.primary,
          onPressed: _save,
        ),
      ],
    );
  }
}
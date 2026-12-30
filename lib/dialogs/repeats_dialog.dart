import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../utils/app_style.dart';

/// The colour of repeats (reprise) in the app: the same green as the
/// reprise signs on the grid (used for the repeat icons in the list).
const Color _green = AppStyle.green;

/// Repeats (reprises). Four kinds can be set:
///  1. Simple reprise — 𝄆 … 𝄇 around a range of measures.
///  2. Reprise with voltas — 𝄆 … volta 1 𝄇, then volta 2.
///  3. D.S. al Fine — 𝄋 Segno, Fine and D.S. al Fine.
///  4. D.S. al Coda — 𝄋 Segno, To Coda, D.S. al Coda and Coda.
///
/// In edit mode only the signs are shown. In playback mode (Scroll
/// Lock on) the repeated measures are inserted as temporary copies with
/// green numbers, and removed again when going back to edit mode.
///
/// In the app's common design (see app_style.dart): the kinds of
/// repeat are pills (the chosen one blue), measure numbers rounded grey
/// fields, the repeats already set grey cards, Close (outlined) and Add
/// (blue) at the bottom.
Future<void> repeatsDialog(BuildContext context, CompositionController controller) {
  return showDialog(
    context: context,
    builder: (_) => _RepeatsDialog(controller: controller),
  );
}

class _RepeatsDialog extends StatefulWidget {
  final CompositionController controller;
  const _RepeatsDialog({required this.controller});

  @override
  State<_RepeatsDialog> createState() => _RepeatsDialogState();
}

/// One measure-number box of the dialog.
class _Field {
  final String label;
  final TextEditingController text = TextEditingController();
  _Field(this.label);

  /// The 0-based measure position typed (null when empty or not a number).
  int? get index {
    final n = int.tryParse(text.text.trim());
    return n == null ? null : n - 1;
  }
}

class _RepeatsDialogState extends State<_RepeatsDialog> {
  CompositionController get c => widget.controller;

  RepriseType _type = RepriseType.simple;

  final _simple = [_Field('Start measure'), _Field('End measure')];
  final _voltas = [
    _Field('Start measure'),
    _Field('start'),
    _Field('end'),
    _Field('start'),
    _Field('end'),
  ];
  final _segnoFine = [
    _Field('𝄋 or "Segno" is on measure number'),
    _Field('"Fine" is on measure number'),
    _Field('"D.S. al Fine" is on measure number'),
  ];
  final _segnoCoda = [
    _Field('𝄋 or "Segno" is on measure number'),
    _Field('"To Coda" or "Da Coda" is on measure number'),
    _Field('"D.S. al Coda" is on measure number'),
    _Field('"Coda" is on measure number'),
  ];

  List<_Field> get _fields {
    switch (_type) {
      case RepriseType.simple:
        return _simple;
      case RepriseType.voltas:
        return _voltas;
      case RepriseType.segnoFine:
        return _segnoFine;
      case RepriseType.segnoCoda:
        return _segnoCoda;
    }
  }

  @override
  void initState() {
    super.initState();
    // Start from the measure the person last tapped.
    final n = c.measures.length;
    final selected = (c.selectedMeasureIndex.clamp(0, n > 0 ? n - 1 : 0) + 1).toString();
    _simple[0].text.text = selected;
    _voltas[0].text.text = selected;
    // Volta 2 starts right after volta 1 — filled in automatically.
    _voltas[2].text.addListener(() {
      final i = _voltas[2].index;
      if (i != null) _voltas[3].text.text = '${i + 2}';
    });
    _segnoCoda[2].text.addListener(() {
      final i = _segnoCoda[2].index;
      if (i != null && _segnoCoda[3].text.text.isEmpty) {
        _segnoCoda[3].text.text = '${i + 2}';
      }
    });
  }

  @override
  void dispose() {
    for (final f in [..._simple, ..._voltas, ..._segnoFine, ..._segnoCoda]) {
      f.text.dispose();
    }
    super.dispose();
  }

  String _typeName(RepriseType t) {
    switch (t) {
      case RepriseType.simple:
        return 'Simple reprise  𝄆 𝄇';
      case RepriseType.voltas:
        return 'Reprise with voltas  1. 2.';
      case RepriseType.segnoFine:
        return 'Reprise 𝄋 Segno al Fine';
      case RepriseType.segnoCoda:
        return 'Reprise 𝄋 Segno al Coda';
    }
  }

  String _describe(Reprise r) {
    String m(int? i) => i == null ? '?' : '${i + 1}';
    switch (r.type) {
      case RepriseType.simple:
        return 'Measures ${m(r.start)}–${m(r.end)}';
      case RepriseType.voltas:
        return 'Measures ${m(r.start)}–${m(r.end)}, volta 1: '
            '${m(r.volta1Start)}–${m(r.end)}, volta 2: '
            '${(r.end ?? 0) + 2}–${m(r.volta2End)}';
      case RepriseType.segnoFine:
        return 'Segno ${m(r.segno)}, Fine ${m(r.fine)}, D.S. ${m(r.dalSegno)}';
      case RepriseType.segnoCoda:
        return 'Segno ${m(r.segno)}, To Coda ${m(r.toCoda)}, '
            'D.S. ${m(r.dalSegno)}, Coda ${m(r.coda)}';
    }
  }

  void _add() {
    final values = [for (final f in _fields) f.index];
    if (values.any((v) => v == null)) {
      _message('Fill in every measure number.');
      return;
    }
    final v = values.cast<int>();
    String? error;
    switch (_type) {
      case RepriseType.simple:
        error = c.addSimpleReprise(v[0], v[1]);
        break;
      case RepriseType.voltas:
        error = c.addVoltaReprise(v[0], v[1], v[2], v[3], v[4]);
        break;
      case RepriseType.segnoFine:
        error = c.addSegnoFine(v[0], v[1], v[2]);
        break;
      case RepriseType.segnoCoda:
        error = c.addSegnoCoda(v[0], v[1], v[2], v[3]);
        break;
    }
    if (error != null) {
      _message(error);
      return;
    }
    setState(() {
      for (final f in _fields) {
        f.text.clear();
      }
    });
  }

  void _message(String text) => showAppMessage(context, text);

  /// One measure-number box; [label] (e.g. "start") stays shown above
  /// the number.
  Widget _box(_Field f, {String? label}) {
    return SizedBox(
      width: 110,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(label, style: AppStyle.small),
            ),
          TextField(
            controller: f.text,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: AppStyle.valueStyle,
            // Filled, rounded, no lines — from the app theme.
            decoration: const InputDecoration(),
          ),
        ],
      ),
    );
  }

  /// A volta on one row: its name, then a start box and an end box.
  Widget _rangeRow(String name, _Field start, _Field end) {
    return Padding(
      padding: const EdgeInsets.only(top: 14, bottom: 5),
      child: Row(
        children: [
          Expanded(
            child: Text(name, style: AppStyle.body),
          ),
          _box(start, label: 'start'),
          const SizedBox(width: 12),
          _box(end, label: 'end'),
        ],
      ),
    );
  }

  Widget _numberField(_Field f) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(f.label, style: AppStyle.body)),
          _box(f),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locked = c.playbackExpanded;
    final existing = locked ? const <Reprise>[] : c.reprises;
    return AppDialog(
      alignment: Alignment.topCenter,
      title: 'Repeats',
      width: MediaQuery.of(context).size.width * 0.70,
      content: locked
          ? const Text(
        'Repeats can be set in edit mode only. Turn off Scroll '
            'Lock first — the repeated measures added for playback '
            'are then removed and the signs come back.',
        textAlign: TextAlign.center,
        style: AppStyle.body,
      )
          : Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'The composition has ${c.measures.length} '
                'measure${c.measures.length == 1 ? '' : 's'}.',
            textAlign: TextAlign.center,
            style: AppStyle.small,
          ),
          const SizedBox(height: 12),
          // Repeats already set — one grey card each.
          if (existing.isEmpty)
            const Text(
              'No repeats set yet.',
              textAlign: TextAlign.center,
              style: AppStyle.small,
            )
          else
            for (final r in existing)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                decoration: BoxDecoration(
                  color: AppStyle.pill,
                  borderRadius:
                  BorderRadius.circular(AppStyle.fieldRadius),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.repeat, color: _green, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_typeName(r.type),
                              style: AppStyle.bodyBold),
                          Text(_describe(r), style: AppStyle.valueStyle),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: AppStyle.danger, size: 30),
                      tooltip: 'Remove',
                      onPressed: () => setState(() => c.removeReprise(r)),
                    ),
                  ],
                ),
              ),
          const Divider(height: 28),
          const Text('Add a repeat', style: AppStyle.bodyBold),
          const SizedBox(height: 8),
          // The kind of repeat: pills, the chosen one blue.
          for (final t in RepriseType.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: SizedBox(
                height: 56,
                child: AppChoice(
                  _typeName(t),
                  selected: t == _type,
                  onTap: () => setState(() => _type = t),
                ),
              ),
            ),
          const SizedBox(height: 8),
          if (_type == RepriseType.voltas) ...[
            _numberField(_voltas[0]),
            _rangeRow('Volta 1', _voltas[1], _voltas[2]),
            _rangeRow('Volta 2', _voltas[3], _voltas[4]),
          ] else
            for (final f in _fields) _numberField(f),
          const SizedBox(height: 10),
          const Text(
            'Measure numbers as shown on the grid. The repeated '
                'measures are added only while playing (Scroll Lock on), '
                'with green numbers.',
            textAlign: TextAlign.center,
            style: AppStyle.small,
          ),
        ],
      ),
      actions: [
        AppButton(
          'Close',
          kind: AppButtonKind.secondary,
          onPressed: () => Navigator.pop(context),
        ),
        if (!locked)
          AppButton(
            'Add',
            kind: AppButtonKind.primary,
            onPressed: _add,
          ),
      ],
    );
  }
}
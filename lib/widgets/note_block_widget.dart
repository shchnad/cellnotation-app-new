import 'dart:math';

import 'package:flutter/material.dart';

import '../controllers/composition_controller.dart';
import '../dialogs/edit_measure_beat_dialog.dart';
import '../dialogs/note_dialog.dart';
import '../enums/accidental.dart';
import '../enums/articulation.dart';
import '../enums/hand.dart';
import '../models/note.dart';
import '../utils/app_colors.dart';
import '../utils/app_style.dart';

// Height of the strip reserved above each note for drawing staccato /
// tenuto / marcato / accent marks.
const double _articulationMarkHeight = 12.0;

// "Show alterations" mode colours, one per kind of alteration:
// sharp light red, double sharp bright red, flat light yellow,
// double flat bright yellow. A natural gets neutral grey, so it
// stands out from the plain hand colour without being mistaken for
// a sharp or a flat.
Color _alterationColor(Accidental accidental) => switch (accidental) {
  Accidental.sharp => const Color(0xFFFF9E9E), // light red
  Accidental.doubleSharp => const Color(0xFFFF1A1A), // bright red
  Accidental.flat => const Color(0xFFFFF59D), // light yellow
  Accidental.doubleFlat => const Color(0xFFFFE000), // bright yellow
  Accidental.natural => const Color(0xFFBDBDBD), // grey
};

// Width of the grid-coloured strip at the right end of every note,
// which shows where the note ends (see noteContainer in build).
const double _noteEndSeparatorWidth = 2.5;

// Height of the strip reserved below each note for the playing
// technique abbreviation.
const double _techniqueHeight = 26.0;

// CompositionController.gridFontSize — shared, toggleable font size
// for every grid annotation label (see the same pattern used for
// _fingerTextStyle below, and every label style in grid_widget.dart).
// Color flips red -> yellow in dark mode via AppColors.redMark.
TextStyle _techniqueTextStyle(double fontSize, bool isDarkMode) => TextStyle(
  color: AppColors.redMark(isDarkMode),
  fontSize: fontSize,
  fontWeight: FontWeight.bold,
  // fontStyle: FontStyle.italic,
);

// Height of the strip reserved above each note for the finger number.
const double _fingerHeight = 26.0;

// CompositionController.gridFontSize — shared, toggleable font size
// for every grid annotation label (finger number, time signature,
// pedal, dynamic, tempo, scale name, measure number). See
// grid_widget.dart for the others.
//
// Each hand's finger numbers have their own color: in light mode green
// (right hand), blue (left hand) and red (additional hand); in dark
// mode light green, light blue and orange.
TextStyle _fingerTextStyle(double fontSize, bool isDarkMode, Hand hand) =>
    TextStyle(
      color: _fingerColor(hand, isDarkMode),
      fontSize: fontSize,
      fontWeight: FontWeight.bold,
    );

Color _fingerColor(Hand hand, bool isDarkMode) {
  switch (hand) {
    case Hand.right:
      return isDarkMode ? Colors.lightGreenAccent : AppStyle.green;
    case Hand.left:
      return isDarkMode ? Colors.lightBlueAccent : AppStyle.primary;
    case Hand.additional:
      return isDarkMode ? Colors.orange : Colors.red;
  }
}

// NOTE: ornaments are no longer drawn as a sign/symbol above the note.
// When a note carries an ornament, CompositionController.displayNotes
// always expands it into its short "ghost" sequence of shifted-pitch
// notes (see that getter) — that sequence IS the ornament's entire
// presentation now. Accordingly, the ornament sign/symbol strip
// (previously reserved via an "ornament space" above the finger
// number) and the custom painter that drew mordent/turn/tremolo
// symbols have been removed from this widget.


// Articulations that get a drawn symbol above the note (as opposed to
// the border-based treatment used for legato / sforzando).
bool _hasDrawnMark(Articulation? articulation) {
  switch (articulation) {
    case Articulation.staccato:
    case Articulation.tenuto:
    case Articulation.marcato:
    case Articulation.accent:
      return true;
    default:
      return false;
  }
}

class NoteBlockWidget extends StatefulWidget {
  final Note note;
  final double pixelsPerTick;
  final double cellHeight;
  final CompositionController controller;

  /// True for a display-only "ghost" note produced by
  /// CompositionController.displayNotes when expanding an ornament —
  /// never actually in controller.notes. A ghost's `note.row` is
  /// always the underlying real note's own UNCHANGED row (no walking
  /// baked in); this widget always walks `note.row` plus
  /// `ornamentShift` to the genuinely different row the ghost
  /// actually displays on (see the pitch/row computation in build()),
  /// regardless of the compensated-notation toggle. Ghosts never show
  /// an ornament sign of their own (ornaments no longer draw a sign
  /// at all — the ghost sequence's shifted pitches ARE the ornament's
  /// presentation).
  final bool isCompensatedGhost;

  /// Whether this block responds to taps/drags/long-press/double-tap
  /// at all. False for every ghost in an ornament's sequence except
  /// the one covering the longest slice of the original note's
  /// duration — see CompositionController.displayNotes. Always true
  /// for ordinary (non-ghost) notes.
  final bool isClickable;

  /// The real note that a tap/drag on this block should actually
  /// edit. Defaults to [note] itself. For the one clickable ghost in
  /// an ornament's sequence, this is the real underlying note (which
  /// still carries the ornament) rather than that ghost's own
  /// synthetic copy — edits to the synthetic copy would silently go
  /// nowhere, since it isn't in controller.notes.
  final Note? interactionNote;

  /// For a ghost only: the RAW semitone shift from its ornament's
  /// shiftMap entry (0 for the ornament's own unaltered/base-pitch
  /// ghosts, and for every non-ghost note). [note]'s own row is
  /// always the underlying note's UNCHANGED row. build() branches on
  /// whether this is 0: a shift of 0 means this ghost IS the note's
  /// own actual pitch, so it renders exactly like the real note would
  /// (via [interactionNote], respecting
  /// [CompositionController.showCompensatedNotation] and the note's
  /// own accidental, same as an ordinary note); a nonzero shift walks
  /// (via [CompositionController.getOrnamentGhostDisplay], which
  /// starts from the note's own ACTUAL pitch — accidental included —
  /// not the bare scale degree) to a genuinely different row
  /// regardless of that toggle — e.g. pitch "3" shifted by a semitone
  /// below shows as "2+" on the row below, not "3-" on the same row.
  final int ornamentShift;

  // Whether playback is currently active, and what to call if this
  // note is tapped while it is — same interception as the empty-grid
  // background's own GestureDetector (see GridWidget), so tapping
  // directly ON a note during playback also pauses it instead of
  // opening the note's edit dialog.
  final bool isPlaying;
  final VoidCallback? onTapWhilePlaying;

  const NoteBlockWidget({
    super.key,
    required this.note,
    required this.pixelsPerTick,
    required this.cellHeight,
    required this.controller,
    this.isCompensatedGhost = false,
    this.isClickable = true,
    this.interactionNote,
    this.ornamentShift = 0,
    this.isPlaying = false,
    this.onTapWhilePlaying,
  });

  @override
  State<NoteBlockWidget> createState() => _NoteBlockWidgetState();
}

class _NoteBlockWidgetState extends State<NoteBlockWidget> {
  late int dragStartTick;
  late int dragStartRow;

  late Offset dragStartPosition;

  /// If compensated notation, input lock, or draw mode is on, shows a
  /// message naming which one and returns true so the caller can bail
  /// out — none of them allow editing notes through this widget.
  bool _blockedFromEditing(BuildContext context) {
    if (!widget.controller.editingBlocked) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 2),
        content: Text(
          widget.controller.editingBlockedMessage,
          style: const TextStyle(fontSize: 22),
        ),
      ),
    );
    return true;
  }

  //Articulation borders — only for articulations that don't have their
  //own drawn mark above the note.
  Border? _articulationBorder() {
    switch (widget.note.articulation) {
      case Articulation.sforzando:
        return Border.all(
          color: AppStyle.green,
          width: 3,
        );
      case Articulation.staccato:
      case Articulation.tenuto:
      case Articulation.marcato:
      case Articulation.accent:
      case null:
        return null;
    }
  }

  /// Legato used to be one of the mutually exclusive Articulation
  /// values, drawn as a red bottom border — it's now a separate,
  /// independent flag ([Note.legato]), so a note can be legato AND
  /// carry an articulation (e.g. sforzando) at the same time. This
  /// merges the two: [_articulationBorder]'s border (if any) is kept
  /// on every side except the bottom, which legato — when on —
  /// always claims for its own red border, overriding whatever that
  /// side would otherwise have been.
  Border? _combinedBorder() {
    final articulationBorder = _articulationBorder();
    if (!widget.note.legato) return articulationBorder;

    const legatoBottom = BorderSide(color: Colors.red, width: 3);
    if (articulationBorder == null) {
      return const Border(bottom: legatoBottom);
    }
    return Border(
      top: articulationBorder.top,
      left: articulationBorder.left,
      right: articulationBorder.right,
      bottom: legatoBottom,
    );
  }

  @override
  Widget build(BuildContext context) {

    final note = widget.note;

    final controller = widget.controller;

    final isGhost = widget.isCompensatedGhost;

    // The note that taps/drags on this block should actually mutate.
    // For ordinary notes this is just `note` itself; for the one
    // clickable ghost in an ornament's sequence, the caller passes the
    // real underlying note explicitly (see the class doc above).
    final interactionNote = widget.interactionNote ?? note;

    final String pitch;
    final String accidental;
    // Only ever actually read for a ghost (see the `isGhost ?`
    // ternary building `displayRow` below) — declared as a plain
    // initialized local so it's always unambiguously assigned
    // regardless of which branch runs.
    int ghostWalkedRow = note.row;
    if (isGhost) {
      // `interactionNote` (computed above) is always the REAL
      // underlying note for a ghost now — used here as the source of
      // truth for pitch, not the ghost's own synthetic copy.
      if (widget.ornamentShift == 0) {
        // A shift of 0 means this ghost IS the note's own actual
        // pitch (an ornament's "unaltered" entries — e.g. the notes
        // either side of a mordent's auxiliary) — so it renders
        // EXACTLY like the real note would on its own, respecting
        // the compensated-notation toggle and the note's own
        // accidental, the same as the non-ghost branch below.
        if (controller.showCompensatedNotation) {
          final compensated = controller.getCompensatedDisplay(interactionNote);
          pitch = compensated.label;
          accidental = '';
          ghostWalkedRow = compensated.row;
        } else {
          final measure = controller.getMeasureAtTick(interactionNote.startTick);
          pitch = controller.getPitchNameForRow(interactionNote.row, measure);
          final effectiveAccidental =
          controller.getEffectiveAccidental(interactionNote);
          accidental = effectiveAccidental?.sign ?? '';
          ghostWalkedRow = interactionNote.row;
        }
      } else {
        // A genuinely shifted ornament note ALWAYS shows its shift by
        // moving to a different row (walking) rather than staying on
        // the base note's row with an accidental — this is how
        // mordents/turns/etc. are actually notated: the auxiliary
        // note gets its own staff position, not an accidental glued
        // onto the same line. The walk starts from the real note's
        // OWN ACTUAL pitch (its accidental included, not the bare
        // scale degree — see getOrnamentGhostDisplay), so an ornament
        // on an already-altered note still lands on the musically
        // correct pitch. E.g. a note at pitch "3" with a semitone-
        // below shift shows as "2+" on the row below, not "3-" on the
        // same row. This is independent of the compensated-notation
        // toggle, which only affects the shift==0 case above and
        // ordinary notes (see the else branch below).
        final result = controller.getOrnamentGhostDisplay(
          interactionNote,
          widget.ornamentShift,
        );
        pitch = result.label;
        accidental = '';
        ghostWalkedRow = result.row;
      }
    } else {
      if (note.glissandoSourceId != null) {
        // A glissando run note (see Note.glissandoSourceId) always
        // shows its plain natural degree number with no accidental
        // glyph at all — bypassing getEffectiveAccidental entirely,
        // since that does a per-measure propagation lookup that could
        // otherwise attach some unrelated earlier note's accidental
        // to it. getDisplayPitchLabel already special-cases these
        // notes to return the plain digit regardless of toggle.
        accidental = '';
        pitch = controller.getDisplayPitchLabel(note);
      } else {
        // Under normal notation, show the note's own effective
        // accidental as a separate glyph next to the pitch — "x"
        // included, so a natural note reads literally as e.g. "4+" next
        // to "x". Under compensated notation the sign (if any) is
        // already merged into the single computed word from
        // getDisplayPitchLabel — and a natural collapses everything to
        // a plain digit there — so no separate glyph is drawn in that
        // mode.
        final effectiveAccidental = controller.getEffectiveAccidental(note);
        accidental = controller.showCompensatedNotation
            ? ''
            : (effectiveAccidental?.sign ?? '');
        pitch = controller.getDisplayPitchLabel(note);
      }
    }

    // In edit mode (Easy Read off) an added alteration is shown in
    // parentheses after the pitch, so it can't be mistaken for the
    // scale's own sign: 1(+), 1+(+), 1+(++), 1+(x). Easy Read merges
    // the sign into the pitch and shows no separate glyph.
    final shownAccidental = accidental.isEmpty ? '' : '($accidental)';

    // displayTick: in a split beat (triplet…) the note is shown at the
    // exact position of its column (ticks are rounded to whole 1/64s).
    final startX = controller.displayTick(note.startTick);
    final endX = controller.displayTick(note.startTick + note.durationTicks);
    final left = startX * widget.pixelsPerTick;

    final noteWidth = max((endX - startX) * widget.pixelsPerTick, 8.0);

    final showPitch = noteWidth >= 24;

    // Row 0 is the lowest pitch (octave 0, degree 1) and should render
    // at the BOTTOM of the grid; the highest row should render at the
    // TOP. Since `top` grows downward on screen, we flip the row here
    // so the highest row gets the smallest `top` (top of screen) and
    // row 0 gets the largest `top` (bottom of screen).
    //
    // When compensated notation is on, a note whose accidental doubles
    // up with the scale's own sign displays on the *next* row over
    // (see getCompensatedDisplay) — note.row itself is untouched, this
    // only affects where the block is drawn. Ghost notes always walk
    // to their own genuinely-different row (see the pitch/accidental
    // computation above, and ghostWalkedRow), regardless of the
    // compensated-notation toggle. A glissando run note always renders
    // at its own literal row too — it's never walked/shifted by the
    // compensated-notation toggle, matching how its pitch label
    // ignores the scale entirely (see above).
    final displayRow = isGhost
        ? ghostWalkedRow
        : (note.glissandoSourceId != null
        ? note.row
        : (controller.showCompensatedNotation
        ? controller.getCompensatedDisplay(note).row
        : note.row));
    // Row 0 (lowest pitch) always sits at the BOTTOM, highest row at
    // the TOP — this does NOT change with Rotate Pitch Text (that
    // toggle only rotates the pitch digit itself, see below; it does
    // not affect the grid's own row layout).
    final top = (controller.totalRows - 1 - displayRow) * widget.cellHeight;

    final drawMark = _hasDrawnMark(note.articulation);
    // CompositionController.hideFingerNumbers — a purely visual
    // toggle that hides every finger number regardless of the note's
    // own Note.finger value, and reverts instantly (no data change)
    // when toggled off.
    final hasFinger = note.finger != null && !controller.hideFingerNumbers;
    final hasTechnique = note.playingTechnique != null;

    // Reserve extra room above the note box: finger number at the
    // top, articulation mark just above the note itself. Reserve
    // extra room below for the playing technique abbreviation. The
    // note's own position/size (and drag math below) stays untouched
    // — it's simply offset within this taller Positioned/Stack.
    // (Ornaments no longer reserve any space here — see the file-level
    // note above.)
    final fingerSpace = hasFinger ? _fingerHeight : 0.0;
    final markSpace = drawMark ? _articulationMarkHeight : 0.0;
    final topExtra = fingerSpace + markSpace;

    final techniqueSpace = hasTechnique ? _techniqueHeight : 0.0;

    // On the alteration colours (light red / yellow…) the digit is
    // always black, so it stays readable in dark mode too.
    final showsAlterationColor = controller.highlightAccidentalNotes &&
        interactionNote.accidental != null;
    // White on the dark cells of light mode, black on the light cells
    // of dark mode (see AppColors.noteText).
    final pitchTextColor = showsAlterationColor
        ? Colors.black
        : AppColors.noteText(controller.isDarkMode);

    final noteBox = Container(
      decoration: BoxDecoration(
        // CompositionController.highlightAccidentalNotes — a purely
        // visual toggle that overrides the normal hand-based color
        // with green for any note carrying a non-null accidental,
        // and reverts instantly (no data change) when toggled off.
        // Uses interactionNote (not note) so ornament ghosts reflect
        // the REAL underlying note's accidental — a ghost's own
        // .accidental is deliberately left null elsewhere in this
        // file (see the class doc above), since ghost pitch/
        // accidental display is computed differently.
        // Each kind of alteration has its own colour (see
        // _alterationColor).
        color: showsAlterationColor
            ? _alterationColor(interactionNote.accidental!)
            : _handColor(note.hand),
        borderRadius: BorderRadius.circular(4),
        border: _combinedBorder(),
      ),

      child:
      showPitch // PITCH
          ? Padding(
        padding: const EdgeInsets.only(left: 3, right: 2),
        child: RotatedBox(
          // Flipped back to 3, per request — this is now my SECOND
          // attempt at this direction (was 3, changed to 1, now back
          // to 3), and I still have no way to visually verify it
          // (no Flutter runtime available here). Please confirm this
          // is actually correct before I flip it again.
          quarterTurns: controller.rotatePitchText ? 3 : 0,
          child: FittedBox(
            // Alignment applied BEFORE the RotatedBox rotates
            // everything — back to topCenter, matching quarterTurns:
            // 3 (see the note above).
            alignment: controller.rotatePitchText
                ? Alignment.topCenter
                : Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  pitch,
                  style: TextStyle(
                    color: pitchTextColor,
                    fontSize: widget.cellHeight * .80,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (shownAccidental.isNotEmpty)
                  Text(
                    shownAccidental, // ACCIDENTAL, in parentheses
                    style: TextStyle(
                      color: pitchTextColor,
                      fontSize: widget.cellHeight * .80,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ),
      )
          : const SizedBox(),
    );

    // END-OF-NOTE SEPARATOR — a thin strip in the grid's own colour
    // along the note's right edge, so two notes that follow each other
    // (above all on the same pitch) read as separate notes and the
    // player sees where one ends and the next must be struck again.
    // Purely visual: the note's start, duration and sound are
    // untouched. Drawn as an overlay rather than as a Border, because
    // Flutter can't combine a rounded box with borders of different
    // colours (sforzando green / legato red). Under a legato note the
    // strip stops above the red line, so the legato line stays
    // unbroken from one note to the next.
    final separatorWidth = noteWidth >= 12 ? _noteEndSeparatorWidth : 1.0;
    final noteContainer = Stack(
      fit: StackFit.expand,
      children: [
        noteBox,
        Positioned(
          right: 0,
          top: 0,
          bottom: note.legato ? 3 : 0,
          width: separatorWidth,
          child: IgnorePointer(
            child: ColoredBox(
              color: AppColors.gridBackground(controller.isDarkMode),
            ),
          ),
        ),
      ],
    );

    // Where the finger number goes: centred over the pitch digit. The
    // digit is drawn at 3 px from the note's left edge, scaled down
    // with its accidental when the note is narrow (FittedBox above).
    // The articulation mark (staccato, tenuto, marcato, accent) goes
    // over the digit too, not over the middle of the cell.
    double fingerLeft = 0;
    double fingerBoxWidth = noteWidth;
    double markLeft = 0;
    double markBoxWidth = noteWidth;
    if ((hasFinger || drawMark) &&
        showPitch &&
        !controller.rotatePitchText) {
      final digitStyle = TextStyle(
        fontSize: widget.cellHeight * .80,
        fontWeight: FontWeight.bold,
      );
      double widthOf(String t) {
        if (t.isEmpty) return 0;
        final tp = TextPainter(
          text: TextSpan(text: t, style: digitStyle),
          textDirection: TextDirection.ltr,
        )..layout();
        return tp.width;
      }
      final digitWidth = widthOf(pitch);
      final rowWidth = digitWidth + widthOf(shownAccidental);
      final room = noteWidth - 5; // padding left 3 + right 2
      final scale = rowWidth > 0 && rowWidth > room
          ? (room / rowWidth).clamp(0.0, 1.0)
          : 1.0;
      final digitCenter = 3 + scale * digitWidth / 2;
      // A box as wide as the finger strip needs, centred on the digit.
      fingerBoxWidth = _fingerHeight;
      fingerLeft = digitCenter - fingerBoxWidth / 2;
      // Wide enough for the mark's full size (its half width is
      // capped at 5 px — see _ArticulationMarkPainter).
      markBoxWidth = 20;
      markLeft = digitCenter - markBoxWidth / 2;
    }

    return Positioned(
      left: left,
      top: top - topExtra,
      width: noteWidth,
      height: widget.cellHeight + topExtra + techniqueSpace,
      child: Stack(
        clipBehavior: Clip.none,
        children: [

          if (hasFinger)
            Positioned(
              // Exactly over the pitch digit inside the cell (the
              // digit sits at the LEFT of the note — see the pitch
              // text above), not over the middle of a long note.
              left: fingerLeft,
              top: 0,
              width: fingerBoxWidth,
              height: _fingerHeight,
              child: Center(
                child: RotatedBox(
                  // Same rotation as the pitch text above, per
                  // request — finger numbers rotate along with
                  // everything else while Rotate Pitch Text is on.
                  quarterTurns: controller.rotatePitchText ? 3 : 0,
                  child: Text(
                    note.finger!.value.toString(),
                    style: _fingerTextStyle(
                      controller.gridFontSize,
                      controller.isDarkMode,
                      note.hand,
                    ),
                  ),
                ),
              ),
            ),

          if (drawMark)
            Positioned(
              // Over the pitch digit (left of the note), like the
              // finger number above it.
              left: markLeft,
              top: fingerSpace,
              width: markBoxWidth,
              height: _articulationMarkHeight,
              child: CustomPaint(
                painter: _ArticulationMarkPainter(
                  note.articulation!,
                  controller.isDarkMode,
                ),
              ),
            ),

          Positioned(
            left: 0,
            top: topExtra,
            width: noteWidth,
            height: widget.cellHeight,
            // Only the clickable block (ordinary notes, or the
            // single longest ghost in an ornament's sequence — see
            // CompositionController.displayNotes) gets a
            // GestureDetector at all. Every other ghost renders the
            // same visual container but is otherwise inert, so
            // tapping/dragging it does nothing.
            child: widget.isClickable
                ? GestureDetector(
              // behavior: HitTestBehavior.opaque,
              behavior: HitTestBehavior.deferToChild,

              onPanStart: (details) {
                if (_blockedFromEditing(context)) return;
                // A note carrying an ornament/glissando/grace notes,
                // or one that IS a glissando run note/grace note
                // itself, can't be dragged — see
                // CompositionController.moveBlockedReason. Warned
                // once here, the same way editingBlocked is.
                final blockedReason =
                controller.moveBlockedReason(interactionNote);
                if (blockedReason != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      duration: const Duration(seconds: 2),
                      content: Text(
                        blockedReason,
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  );
                  return;
                }
                dragStartTick = interactionNote.startTick;
                dragStartRow = interactionNote.row;
                dragStartPosition = details.globalPosition;
              },

              onPanUpdate: (details) {
                // No message here — onPanStart already warned once for
                // this gesture; repeating it every frame would spam.
                if (widget.controller.editingBlocked) return;
                if (widget.controller.moveBlockedReason(interactionNote) !=
                    null) {
                  return;
                }
                final dx = details.globalPosition.dx - dragStartPosition.dx;
                final dy = details.globalPosition.dy - dragStartPosition.dy;
                final tickChange = (dx / widget.pixelsPerTick).round();
                // Screen Y grows downward, but row grows upward (row
                // 0 = bottom, highest row = top) — so dragging the
                // finger down (positive dy) must DECREASE the row,
                // not increase it. This does NOT change with Rotate
                // Pitch Text (see the `top` computation above).
                final rowChange = -(dy / widget.cellHeight).round();
                final newTick =
                controller.snapTick(dragStartTick + tickChange);
                final newRow = (dragStartRow + rowChange)
                    .clamp(0, controller.totalRows - 1)
                    .toInt();
                if (newTick != interactionNote.startTick ||
                    newRow != interactionNote.row) {
                  controller.updateNote(interactionNote, newTick, newRow);
                }
              },

              onTap: () {
                if (widget.isPlaying) {
                  widget.onTapWhilePlaying?.call();
                  return;
                }
                if (_blockedFromEditing(context)) return;
                // GRACE NOTES / GLISSANDO END — while one of these
                // picks is on, a tap on a note counts as a tap on its
                // row, the same as a tap on an empty cell. So a grace
                // note can have the same pitch as its main note (tap
                // the main note itself), and the glissando can end on
                // the row of another note.
                if (controller.isAddingGraceNotes ||
                    controller.isPickingGlissandoEndRow) {
                  final message = controller.isAddingGraceNotes
                      ? controller.addGraceNoteAtRow(interactionNote.row)
                      : controller.finishGlissandoPick(interactionNote.row);
                  if (message != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        duration: const Duration(seconds: 2),
                        content: Text(
                          message,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    );
                  }
                  return;
                }
                if (controller.pasteMode) {
                  return;
                }
                // Legato Mode is its own tap interaction, the same
                // way paste mode overrides a normal tap above — while
                // it's on, tapping a note toggles Note.legato instead
                // of opening the edit dialog. Drag/long-press/
                // double-tap are unaffected by this mode.
                if (controller.legatoMode) {
                  controller.toggleNoteLegato(interactionNote);
                  return;
                }
                showDialog(
                  context: context,
                  builder: (_) => NoteDialog(
                    note: interactionNote,
                    controller: controller,
                  ),
                );
              },

              onLongPress: () {
                if (_blockedFromEditing(context)) return;
                controller.copyNote(interactionNote);
                controller.enterPasteMode();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    duration: const Duration(seconds: 2),
                    content: Text(
                        'Note ${controller.noteNumber(interactionNote)} is copied',
                        style: const TextStyle(fontSize: 22)
                    ),
                  ),
                );
              },

              onDoubleTap: () {
                if (_blockedFromEditing(context)) return;
                final rawTick = interactionNote.startTick;
                final measure = controller.getMeasureAtTick(rawTick);
                final measureIndex = controller.measures.indexOf(measure);
                final beatIndex =
                ((rawTick - measure.startTick) ~/
                    measure.timeSignature.ticksPerBeat);
                editMeasureBeatDialog(
                  context: context,
                  controller: controller,
                  measureIndex: measureIndex,
                  beatIndex: beatIndex,
                );
              },

              child: noteContainer,
            )
                : noteContainer,
          ),

          if (hasTechnique)
            Positioned(
              left: 0,
              top: topExtra + widget.cellHeight,
              width: noteWidth,
              height: _techniqueHeight,
              child: Center(
                child: Text(
                  note.playingTechnique!.abbreviation,
                  style: _techniqueTextStyle(
                    controller.gridFontSize,
                    controller.isDarkMode,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// All three hand colors come from AppColors, each with its own
  /// light/dark-mode pair — right, left, and (per request) additional
  /// too, which flips from plain green to a lighter green in dark
  /// mode, the same reasoning as left hand's own light-blue swap.
  Color _handColor(Hand hand) {
    final isDarkMode = widget.controller.isDarkMode;
    switch (hand) {
      case Hand.right:
        return AppColors.noteHandRight(isDarkMode);
      case Hand.left:
        return AppColors.noteHandLeft(isDarkMode);
      case Hand.additional:
        return AppColors.noteHandAdditional(isDarkMode);
    }
  }
}

/// Draws the small articulation symbol in the strip directly above a
/// note: staccato = short vertical line, tenuto = short horizontal
/// line, marcato = an upward wedge/accent mark, accent = a ">" sign.
class _ArticulationMarkPainter extends CustomPainter {
  final Articulation articulation;
  final bool isDarkMode;

  const _ArticulationMarkPainter(this.articulation, this.isDarkMode);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.redMark(isDarkMode)
      ..strokeWidth = 3 // width of articulation signs
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final top = size.height * 0.15;
    final bottom = size.height * 0.85;
    final halfWidth = min(size.width * 0.25, 5.0);

    switch (articulation) {
      case Articulation.staccato:
      // Short vertical line, centered under the note's tick.
        canvas.drawLine(Offset(cx, top), Offset(cx, bottom), paint);
        break;

      case Articulation.tenuto:
      // Short horizontal line.
        final y = size.height / 2;
        canvas.drawLine(
          Offset(cx - halfWidth, y),
          Offset(cx + halfWidth, y),
          paint,
        );
        break;

      case Articulation.marcato:
      // Upward-pointing wedge/accent (^).
        final path = Path()
          ..moveTo(cx - halfWidth, bottom)
          ..lineTo(cx, top)
          ..lineTo(cx + halfWidth, bottom);
        canvas.drawPath(path, paint..style = PaintingStyle.stroke);
        break;

      case Articulation.accent:
      // ">" sign.
        final path = Path()
          ..moveTo(cx - halfWidth, top)
          ..lineTo(cx + halfWidth, size.height / 2)
          ..lineTo(cx - halfWidth, bottom);
        canvas.drawPath(path, paint);
        break;

      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ArticulationMarkPainter oldDelegate) {
    return oldDelegate.articulation != articulation ||
        oldDelegate.isDarkMode != isDarkMode;
  }
}
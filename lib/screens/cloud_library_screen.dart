import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/composition.dart';
import '../services/composition_service.dart';
import '../controllers/composition_controller.dart';
import '../enums/music_style.dart';
import '../enums/instrument.dart';
import '../dialogs/note_values_dialog.dart';
import '../dialogs/edit_composition_dialog.dart';
import '../utils/app_style.dart';
import 'composition_screen.dart';

/// This screen's accent color — the app blue, so the Cloud Library
/// stays visually distinct from the green My Compositions.
const Color _accent = AppStyle.primary;

class CloudLibraryScreen extends StatefulWidget {
  const CloudLibraryScreen({super.key});

  @override
  State<CloudLibraryScreen> createState() => _CloudLibraryScreenState();
}

class _CloudLibraryScreenState extends State<CloudLibraryScreen> {
  final CompositionService _service = CompositionService();
  final TextEditingController _searchController = TextEditingController();

  MusicStyle _styleFilter = MusicStyle.any;
  Instrument _instrumentFilter = Instrument.any;
  String _searchQuery = '';
  /// Level-of-complexity filter: 0 = any level, else 1, 2 or 3.
  int _levelFilter = 0;
  bool _sortByLikes = false;

  String? get _myUid => FirebaseAuth.instance.currentUser?.uid;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copyToMyLibrary(BuildContext context, Composition comp) async {
    try {
      await _service.copyToMyLibrary(comp);
      if (!context.mounted) return;
      showAppMessage(context, 'Copied to My Compositions');
    } catch (e) {
      if (!context.mounted) return;
      showAppMessage(context, 'Copy failed: $e');
    }
  }

  Future<void> _toggleLike(BuildContext context, Composition comp) async {
    if (comp.id == null) return;
    try {
      await _service.toggleLike(comp.id!, comp.isLikedBy(_myUid));
    } catch (e) {
      if (!context.mounted) return;
      showAppMessage(context, 'Failed: $e');
    }
  }

  /// A compact, rounded, tappable filter "pill" — an icon plus the
  /// filter's current value, highlighted in the accent color once a
  /// value other than "any" is chosen, so active filters stand out at
  /// a glance. The filter's name ([label]) is shown as a tooltip
  /// rather than inline, and the value text shrinks/ellipsizes as
  /// needed, so the whole filter bar always fits on ONE row, in both
  /// portrait and landscape.
  Widget _filterPill({
    required String label,
    required String valueText,
    required bool isActive,
    required IconData icon,
    required VoidCallback onTap,
    bool showArrow = true,
  }) {
    // A rounded grey field like the dialogs' fields (from the app
    // theme): the filter's name as its label, its value in blue bold.
    return Tooltip(
      message: label,
      child: TextField(
        readOnly: true,
        controller: TextEditingController(text: valueText),
        style: AppStyle.bodyBold.copyWith(
          color: isActive ? AppStyle.primary : AppStyle.text,
        ),
        decoration: InputDecoration(
          labelText: label.startsWith('Level') ? 'Level' : label,
          isDense: true,
          prefixIcon: Icon(icon, size: 22, color: AppStyle.textSoft),
          suffixIcon: showArrow
              ? const Icon(Icons.arrow_drop_down, color: AppStyle.primary)
              : null,
        ),
        onTap: () {
          FocusScope.of(context).unfocus();
          onTap();
        },
      ),
    );
  }

  /// Search field plus filter pills, always laid out in ONE row (per
  /// request) — a Row of Expanded children rather than a Wrap, so on
  /// a narrow portrait screen everything just gets narrower instead
  /// of spilling onto a second line.
  Widget _buildSearchAndFilters() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: _searchController,
              style: AppStyle.bodyBold.copyWith(color: AppStyle.primary),
              decoration: InputDecoration(
                hintText: 'Search title or composer',
                hintMaxLines: 1,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                prefixIcon: const Icon(Icons.search, color: AppStyle.textSoft),
                suffixIcon: _searchQuery.isEmpty
                    ? null
                    : IconButton(
                  icon: const Icon(Icons.clear, size: 20),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                ),
                // Rounded grey, like the dialogs' fields (app theme).
              ),
              onChanged: (value) {
                setState(() => _searchQuery = value.trim());
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _filterPill(
              label: 'Style',
              valueText: _styleFilter.label,
              isActive: _styleFilter != MusicStyle.any,
              icon: Icons.palette,
              onTap: () {
                noteValuesDialog<MusicStyle>(
                  allowToCloseNextWindow: false,
                  context: context,
                  title: 'Filter by Style',
                  currentValue: _styleFilter,
                  values: MusicStyle.values,
                  labelBuilder: (s) => s.label,
                  numberOfColumns: 3,
                  onSelected: (style) => setState(() => _styleFilter = style),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: _filterPill(
              label: 'Instrument',
              valueText: _instrumentFilter.label,
              isActive: _instrumentFilter != Instrument.any,
              icon: Icons.piano,
              onTap: () {
                noteValuesDialog<Instrument>(
                  context: context,
                  allowToCloseNextWindow: false,
                  title: 'Filter by Instrument',
                  currentValue: _instrumentFilter,
                  values: Instrument.values,
                  labelBuilder: (i) => i.label,
                  numberOfColumns: 3,
                  onSelected: (inst) => setState(() => _instrumentFilter = inst),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          // Level filter: each tap moves Any -> 1 -> 2 -> 3 -> Any.
          Expanded(
            flex: 1,
            child: _filterPill(
              label: 'Level of complexity (tap to change)',
              valueText: _levelFilter == 0 ? 'Any' : '$_levelFilter',
              isActive: _levelFilter != 0,
              icon: Icons.signal_cellular_alt,
              showArrow: false,
              onTap: () => setState(() => _levelFilter = (_levelFilter + 1) % 4),
            ),
          ),
          const SizedBox(width: 10),
          // Sort toggle — kept from before: a pill showing the current
          // order (heart = most liked, clock = most recent).
          Expanded(
            flex: 2,
            child: _filterPill(
              label: 'Sort',
              valueText: _sortByLikes ? 'Most liked' : 'Most recent',
              isActive: _sortByLikes,
              icon: _sortByLikes ? Icons.favorite : Icons.schedule,
              showArrow: false,
              onTap: () => setState(() => _sortByLikes = !_sortByLikes),
            ),
          ),
        ],
      ),
    );
  }

  /// Opens the Edit Composition dialog (the same as the pen) — also
  /// from the style, instrument and level chips of a card.
  void _openEdit(Composition comp) {
    showDialog(
      context: context,
      builder: (context) => EditCompositionDialog(
        composition: comp,
        onSaved: (updated) async {
          await _service.saveComposition(updated);
        },
        onDelete: () async {
          if (comp.id != null) {
            await _service.deleteComposition(comp.id!);
          }
        },
        allowDelete: true,
      ),
    );
  }

  /// One shared composition as a rounded card: title, composer and
  /// who shared it on top, then info chips (style, instrument,
  /// measure count), with the Like and Copy actions on the right.
  Widget _compositionCard(BuildContext context, Composition comp) {
    final isMine = comp.userId == _myUid;
    final liked = comp.isLikedBy(_myUid);
    final measureCount = comp.timeline.measures.length;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Material(
        // Light grey and rounded, like the cards of the dialogs.
        color: AppStyle.pill,
        borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            // Opens the shared composition in the editor. Since it's
            // not "yours", saving there will still write to the
            // original doc if you own it, or fail via security rules
            // if not — "Copy" is the safe way to make it truly yours.
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CompositionScreen(
                  // A COPY of the composition: the screen changes it while you
                  // edit, and leaving with "No" (don't save) must leave the
                  // composition in this list (and the next opening) as it
                  // was saved.
                  controller: CompositionController(
                    composition: Composition.fromJson(comp.toJson(), id: comp.id),
                  ),
                ),
              ),
            );
          },
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Title, composer (and "yours") take the room
                            // left, so the import button is always at the
                            // right end.
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      comp.title.isEmpty
                                          ? 'UNTITLED'
                                          : comp.title.toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppStyle.bodyBold,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      // Composer on the same line as the title.
                                      '  ·  ${comp.composer.isEmpty ? 'UNKNOWN COMPOSER' : comp.composer.toUpperCase()}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppStyle.bodyBold
                                          .copyWith(color: _accent),
                                    ),
                                  ),
                                  if (isMine) ...[
                                    const SizedBox(width: 10),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _accent,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'yours',
                                        style: TextStyle(
                                          fontSize: AppStyle.smallSize,
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // IMPORT — a round button (the same size as the
                            // back button) with a black icon, white like the
                            // style / instrument / level chips: copies the
                            // composition to My Compositions.
                            Tooltip(
                              message: 'Copy to My Compositions',
                              child: Material(
                                color: Colors.white,
                                shape: const CircleBorder(
                                  side: BorderSide(color: AppStyle.outline),
                                ),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => _copyToMyLibrary(context, comp),
                                  child: const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Icon(Icons.download,
                                        color: AppStyle.primary, size: 32),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _InfoChip(plain: true, icon: Icons.person, text: comp.userName),
                            _InfoChip(plain: !isMine, icon: Icons.palette, text: comp.style, onTap: isMine ? () => _openEdit(comp) : null),
                            _InfoChip(plain: !isMine, icon: Icons.piano, text: comp.instrument, onTap: isMine ? () => _openEdit(comp) : null),
                            _InfoChip(
                              icon: Icons.signal_cellular_alt,
                              text: 'Level ${comp.complexity}',
                              plain: !isMine,
                              onTap: isMine ? () => _openEdit(comp) : null,
                            ),
                            _InfoChip(
                              plain: true,
                              icon: Icons.view_week,
                              text: '$measureCount '
                                  'm${measureCount == 1 ? '' : 's'}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                // Like button with its count underneath.
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton(
                      icon: Icon(
                        liked ? Icons.favorite : Icons.favorite_border,
                        color: liked ? AppStyle.danger : AppStyle.textSoft,
                      ),
                      iconSize: 28,
                      tooltip: liked ? 'Unlike' : 'Like',
                      onPressed: () => _toggleLike(context, comp),
                    ),
                    Text(
                      '${comp.likeCount}',
                      style: AppStyle.bodyBold,
                    ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _centerMessage(String text, IconData icon) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 56, color: AppStyle.outline),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: AppStyle.body,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      // White, like the app's dialogs.
      appBar: AppBar(
        backgroundColor: AppStyle.background,
        surfaceTintColor: AppStyle.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        toolbarHeight: 80,
        leadingWidth: 88,
        // Back: a round grey button with an arrow — the same size and
        // shape as the ✕ (Exit) button of the Home screen.
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: Material(
              color: AppStyle.pill,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () => Navigator.pop(context),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(Icons.arrow_back, color: AppStyle.text, size: 32),
                ),
              ),
            ),
          ),
        ),
        title: const Text('Cloud Library', style: AppStyle.title),
      ),
      body: Stack(
        children: [
          // Plain white background, like the dialogs.
          Positioned.fill(child: Container(color: AppStyle.background)),
          Column(
            children: [
              _buildSearchAndFilters(),
              Expanded(
                child: StreamBuilder<List<Composition>>(
                  stream: _service.getPublicCompositions(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: _accent),
                      );
                    }
                    if (snapshot.hasError) {
                      return _centerMessage(
                        'Error loading library: ${snapshot.error}',
                        Icons.error_outline,
                      );
                    }

                    var compositions = snapshot.data ?? [];

                    if (_styleFilter != MusicStyle.any) {
                      compositions = compositions
                          .where((c) => c.style == _styleFilter.label)
                          .toList();
                    }
                    if (_instrumentFilter != Instrument.any) {
                      compositions = compositions
                          .where((c) => c.instrument == _instrumentFilter.label)
                          .toList();
                    }
                    if (_levelFilter != 0) {
                      compositions = compositions
                          .where((c) => c.complexity == _levelFilter)
                          .toList();
                    }
                    if (_searchQuery.isNotEmpty) {
                      final query = _searchQuery.toLowerCase();
                      compositions = compositions
                          .where((c) =>
                      c.title.toLowerCase().contains(query) ||
                          c.composer.toLowerCase().contains(query))
                          .toList();
                    }

                    if (_sortByLikes) {
                      compositions = [...compositions]
                        ..sort((a, b) => b.likeCount.compareTo(a.likeCount));
                    }
                    // else: keep the order already provided by Firestore
                    // (most recently edited first).

                    if (compositions.isEmpty) {
                      return _centerMessage(
                        'No public compositions found',
                        Icons.cloud_off,
                      );
                    }

                    return Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 4),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '${compositions.length} '
                                  'composition${compositions.length == 1 ? '' : 's'}',
                              style: AppStyle.small,
                            ),
                          ),
                        ),
                        Expanded(
                          child: ListView.builder(
                            padding: const EdgeInsets.only(bottom: 16),
                            itemCount: compositions.length,
                            itemBuilder: (context, index) =>
                                _compositionCard(context, compositions[index]),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// A small info item on a composition card. A chip (white, framed)
/// when it can be tapped ([onTap]: opens the Edit Composition dialog);
/// otherwise ([plain]) just an icon and text, so it doesn't look like a
/// button.
class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback? onTap;
  final bool plain;

  const _InfoChip({
    required this.icon,
    required this.text,
    this.onTap,
    this.plain = false,
  });

  @override
  Widget build(BuildContext context) {
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppStyle.textSoft),
        const SizedBox(width: 6),
        Text(text, style: AppStyle.body),
      ],
    );
    if (plain) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
        child: content,
      );
    }
    return Material(
      color: Colors.white,
      shape: const StadiumBorder(
        side: BorderSide(color: AppStyle.outline),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: content,
        ),
      ),
    );
  }
}
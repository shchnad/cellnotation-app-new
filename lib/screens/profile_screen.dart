import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/composition.dart';
import '../services/composition_service.dart';
import '../features/auth/auth_service.dart';
import '../dialogs/new_composition_dialog.dart' show kDialogContentHeight;
import '../utils/app_style.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final CompositionService _compositionService = CompositionService();
  final AuthService _authService = AuthService();

  late final TextEditingController _nameController;
  bool _saving = false;

  User? get _user => FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: _user?.displayName ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    // Dismiss the on-screen keyboard whenever a save is triggered —
    // covers both the Save button and pressing Enter/Done on the
    // keyboard (the field's onSubmitted calls this same method).
    // FocusManager.instance.primaryFocus?.unfocus() rather than
    // FocusScope.of(context).unfocus() — the latter didn't reliably
    // dismiss the keyboard when triggered from the Save button.
    FocusManager.instance.primaryFocus?.unfocus();

    final newName = _nameController.text.trim();
    if (newName.isEmpty) {
      showAppMessage(context, 'Name cannot be empty');
      return;
    }

    setState(() => _saving = true);
    try {
      await _user?.updateDisplayName(newName);
      await _user?.reload();
      if (!mounted) return;
      showAppMessage(context, 'User name updated');
      setState(() {}); // refresh displayed name
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, 'Failed to update name: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    // The same content width as the New Composition dialog.
    final width = (MediaQuery.of(context).size.width - 48).clamp(0.0, 500.0);

    // A pop-up window (opened with showDialog from the Home screen),
    // not a separate page.
    return AppDialog(
      title: 'Profile',
      width: width,
      content: ConstrainedBox(
        // At least as high as the New Composition dialog's content.
        constraints: const BoxConstraints(minHeight: kDialogContentHeight),
        child: user == null
            ? const Text(
          'Not signed in',
          textAlign: TextAlign.center,
          style: AppStyle.body,
        )
            : Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Picture and e-mail on one row.
            Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: AppStyle.primarySoft,
                  backgroundImage: user.photoURL != null
                      ? NetworkImage(user.photoURL!)
                      : null,
                  child: user.photoURL == null
                      ? const Icon(Icons.person,
                      size: 34, color: AppStyle.primary)
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    user.email ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppStyle.body,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Label above, rounded grey field (as in AppField),
            // with a clear button and Enter to save.
            const Text('User name', style: AppStyle.small),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _saveName(),
              style: AppStyle.bodyBold.copyWith(color: AppStyle.primary),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.person,
                    size: 24, color: AppStyle.textSoft),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: AppStyle.textSoft),
                  onPressed: () {
                    setState(() {
                      _nameController.clear();
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 24),

            // The three numbers, each in a light-blue card.
            StreamBuilder<List<Composition>>(
              stream: _compositionService.getUserCompositions(),
              builder: (context, snapshot) {
                final compositions = snapshot.data ?? [];
                final publicCount =
                    compositions.where((c) => c.isPublic).length;
                final totalLikes = compositions.fold<int>(
                  0,
                      (sum, c) => sum + c.likeCount,
                );

                return Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                          label: 'Compositions',
                          value: '${compositions.length}'),
                    ),
                    const SizedBox(width: AppStyle.gap),
                    Expanded(
                      child: _StatTile(
                          label: 'Public', value: '$publicCount'),
                    ),
                    const SizedBox(width: AppStyle.gap),
                    Expanded(
                      child: _StatTile(
                          label: 'Likes', value: '$totalLikes'),
                    ),
                  ],
                );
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
        if (user != null)
          AppButton(
            _saving ? 'Saving…' : 'Save',
            kind: AppButtonKind.primary,
            icon: Icons.save,
            onPressed: _saving ? null : _saveName,
          ),
      ],
    );
  }
}

/// One number of the profile (e.g. "12 / Compositions") in a rounded
/// light-blue card.
class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: AppStyle.primarySoft,
        borderRadius: BorderRadius.circular(AppStyle.fieldRadius),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppStyle.title.copyWith(color: AppStyle.primary),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: AppStyle.small),
          ),
        ],
      ),
    );
  }
}
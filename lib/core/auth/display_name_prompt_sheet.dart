import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/in_memory_app_repository.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import '../widgets/glass_sheet_scaffold.dart';
import '../widgets/primary_button.dart';
import 'auth_provider.dart';

class DisplayNamePromptSheet extends ConsumerStatefulWidget {
  final String userId;

  const DisplayNamePromptSheet({
    super.key,
    required this.userId,
  });

  static String dismissedPrefKey(String uid) =>
      'settliv_name_prompt_dismissed_$uid';

  static Future<void> show(BuildContext context, String userId) {
    return GlassSheetScaffold.show<void>(
      context: context,
      title: 'What should we call you?',
      isScrollControlled: true,
      child: DisplayNamePromptSheet(userId: userId),
    );
  }

  @override
  ConsumerState<DisplayNamePromptSheet> createState() =>
      _DisplayNamePromptSheetState();
}

class _DisplayNamePromptSheetState
    extends ConsumerState<DisplayNamePromptSheet> {
  final _controller = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _dismiss() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setBool(
      DisplayNamePromptSheet.dismissedPrefKey(widget.userId),
      true,
    );
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _save() async {
    if (_saving) return;
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty) {
      await _dismiss();
      return;
    }
    setState(() => _saving = true);
    ref.read(appStateProvider.notifier).updateCurrentUser(name: trimmed);
    try {
      await ref.read(authRepositoryProvider)?.updateDisplayName(trimmed);
    } catch (_) {
      // Local profile name is already updated; remote sync can retry later.
    }
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs?.setBool(
      DisplayNamePromptSheet.dismissedPrefKey(widget.userId),
      true,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Your name appears on shared groups and expenses.',
          style: AppTypography.body.copyWith(color: theme.muted),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
          decoration: InputDecoration(
            labelText: 'Display name',
            hintText: 'e.g. Aarav',
            filled: true,
            fillColor: theme.raised,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        const SizedBox(height: 16),
        PrimaryButton(
          label: 'Save',
          isLoading: _saving,
          onPressed: _saving ? null : _save,
        ),
        const SizedBox(height: 6),
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: TextButton(
            onPressed: _saving ? null : _dismiss,
            child: Text(
              'Skip',
              style: AppTypography.button.copyWith(color: theme.muted),
            ),
          ),
        ),
      ],
    );
  }
}

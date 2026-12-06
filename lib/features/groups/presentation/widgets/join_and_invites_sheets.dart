import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/auth/auth_provider.dart';
import '../../../../core/auth/auth_repository.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/adaptive_presenter.dart';
import '../../../../core/widgets/form_sheet_scaffold.dart';
import '../../../../core/widgets/glass_surface.dart';
import '../../../../core/auth/sharing_needs_account_sheet.dart';
import '../../../../core/widgets/person_avatar.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../data/models/person.dart';
import '../../../../data/models/sharing_models.dart';
import '../../../../data/repositories/in_memory_app_repository.dart';
import '../../../../data/repositories/join_code_helper.dart';
import '../../../../data/repositories/sharing_repository.dart';

class JoinGroupSheet extends ConsumerStatefulWidget {
  final String? initialCode;

  const JoinGroupSheet({super.key, this.initialCode});

  static Future<void> show(BuildContext context, {String? initialCode}) {
    return AdaptivePresenter.show<void>(
      context: context,
      title: 'Join group',
      isScrollControlled: true,
      child: JoinGroupSheet(initialCode: initialCode),
    );
  }

  @override
  ConsumerState<JoinGroupSheet> createState() => _JoinGroupSheetState();
}

class _JoinGroupSheetState extends ConsumerState<JoinGroupSheet> {
  final TextEditingController _codeController = TextEditingController();
  bool _busy = false;
  bool _loadingPreview = false;
  String? _error;
  GroupPreview? _preview;
  String? _joinedGroupId;
  List<Person> _unclaimedPlaceholders = const [];

  @override
  void initState() {
    super.initState();
    if (widget.initialCode != null && widget.initialCode!.trim().isNotEmpty) {
      _codeController.text = normalizeJoinCode(widget.initialCode!);
      Future.microtask(() {
        if (mounted) _loadPreview();
      });
    }
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  String? _validateCodeInput(String raw) {
    final norm = normalizeJoinCode(raw);
    if (norm.isEmpty) return 'Enter the 8-character join code';
    final bad = findDisallowedJoinCodeChars(norm);
    if (bad != null) {
      return 'Invalid characters ($bad). Settliv codes never use I, L, O, 0, or 1.';
    }
    if (norm.length != 8) {
      return 'Join code must be 8 characters';
    }
    return null;
  }

  Future<void> _loadPreview() async {
    final norm = normalizeJoinCode(_codeController.text);
    final validationErr = _validateCodeInput(norm);
    if (validationErr != null) {
      setState(() {
        _error = validationErr;
        _preview = null;
      });
      return;
    }
    setState(() {
      _loadingPreview = true;
      _error = null;
    });
    try {
      final preview =
          await ref.read(sharingRepositoryProvider).previewGroupByCode(norm);
      if (!mounted) return;
      if (preview == null || !preview.joinCodeEnabled) {
        setState(() {
          _preview = null;
          _error = 'Invalid or disabled join code.';
        });
      } else if (preview.isArchived) {
        setState(() {
          _preview = preview;
          _error = 'This group has been archived.';
        });
      } else {
        setState(() => _preview = preview);
      }
    } on SharingException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not look up group. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _loadingPreview = false);
    }
  }

  Future<void> _onJoin() async {
    if (_busy) return;
    final code = normalizeJoinCode(_codeController.text);
    final validationErr = _validateCodeInput(code);
    if (validationErr != null) {
      setState(() => _error = validationErr);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final sharing = ref.read(sharingRepositoryProvider);
      final groupId = await sharing.joinByCode(code);
      await PendingJoinCodeStore(ref.read(sharedPreferencesProvider)).clear();
      ref.read(appStateProvider.notifier).notifyChange();
      ref.read(sharingVersionProvider.notifier).state++;

      final appRepo = ref.read(appRepositoryProvider);
      final group = appRepo.getGroup(groupId);
      final uid = appRepo.currentUserId;
      final placeholders = <Person>[];
      if (group != null) {
        for (final id in group.memberIds) {
          if (id == uid || id == group.ownerId) continue;
          final p = appRepo.getPerson(id);
          if (p != null && p.linkedUserId == null) {
            placeholders.add(p);
          }
        }
      }

      if (!mounted) return;
      if (placeholders.isNotEmpty) {
        setState(() {
          _joinedGroupId = groupId;
          _unclaimedPlaceholders = placeholders;
        });
      } else {
        final nav = Navigator.of(context, rootNavigator: true);
        if (nav.canPop()) {
          nav.pop();
        }
        GoRouter.maybeOf(context)?.go('/group/$groupId');
      }
    } on SharingException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not join group. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _claim(String placeholderId) async {
    if (_busy || _joinedGroupId == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sharingRepositoryProvider).claimPlaceholder(
            groupId: _joinedGroupId!,
            placeholderId: placeholderId,
          );
      ref.read(appStateProvider.notifier).notifyChange();
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    } on SharingException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not claim member');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;

    if (_joinedGroupId != null) {
      return FormSheetScaffold(
        bottomBar: PrimaryButton(
          label: 'Join as new member',
          onPressed: _busy
              ? null
              : () => Navigator.of(context, rootNavigator: true).pop(),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "I'm already listed as...",
              style: AppTypography.titleLarge.copyWith(
                color: theme.ink,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Select your name if someone already added expenses for you in this group.',
              style: AppTypography.body.copyWith(color: theme.muted),
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: TextStyle(color: theme.textCoral)),
            ],
            const SizedBox(height: 14),
            for (final p in _unclaimedPlaceholders)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: GlassSurface(
                  level: GlassLevel.level1,
                  borderRadius: 14,
                  onTap: _busy ? null : () => _claim(p.id),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  child: Row(
                    children: [
                      PersonAvatar(person: p, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          p.name,
                          style: AppTypography.bodySemiBold
                              .copyWith(color: theme.ink),
                        ),
                      ),
                      Text(
                        'Claim',
                        style: AppTypography.caption.copyWith(
                          color: theme.textEmerald,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return FormSheetScaffold(
      bottomBar: PrimaryButton(
        label: _busy ? 'Joining...' : 'Join group',
        onPressed: _busy ? null : _onJoin,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Enter an 8-character group join code',
            style: AppTypography.body.copyWith(color: theme.muted),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            onChanged: (val) {
              final bad = findDisallowedJoinCodeChars(val);
              setState(() {
                _preview = null;
                _error = bad != null
                    ? 'Invalid characters ($bad). Settliv codes never use I, L, O, 0, or 1.'
                    : null;
              });
            },
            style: AppTypography.titleLarge.copyWith(
              color: theme.ink,
              letterSpacing: 2.0,
            ),
            decoration: InputDecoration(
              hintText: 'e.g. K7M9P2QR',
              hintStyle: AppTypography.body.copyWith(color: theme.muted),
              errorText: _error,
              filled: true,
              fillColor: theme.surface,
              suffixIcon: IconButton(
                tooltip: 'Preview group',
                icon: _loadingPreview
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.search_rounded),
                onPressed: _loadingPreview ? null : _loadPreview,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: theme.hairline),
              ),
            ),
          ),
          if (_preview != null) ...[
            const SizedBox(height: 14),
            GlassSurface(
              level: GlassLevel.level1,
              borderRadius: 16,
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  if (_preview!.avatar.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Text(
                        _preview!.avatar,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _preview!.name,
                          style: AppTypography.bodySemiBold
                              .copyWith(color: theme.ink),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_preview!.memberCount} ${_preview!.memberCount == 1 ? 'member' : 'members'}'
                          '${_preview!.isMember ? ' · Already a member' : ''}',
                          style: AppTypography.caption
                              .copyWith(color: theme.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Route page for `/join?code=CODE` and `/join/:code`.
class JoinLinkPage extends ConsumerWidget {
  final String? code;

  const JoinLinkPage({super.key, this.code});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authStatus = ref.watch(authStateProvider);
    final theme = context.settliv;

    if (authStatus is AuthGuest) {
      return Scaffold(
        backgroundColor: theme.surface,
        appBar: AppBar(title: const Text('Join group')),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Sharing needs an account',
                    style: AppTypography.titleLarge.copyWith(color: theme.ink),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create a free account or sign in to join this shared group.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body.copyWith(color: theme.muted),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: 'Sign in or create account',
                    onPressed: () {
                      GuestSharingGate.requireAccount(context, ref);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => GoRouter.maybeOf(context)?.go('/'),
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: theme.surface,
      appBar: AppBar(
        title: const Text('Join group'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => GoRouter.maybeOf(context)?.go('/groups'),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: JoinGroupSheet(initialCode: code),
          ),
        ),
      ),
    );
  }
}

class InvitesInboxSheet extends ConsumerStatefulWidget {
  const InvitesInboxSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AdaptivePresenter.show<void>(
      context: context,
      title: 'Group invites',
      isScrollControlled: true,
      child: const InvitesInboxSheet(),
    );
  }

  @override
  ConsumerState<InvitesInboxSheet> createState() => _InvitesInboxSheetState();
}

class _InvitesInboxSheetState extends ConsumerState<InvitesInboxSheet> {
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) ref.invalidate(incomingInvitesProvider);
    });
  }

  Future<void> _respond(GroupInvite invite, bool accept) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(sharingRepositoryProvider).respondToInvite(
            inviteId: invite.id,
            accept: accept,
          );
      ref.read(sharingVersionProvider.notifier).state++;
      ref.read(appStateProvider.notifier).notifyChange();
    } on SharingException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not update invite');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    final invitesAsync = ref.watch(incomingInvitesProvider);

    return FormSheetScaffold(
      bottomBar: PrimaryButton(
        label: 'Close',
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_error != null) ...[
            Text(_error!, style: TextStyle(color: theme.textCoral)),
            const SizedBox(height: 10),
          ],
          invitesAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            ),
            error: (_, __) => Text(
              'Could not load invites.',
              style: AppTypography.body.copyWith(color: theme.muted),
            ),
            data: (invites) {
              if (invites.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'No pending group invites right now.',
                    style: AppTypography.body.copyWith(color: theme.muted),
                  ),
                );
              }
              return Column(
                children: [
                  for (final inv in invites)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassSurface(
                        level: GlassLevel.level1,
                        borderRadius: 16,
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              inv.groupName,
                              style: AppTypography.bodySemiBold
                                  .copyWith(color: theme.ink),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Invited by ${inv.inviterName}',
                              style: AppTypography.caption
                                  .copyWith(color: theme.muted),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () => _respond(inv, false),
                                  child: Text(
                                    'Decline',
                                    style: TextStyle(color: theme.textCoral),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton(
                                  onPressed: _busy
                                      ? null
                                      : () => _respond(inv, true),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: theme.primaryButtonBg,
                                    foregroundColor: theme.primaryButtonText,
                                  ),
                                  child: const Text('Accept'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

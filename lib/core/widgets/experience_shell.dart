import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/onboarding/presentation/guest_tour_offer.dart';
import '../../features/onboarding/presentation/phone_app_view_offer_sheet.dart';
import '../auth/auth_provider.dart';
import '../auth/auth_repository.dart';
import '../auth/demo_session_stub.dart'
    if (dart.library.js_interop) '../auth/demo_session_web.dart';
import '../auth/display_name_prompt_sheet.dart';
import '../auth/sharing_needs_account_sheet.dart';
import '../profile/app_view_offer_store_stub.dart'
    if (dart.library.js_interop) '../profile/app_view_offer_store_web.dart';
import '../profile/experience_mode.dart';
import '../theme/motion_tokens.dart';
import 'adaptive_web_shell.dart';
import 'app_shell.dart';
import 'demo_reminder_toast.dart';

class ExperienceShell extends ConsumerStatefulWidget {
  final StatefulNavigationShell navigationShell;
  final bool forceOverlayQueueInTests;

  const ExperienceShell({
    super.key,
    required this.navigationShell,
    this.forceOverlayQueueInTests = false,
  });

  @override
  ConsumerState<ExperienceShell> createState() => _ExperienceShellState();
}

class _ExperienceShellState extends ConsumerState<ExperienceShell>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  EffectiveExperience? _previousExperience;
  final Set<String> _promptedNameUserIds = {};
  bool _handledSharingGate = false;
  bool _tourOfferScheduled = false;
  bool _appViewOfferScheduled = false;
  bool _overlayQueueRunning = false;
  bool _showDemoReminderToast = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: MotionTokens.durationCrossFade,
    )..value = 1.0;
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: MotionTokens.curveStandard,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _maybePromptDisplayName(ref.read(authStateProvider));
      _maybeShowSharingGate();
      _processOverlayQueue(ref.read(authStateProvider));
    });
  }

  /// Sequential overlay queue:
  /// 1) onboarding / guest tour offer
  /// 2) phone-only app-view offer (30-day gated)
  /// 3) 4s demo reminder toast
  /// Never shows two overlay/modal surfaces at the same time.
  Future<void> _processOverlayQueue(AuthStatus status) async {
    if (!mounted || _overlayQueueRunning) return;
    if (!widget.forceOverlayQueueInTests &&
        WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      return;
    }
    if (ref.read(onboardingPendingProvider)) return;
    if (status is AuthSignedOut) return;

    _overlayQueueRunning = true;
    try {
      // Stage 1: guest tour offer (when guest has not yet been offered)
      if (status is AuthGuest && !_tourOfferScheduled) {
        final prefs = ref.read(sharedPreferencesProvider);
        final alreadyOffered =
            prefs?.getBool(OnboardingPendingNotifier.guestOfferShownKey) ??
                false;
        if (!alreadyOffered && !DemoSession.hasMadeTourChoice) {
          _tourOfferScheduled = true;
          DemoSession.markTourChoiceMade();
          await ref
              .read(onboardingPendingProvider.notifier)
              .markGuestTourOffered();
          if (!mounted) return;

          final choice = await showGuestTourOfferDialog(context);
          if (!mounted) return;
          if (choice == 'tour') {
            DemoSession.setTourReminderPending(true);
            await ref.read(onboardingPendingProvider.notifier).startGuestTour();
            if (mounted) context.go('/tour');
            return;
          } else {
            DemoSession.setTourReminderPending(false);
          }
        }
      }

      // Stage 2: phone-only app-view offer (after onboarding/tour/skip or returning sign-in)
      final profile = ref.read(deviceProfileProvider);
      final currentMode = ref.read(experienceModeProvider);
      if (!_appViewOfferScheduled &&
          currentMode != ExperienceMode.app &&
          AppViewOfferStore.shouldShowOffer(isPhone: profile.isPhone)) {
        _appViewOfferScheduled = true;
        final choice = await showPhoneAppViewOfferSheet(context);
        if (!mounted) return;
        final savedChoice = choice == 'app' ? 'app' : 'web';
        AppViewOfferStore.save(savedChoice);
        if (savedChoice == 'app') {
          ref
              .read(experienceModeProvider.notifier)
              .setMode(ExperienceMode.app);
        }
      }

      // Stage 3: 4s demo reminder toast (guest only, after prior modals close)
      if (status is AuthGuest &&
          DemoSession.isTourReminderPending &&
          !DemoSession.hasShownReminderToast) {
        DemoSession.setTourReminderPending(false);
        DemoSession.markReminderToastShown();
        if (mounted) {
          setState(() => _showDemoReminderToast = true);
        }
      }
    } finally {
      _overlayQueueRunning = false;
    }
  }

  void _maybeShowSharingGate() {
    if (!mounted || _handledSharingGate) return;
    if (ref.read(authStateProvider) is! AuthGuest) return;
    try {
      final uri = GoRouterState.of(context).uri;
      if (uri.queryParameters['sharingGate'] == '1') {
        _handledSharingGate = true;
        SharingNeedsAccountSheet.show(context);
      }
    } catch (_) {}
  }

  void _maybePromptDisplayName(AuthStatus status) {
    if (!mounted) return;
    if (status is! AuthSignedIn) return;
    if (status.user.displayName.trim().isNotEmpty) return;
    if (ref.read(onboardingPendingProvider)) return;
    if (_promptedNameUserIds.contains(status.user.id)) return;
    final prefs = ref.read(sharedPreferencesProvider);
    if (prefs?.getBool(DisplayNamePromptSheet.dismissedPrefKey(status.user.id)) ==
        true) {
      return;
    }
    _promptedNameUserIds.add(status.user.id);
    DisplayNamePromptSheet.show(context, status.user.id);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AuthStatus>(authStateProvider, (_, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _maybePromptDisplayName(next);
        _processOverlayQueue(next);
      });
    });
    ref.listen<bool>(onboardingPendingProvider, (prev, next) {
      if (prev == true && next == false) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _processOverlayQueue(ref.read(authStateProvider));
        });
      }
    });
    final effective = ref.watch(effectiveExperienceProvider);
    final profile = ref.watch(deviceProfileProvider);
    final isLite = MotionTokens.isLiteEffects(context, profile);

    if (_previousExperience != null && _previousExperience != effective) {
      _controller.duration = isLite
          ? const Duration(milliseconds: 150)
          : const Duration(milliseconds: 300);
      _controller.forward(from: 0.0);
    }
    _previousExperience = effective;

    final child = effective == EffectiveExperience.web
        ? AdaptiveWebShell(
            key: const ValueKey('web_shell'),
            navigationShell: widget.navigationShell,
          )
        : AppShell(
            key: const ValueKey('app_shell'),
            navigationShell: widget.navigationShell,
          );

    final content = AnimatedBuilder(
      animation: _fadeAnimation,
      builder: (context, builtChild) {
        final t = _fadeAnimation.value;
        final dy = isLite ? 0.0 : (1.0 - t) * 12.0;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: builtChild,
          ),
        );
      },
      child: child,
    );

    if (!_showDemoReminderToast) return content;

    return Stack(
      children: [
        content,
        DemoReminderToast(
          bottomOffset: effective == EffectiveExperience.app ? 92 : 24,
          onDismissed: () {
            if (mounted) setState(() => _showDemoReminderToast = false);
          },
        ),
      ],
    );
  }
}

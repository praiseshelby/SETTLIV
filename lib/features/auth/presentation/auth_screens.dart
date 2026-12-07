import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/auth/auth_callback_classifier.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/layout/adaptive_layout.dart';
import '../../../core/profile/experience_mode.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/widgets/adaptive_presenter.dart';
import '../../../core/widgets/glass_segmented.dart';
import '../../../core/widgets/settliv_wordmark.dart';
import '../../../data/repositories/in_memory_app_repository.dart';
import '../../../supabase_config.dart';
import 'auth_colors.dart';
import 'widgets/auth_orbit_hero.dart';

enum AuthFormMode { signIn, signUp }
enum _AuthIdentifierTab { username, email }

class WelcomeAuthScreen extends StatelessWidget {
  final String? fromLocation;
  const WelcomeAuthScreen({super.key, this.fromLocation});

  @override
  Widget build(BuildContext context) {
    return AuthScreen(
      initialMode: AuthFormMode.signIn,
      fromLocation: fromLocation,
    );
  }
}

class AuthScreen extends ConsumerStatefulWidget {
  final AuthFormMode initialMode;
  final String? fromLocation;

  const AuthScreen({
    super.key,
    required this.initialMode,
    this.fromLocation,
  });

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen>
    with SingleTickerProviderStateMixin {
  late AuthFormMode _mode;
  _AuthIdentifierTab _tab = _AuthIdentifierTab.username;

  final _nameController = TextEditingController();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();
  final _otpController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameFocus = FocusNode();
  final _identifierFocus = FocusNode();
  final _passwordFocus = FocusNode();

  late final AnimationController _entranceCtrl;

  bool _obscurePassword = true;
  bool _consentChecked = false;
  bool _hasAttempted = false;
  bool _isSubmitting = false;
  bool _showForgotPanel = false;
  bool _showRecoveryCodeStep = false;
  bool _expiredLinkNeedsResend = false;
  bool _emailNotConfirmedNeedsResend = false;
  String? _resendEmail;
  int _resendCooldownSeconds = 0;
  Timer? _cooldownTimer;
  String? _formError;
  String? _infoMessage;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    final cb = SupabaseConfig.pendingCallbackResult;
    if (cb != null) {
      SupabaseConfig.pendingCallbackResult = null;
      if (cb.kind == AuthCallbackKind.signupConfirmed ||
          cb.kind == AuthCallbackKind.pkceVerifierMissing) {
        _infoMessage = authCallbackUserMessage(cb);
        _tab = _AuthIdentifierTab.email;
      } else if (cb.kind == AuthCallbackKind.emailLinkExpired) {
        _formError = authCallbackUserMessage(cb);
        _expiredLinkNeedsResend = true;
        _tab = _AuthIdentifierTab.email;
      } else {
        _formError = authCallbackUserMessage(cb);
      }
    }
    if (SupabaseConfig.pendingOAuthError != null) {
      _formError = SupabaseConfig.pendingOAuthError;
      SupabaseConfig.pendingOAuthError = null;
    }

    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    final isTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');
    if (isTest) {
      _entranceCtrl.value = 1.0;
    } else {
      _entranceCtrl.forward();
    }

    _nameController.addListener(_onFieldChanged);
    _identifierController.addListener(_onFieldChanged);
    _passwordController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(covariant AuthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialMode != widget.initialMode) {
      setState(() {
        _mode = widget.initialMode;
        _hasAttempted = false;
        _formError = null;
        _infoMessage = null;
      });
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _entranceCtrl.dispose();
    _nameController.dispose();
    _identifierController.dispose();
    _passwordController.dispose();
    _otpController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _identifierFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _startCooldown([int seconds = 60]) {
    _cooldownTimer?.cancel();
    setState(() => _resendCooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_resendCooldownSeconds <= 1) {
        t.cancel();
        setState(() => _resendCooldownSeconds = 0);
      } else {
        setState(() => _resendCooldownSeconds -= 1);
      }
    });
  }

  String _currentLayoutValue(WidgetRef ref) {
    final eff = ref.read(effectiveExperienceProvider);
    return eff == EffectiveExperience.app ? 'app' : 'web';
  }

  String? get _nameError {
    if (!_hasAttempted || _mode != AuthFormMode.signUp) return null;
    if (_nameController.text.trim().isEmpty) return 'Enter your full name';
    return null;
  }

  String? get _identifierError {
    if (!_hasAttempted) return null;
    final raw = _identifierController.text.trim();
    if (_tab == _AuthIdentifierTab.username) {
      return UsernameHelper.validate(raw);
    }
    if (raw.isEmpty) return 'Enter your email address';
    if (!raw.contains('@') || !raw.contains('.')) {
      return 'Enter a valid email address';
    }
    return null;
  }

  String? get _passwordError {
    if (!_hasAttempted) return null;
    final pw = _passwordController.text;
    if (pw.isEmpty) return 'Enter a password';
    if (pw.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  String? get _consentError {
    if (!_hasAttempted || _mode != AuthFormMode.signUp) return null;
    if (!_consentChecked) {
      return 'Agree to the Privacy policy to create an account';
    }
    return null;
  }

  bool get _isFormValid {
    final rawId = _identifierController.text.trim();
    final pw = _passwordController.text;
    final idValid = _tab == _AuthIdentifierTab.username
        ? UsernameHelper.validate(rawId) == null
        : (rawId.isNotEmpty && rawId.contains('@') && rawId.contains('.'));
    if (!idValid || pw.length < 8) return false;
    if (_mode == AuthFormMode.signUp) {
      if (_nameController.text.trim().isEmpty || !_consentChecked) return false;
    }
    return true;
  }

  Future<void> _submitPrimary() async {
    if (_isSubmitting) return;
    setState(() {
      _hasAttempted = true;
      _formError = null;
      _infoMessage = null;
    });

    if (_nameError != null ||
        _identifierError != null ||
        _passwordError != null ||
        _consentError != null) {
      return;
    }

    setState(() => _isSubmitting = true);
    HapticFeedback.mediumImpact();
    try {
      final notifier = ref.read(authStateProvider.notifier);
      final layout = _currentLayoutValue(ref);
      final identifier = _identifierController.text.trim();
      final password = _passwordController.text;

      if (_mode == AuthFormMode.signUp) {
        if (_tab == _AuthIdentifierTab.username) {
          await notifier.signUpWithUsername(
            fullName: _nameController.text.trim(),
            username: identifier,
            password: password,
            layout: layout,
          );
        } else {
          await notifier.signUpWithEmail(
            fullName: _nameController.text.trim(),
            email: identifier,
            password: password,
            layout: layout,
          );
        }
      } else {
        if (_tab == _AuthIdentifierTab.username) {
          await notifier.signInWithUsername(
            username: identifier,
            password: password,
          );
        } else {
          await notifier.signInWithEmail(
            email: identifier,
            password: password,
          );
        }
      }
    } catch (e) {
      final msg = AuthErrorMapper.map(
        e,
        isUsernameFlow: _tab == _AuthIdentifierTab.username,
      );
      if (mounted && msg != null) {
        final lower = msg.toLowerCase();
        setState(() {
          _formError = msg;
          if (lower.contains('confirm your email')) {
            _emailNotConfirmedNeedsResend = true;
            _resendEmail = _identifierController.text.trim();
          }
        });
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitGoogle() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _formError = null;
      _infoMessage = null;
    });
    try {
      await ref
          .read(authStateProvider.notifier)
          .signInWithGoogle(layout: _currentLayoutValue(ref));
    } catch (e) {
      final msg = AuthErrorMapper.map(e);
      if (mounted && msg != null) {
        setState(() => _formError = msg);
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitForgotPassword() async {
    if (_isSubmitting) return;
    final raw = _identifierController.text.trim();
    if (raw.isNotEmpty && !raw.contains('@')) {
      setState(() {
        _formError = 'Use Google or an email account if you want recovery.';
      });
      return;
    }
    if (raw.isEmpty) {
      setState(() {
        _showForgotPanel = true;
        _showRecoveryCodeStep = false;
        _formError = null;
        _infoMessage = null;
      });
      return;
    }
    setState(() {
      _showForgotPanel = true;
      _isSubmitting = true;
      _formError = null;
      _infoMessage = null;
    });
    try {
      await ref.read(authStateProvider.notifier).sendPasswordReset(email: raw);
      if (mounted) {
        setState(() {
          _infoMessage =
              "If an account exists for that email, we've sent a reset link and code.";
        });
        _startCooldown(60);
      }
    } catch (e) {
      final msg = AuthErrorMapper.map(e);
      if (mounted) {
        setState(() => _formError = msg ?? 'Could not send reset email.');
        if (msg != null && msg.contains('60 seconds')) {
          _startCooldown(60);
        }
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitResendSignup(String email) async {
    if (_isSubmitting || _resendCooldownSeconds > 0) return;
    final norm = email.trim();
    if (norm.isEmpty || !norm.contains('@')) {
      setState(() => _formError = 'Enter your email address first.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _formError = null;
      _infoMessage = null;
    });
    try {
      await ref
          .read(authStateProvider.notifier)
          .resendSignupConfirmation(email: norm);
      if (mounted) {
        setState(() {
          _infoMessage = 'Confirmation email sent to $norm.';
          _expiredLinkNeedsResend = false;
        });
        _startCooldown(60);
      }
    } catch (e) {
      final msg = AuthErrorMapper.map(e);
      if (mounted) {
        setState(() => _formError = msg ?? 'Could not resend email.');
        if (msg != null && msg.contains('60 seconds')) {
          _startCooldown(60);
        }
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitVerifySignupOtp(String email) async {
    if (_isSubmitting) return;
    final token = _otpController.text.trim();
    if (token.length < 6) {
      setState(() => _formError = 'Enter the 6-digit code from your email.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _formError = null;
    });
    try {
      await ref
          .read(authStateProvider.notifier)
          .verifySignupOtp(email: email, token: token);
    } catch (e) {
      final msg = AuthErrorMapper.map(e);
      if (mounted) {
        setState(() => _formError = msg ?? 'Invalid or expired code.');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _submitVerifyRecoveryAndReset() async {
    if (_isSubmitting) return;
    final email = _identifierController.text.trim();
    final token = _otpController.text.trim();
    final pw = _newPasswordController.text;
    final confirm = _confirmPasswordController.text;
    if (email.isEmpty || !email.contains('@')) {
      setState(() => _formError = 'Enter your email address.');
      return;
    }
    if (token.length < 6) {
      setState(() => _formError = 'Enter the 6-digit code from your email.');
      return;
    }
    if (pw.length < 8) {
      setState(() => _formError = 'Password must be at least 8 characters.');
      return;
    }
    if (pw != confirm) {
      setState(() => _formError = 'Passwords do not match.');
      return;
    }
    setState(() {
      _isSubmitting = true;
      _formError = null;
    });
    try {
      final notifier = ref.read(authStateProvider.notifier);
      await notifier.verifyRecoveryOtp(email: email, token: token);
      await notifier.updatePassword(newPassword: pw);
      if (mounted) {
        setState(() {
          _showForgotPanel = false;
          _showRecoveryCodeStep = false;
        });
      }
    } catch (e) {
      final msg = AuthErrorMapper.map(e);
      if (mounted) {
        setState(() => _formError = msg ?? 'Invalid or expired code.');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _exploreAsGuest() async {
    if (_isSubmitting) return;
    final prefs = ref.read(sharedPreferencesProvider);
    final alreadyOffered =
        prefs?.getBool(OnboardingPendingNotifier.guestOfferShownKey) ?? false;

    if (!alreadyOffered && mounted) {
      final choice = await AdaptivePresenter.show<String>(
        context: context,
        title: 'Want a one-minute tour?',
        maxWidth: 420,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'See how Settliv works before you dive in.',
                style: AppTypography.body.copyWith(
                  color: context.settliv.muted,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: context.settliv.primaryButtonBg,
                    foregroundColor: context.settliv.primaryButtonText,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.of(context).pop('tour'),
                  child: const Text(
                    'Take the tour',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop('skip'),
                  child: Text(
                    'Skip to app',
                    style: AppTypography.bodySemiBold.copyWith(
                      color: context.settliv.muted,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      if (!mounted) return;
      if (choice == 'tour') {
        await ref.read(onboardingPendingProvider.notifier).startGuestTour();
        await ref.read(authStateProvider.notifier).enterGuestMode();
        if (mounted) context.go('/tour');
        return;
      }
      await ref.read(onboardingPendingProvider.notifier).markGuestTourOffered();
    }

    await ref.read(authStateProvider.notifier).enterGuestMode();
    if (mounted) {
      final router = GoRouter.maybeOf(context);
      final dest = widget.fromLocation;
      if (dest != null &&
          dest.startsWith('/') &&
          !dest.startsWith('/welcome') &&
          !dest.startsWith('/signin') &&
          !dest.startsWith('/signup')) {
        router?.go(dest);
      } else {
        router?.go('/');
      }
    }
  }

  Future<void> _openLandingHome() async {
    final uri = Uri.tryParse('${Uri.base.origin}/');
    if (uri != null) {
      await launchUrl(uri, webOnlyWindowName: '_self');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.settliv;
    final authStatus = ref.watch(authStateProvider);
    final authRepo = ref.watch(authRepositoryProvider);
    final layoutClass = AdaptiveLayout.of(context);
    final effectiveExp = ref.watch(effectiveExperienceProvider);
    final isExpandedWeb =
        effectiveExp == EffectiveExperience.web && layoutClass == LayoutClass.expanded;
    final showUnconfiguredNote =
        !SupabaseConfig.isSupabaseConfigured && authRepo == null;

    final prefs = ref.watch(sharedPreferencesProvider);
    final hasSavedTheme = prefs?.getString('settliv_theme_mode') != null;
    final isDesktopWeb = kIsWeb &&
        defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS;
    final isDark = (isDesktopWeb && !hasSavedTheme) ? false : theme.isDark;
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    if (authStatus is AuthConfirmationPending) {
      return _buildConfirmationPendingScaffold(
        context,
        theme,
        authStatus,
        isDark: isDark,
      );
    }

    final formCard = _buildFormBody(
      context: context,
      theme: theme,
      isDark: isDark,
      showUnconfiguredNote: showUnconfiguredNote,
    );

    final rightBg = isDark ? AuthColors.ink800 : AuthColors.paper;
    final cardSurface = isDark ? AuthColors.ink700Glass : AuthColors.white;
    final cardBorder =
        isDark ? AuthColors.hairlineDark : AuthColors.hairlinePaper;

    final cardContainer = Material(
      color: cardSurface,
      shape: BeveledRectangleBorder(
        borderRadius: const BorderRadius.only(topRight: Radius.circular(18)),
        side: BorderSide(color: cardBorder, width: 1),
      ),
      child: Padding(
        padding: EdgeInsets.all(isExpandedWeb ? 32 : 18),
        child: formCard,
      ),
    );

    final animatedCard = disableAnimations
        ? cardContainer
        : AnimatedBuilder(
            animation: _entranceCtrl,
            builder: (context, child) {
              final t = Curves.easeOutCubic.transform(_entranceCtrl.value);
              return Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 12 * (1 - t)),
                  child: child,
                ),
              );
            },
            child: cardContainer,
          );

    const leftHero = AuthOrbitHero(compact: false);
    final animatedLeft = disableAnimations
        ? leftHero
        : FadeTransition(opacity: _entranceCtrl, child: leftHero);

    final showBackToHome = kIsWeb;

    return Scaffold(
      backgroundColor: rightBg,
      resizeToAvoidBottomInset: true,
      body: isExpandedWeb
          ? Row(
              children: [
                Expanded(flex: 46, child: animatedLeft),
                Expanded(
                  flex: 54,
                  child: Container(
                    color: rightBg,
                    child: SafeArea(
                      child: Stack(
                        children: [
                          if (showBackToHome)
                            Positioned(
                              top: 20,
                              left: 24,
                              child: _BackToHomeLink(
                                isDark: isDark,
                                onPressed: _openLandingHome,
                              ),
                            ),
                          Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.all(32),
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 440),
                                child: animatedCard,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            )
          : SafeArea(
              child: Column(
                children: [
                  const AuthOrbitHero(compact: true),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    10,
                    16,
                    20 + MediaQuery.viewInsetsOf(context).bottom,
                  ),
                      child: Column(
                        children: [
                          if (showBackToHome)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _BackToHomeLink(
                                  isDark: isDark,
                                  onPressed: _openLandingHome,
                                ),
                              ),
                            ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: cardContainer,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildConfirmationPendingScaffold(
    BuildContext context,
    SettlivThemeExtension theme,
    AuthConfirmationPending pending, {
    required bool isDark,
  }) {
    final bgColor = isDark ? AuthColors.ink800 : AuthColors.paper;
    final cardSurface = isDark ? AuthColors.ink700Glass : AuthColors.white;
    final cardBorder =
        isDark ? AuthColors.hairlineDark : AuthColors.hairlinePaper;
    final inkColor = isDark ? AuthColors.white : AuthColors.ink900;
    final ink2Color =
        isDark ? AuthColors.text2OnDark : AuthColors.text2OnPaper;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Container(
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: cardBorder, width: 1),
                ),
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: SettlivWordmark(fontSize: 22)),
                    const SizedBox(height: 20),
                    const Icon(
                      Icons.mark_email_read_outlined,
                      size: 40,
                      color: AuthColors.emerald,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Check your email',
                      textAlign: TextAlign.center,
                      style: AppTypography.titleLarge.copyWith(
                        color: inkColor,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'We sent a confirmation link and 6-digit code to ${pending.email}.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(color: ink2Color),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      style: TextStyle(color: inkColor, letterSpacing: 4),
                      textAlign: TextAlign.center,
                      decoration: const InputDecoration(
                        labelText: 'Enter the 6-digit code',
                        counterText: '',
                      ),
                    ),
                    if (_formError != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _formError!,
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: isDark
                              ? AuthColors.coral
                              : AuthColors.errorOnPaper,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    if (_infoMessage != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _infoMessage!,
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: isDark
                              ? AuthColors.emerald
                              : AuthColors.emeraldDeep,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AuthColors.emerald,
                          foregroundColor: AuthColors.ink900,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: _isSubmitting
                            ? null
                            : () => _submitVerifySignupOtp(pending.email),
                        child: const Text(
                          'Confirm email',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        TextButton(
                          onPressed: (_isSubmitting || _resendCooldownSeconds > 0)
                              ? null
                              : () => _submitResendSignup(pending.email),
                          child: Text(
                            _resendCooldownSeconds > 0
                                ? 'Resend (${_resendCooldownSeconds}s)'
                                : 'Resend',
                          ),
                        ),
                        TextButton(
                          onPressed: _isSubmitting
                              ? null
                              : () {
                                  ref
                                      .read(authStateProvider.notifier)
                                      .clearConfirmationPending();
                                  setState(() {
                                    _mode = AuthFormMode.signUp;
                                    _formError = null;
                                    _infoMessage = null;
                                  });
                                },
                          child: const Text('Use a different email'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormBody({
    required BuildContext context,
    required SettlivThemeExtension theme,
    required bool isDark,
    required bool showUnconfiguredNote,
  }) {
    final isSignUp = _mode == AuthFormMode.signUp;
    final disableAnimations =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final inkColor = isDark ? AuthColors.white : AuthColors.ink900;
    final ink2Color =
        isDark ? AuthColors.text2OnDark : AuthColors.text2OnPaper;
    final errorColor = isDark ? AuthColors.coral : AuthColors.errorOnPaper;
    final linkColor = isDark ? AuthColors.emerald : AuthColors.emeraldDeep;
    final hairlineColor =
        isDark ? AuthColors.hairlineDark : AuthColors.hairlinePaper;
    final fieldFill = isDark ? AuthColors.ink900 : AuthColors.paper;

    if (_showForgotPanel) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Reset your password',
            textAlign: TextAlign.center,
            style: AppTypography.titleLarge.copyWith(
              color: inkColor,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _showRecoveryCodeStep
                ? 'Enter the 6-digit code from your email and choose a new password.'
                : 'Enter your account email to receive a reset link and 6-digit code.',
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(color: ink2Color),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _identifierController,
            keyboardType: TextInputType.emailAddress,
            style: TextStyle(color: inkColor),
            decoration: const InputDecoration(labelText: 'Email address'),
          ),
          if (_showRecoveryCodeStep) ...[
            const SizedBox(height: 12),
            TextField(
              controller: _otpController,
              keyboardType: TextInputType.number,
              maxLength: 6,
              style: TextStyle(color: inkColor, letterSpacing: 4),
              decoration: const InputDecoration(
                labelText: '6-digit code',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _newPasswordController,
              obscureText: true,
              style: TextStyle(color: inkColor),
              decoration: const InputDecoration(labelText: 'New password'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              style: TextStyle(color: inkColor),
              decoration: const InputDecoration(labelText: 'Confirm password'),
            ),
          ],
          if (_formError != null) ...[
            const SizedBox(height: 10),
            Text(
              _formError!,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: errorColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          if (_infoMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _infoMessage!,
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: linkColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AuthColors.emerald,
                foregroundColor: AuthColors.ink900,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isSubmitting
                  ? null
                  : (_showRecoveryCodeStep
                      ? _submitVerifyRecoveryAndReset
                      : _submitForgotPassword),
              child: Text(
                _showRecoveryCodeStep
                    ? 'Reset password'
                    : (_resendCooldownSeconds > 0
                        ? 'Resend (${_resendCooldownSeconds}s)'
                        : 'Send reset link & code'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _isSubmitting
                ? null
                : () => setState(() {
                      _showRecoveryCodeStep = !_showRecoveryCodeStep;
                      _formError = null;
                    }),
            child: Text(
              _showRecoveryCodeStep
                  ? 'Send reset link instead'
                  : 'Enter the 6-digit code from the email',
              style: AppTypography.caption.copyWith(color: linkColor),
            ),
          ),
          TextButton(
            onPressed: _isSubmitting
                ? null
                : () => setState(() {
                      _showForgotPanel = false;
                      _showRecoveryCodeStep = false;
                      _formError = null;
                      _infoMessage = null;
                    }),
            child: Text(
              'Back to sign in',
              style: AppTypography.caption.copyWith(color: ink2Color),
            ),
          ),
        ],
      );
    }

    return AnimatedSize(
      duration:
          disableAnimations ? Duration.zero : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 180),
        child: Column(
          key: ValueKey(_mode),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isSignUp ? 'Create your account' : 'Sign in to Settliv',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: AppTypography.fontBrand,
                fontFamilyFallback: AppTypography.brandFallback,
                color: inkColor,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 20),

            if (showUnconfiguredNote) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: fieldFill,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: hairlineColor),
                ),
                child: Text(
                  'Cloud accounts are not set up in this build',
                  textAlign: TextAlign.center,
                  style: AppTypography.caption.copyWith(
                    color: ink2Color,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Continue with Google (52px outlined)
            SizedBox(
              height: 52,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor:
                      isDark ? AuthColors.ink900 : AuthColors.white,
                  foregroundColor: inkColor,
                  side: BorderSide(color: hairlineColor),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _isSubmitting ? null : _submitGoogle,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CustomPaint(
                        painter: _GoogleGMarkPainter(
                          blue: theme.accent,
                          red: theme.coral,
                          yellow: theme.saffron,
                          green: theme.emerald,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Continue with Google',
                          style: TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // "or" divider
            Row(
              children: [
                Expanded(child: Divider(color: hairlineColor, height: 1)),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or',
                    style: AppTypography.caption.copyWith(color: ink2Color),
                  ),
                ),
                Expanded(child: Divider(color: hairlineColor, height: 1)),
              ],
            ),
            const SizedBox(height: 16),

            // Segmented control: Username | Email (200ms sliding thumb)
            GlassSegmented<_AuthIdentifierTab>(
              values: const [
                _AuthIdentifierTab.username,
                _AuthIdentifierTab.email
              ],
              labels: const ['Username', 'Email'],
              selectedValue: _tab,
              onValueChanged: (next) {
                setState(() {
                  _tab = next;
                  _hasAttempted = false;
                  _formError = null;
                  _infoMessage = null;
                });
              },
            ),
            const SizedBox(height: 16),

            if (isSignUp) ...[
              _AuthLabeledField(
                label: 'Full name',
                controller: _nameController,
                focusNode: _nameFocus,
                autofocus: true,
                autofillHints: const [AutofillHints.name],
                textInputAction: TextInputAction.next,
                errorText: _nameError,
                inkColor: inkColor,
                labelColor: ink2Color,
                errorColor: errorColor,
                fillColor: fieldFill,
                hairlineColor: hairlineColor,
              ),
              const SizedBox(height: 12),
            ],

            _AuthLabeledField(
              label:
                  _tab == _AuthIdentifierTab.username ? 'Username' : 'Email',
              hint: _tab == _AuthIdentifierTab.username
                  ? 'your_username'
                  : 'you@example.com',
              controller: _identifierController,
              focusNode: _identifierFocus,
              autofocus: !isSignUp,
              autofillHints: _tab == _AuthIdentifierTab.email
                  ? const [AutofillHints.email]
                  : const [AutofillHints.username],
              keyboardType: _tab == _AuthIdentifierTab.email
                  ? TextInputType.emailAddress
                  : TextInputType.text,
              textInputAction: TextInputAction.next,
              errorText: _identifierError,
              inkColor: inkColor,
              labelColor: ink2Color,
              errorColor: errorColor,
              fillColor: fieldFill,
              hairlineColor: hairlineColor,
            ),
            const SizedBox(height: 12),

            _AuthLabeledField(
              label: 'Password',
              controller: _passwordController,
              focusNode: _passwordFocus,
              obscureText: _obscurePassword,
              autofillHints: isSignUp
                  ? const [AutofillHints.newPassword]
                  : const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submitPrimary(),
              errorText: _passwordError,
              inkColor: inkColor,
              labelColor: ink2Color,
              errorColor: errorColor,
              fillColor: fieldFill,
              hairlineColor: hairlineColor,
              suffixIcon: IconButton(
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: ink2Color,
                ),
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              ),
            ),

            if (!isSignUp) ...[
              const SizedBox(height: 8),
              if (_tab == _AuthIdentifierTab.email)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _isSubmitting ? null : _submitForgotPassword,
                    style:
                        TextButton.styleFrom(minimumSize: const Size(48, 48)),
                    child: Text(
                      'Forgot password?',
                      style: AppTypography.caption.copyWith(
                        color: linkColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Username accounts have no email, so passwords cannot be reset. Use Google or email if you want recovery.',
                    style: AppTypography.caption.copyWith(
                      color: ink2Color,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],

            if (isSignUp) ...[
              const SizedBox(height: 14),
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () =>
                    setState(() => _consentChecked = !_consentChecked),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: _consentChecked,
                            activeColor: AuthColors.emeraldDeep,
                            checkColor: AuthColors.white,
                            side: BorderSide(color: ink2Color, width: 1.5),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                            onChanged: (v) => setState(
                                () => _consentChecked = v ?? false),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            style: AppTypography.caption.copyWith(
                              color: ink2Color,
                              height: 1.4,
                            ),
                            children: [
                              const TextSpan(text: 'I agree to the '),
                              TextSpan(
                                text: 'Privacy policy',
                                style: AppTypography.caption.copyWith(
                                  color: linkColor,
                                  fontWeight: FontWeight.w700,
                                  decoration: TextDecoration.underline,
                                  decorationColor: linkColor,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () => context.push('/privacy'),
                              ),
                              const TextSpan(
                                text:
                                    ' and let Settliv store my account and ledger data',
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_consentError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _consentError!,
                    style: AppTypography.caption.copyWith(color: errorColor),
                  ),
                ),
            ],

            if (_formError != null) ...[
              const SizedBox(height: 8),
              Text(
                _formError!,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: errorColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (_expiredLinkNeedsResend || _emailNotConfirmedNeedsResend)
                Center(
                  child: TextButton(
                    onPressed: (_isSubmitting || _resendCooldownSeconds > 0)
                        ? null
                        : () => _submitResendSignup(
                              _resendEmail ?? _identifierController.text,
                            ),
                    child: Text(
                      _resendCooldownSeconds > 0
                          ? 'Send a new link (${_resendCooldownSeconds}s)'
                          : 'Send a new link',
                      style: AppTypography.caption.copyWith(
                        color: linkColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
            if (_infoMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                _infoMessage!,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: linkColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: 16),

            // Primary Submit Button (emerald fill, pressed emerald-deep, 40% emerald when invalid)
            SizedBox(
              height: 52,
              child: ElevatedButton(
                style: ButtonStyle(
                  backgroundColor: WidgetStateProperty.resolveWith((states) {
                    if (states.contains(WidgetState.pressed)) {
                      return AuthColors.emeraldDeep;
                    }
                    return _isFormValid
                        ? AuthColors.emerald
                        : AuthColors.emeraldDisabled;
                  }),
                  foregroundColor: const WidgetStatePropertyAll(AuthColors.ink900),
                  elevation: const WidgetStatePropertyAll(0),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                onPressed: _isSubmitting ? null : _submitPrimary,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AuthColors.ink900,
                        ),
                      )
                    : FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          isSignUp ? 'Create account' : 'Sign in',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 8),

            // Quiet switch link
            Center(
              child: TextButton(
                onPressed: _isSubmitting
                    ? null
                    : () {
                        setState(() {
                          _mode = isSignUp
                              ? AuthFormMode.signIn
                              : AuthFormMode.signUp;
                          _hasAttempted = false;
                          _formError = null;
                          _infoMessage = null;
                        });
                      },
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: Text(
                  isSignUp
                      ? 'Already have an account? Sign in'
                      : 'New to Settliv? Create account',
                  style: AppTypography.caption.copyWith(
                    color: ink2Color,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.underline,
                    decorationColor: ink2Color,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),

            // Explore without an account
            SizedBox(
              height: 48,
              child: TextButton(
                onPressed: _isSubmitting ? null : _exploreAsGuest,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Explore without an account',
                    style:
                        AppTypography.bodySemiBold.copyWith(color: inkColor),
                  ),
                ),
              ),
            ),
            Text(
              'Demo data stays on this device.',
              textAlign: TextAlign.center,
              style: AppTypography.caption.copyWith(
                color: ink2Color,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackToHomeLink extends StatelessWidget {
  final bool isDark;
  final VoidCallback onPressed;

  const _BackToHomeLink({required this.isDark, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final color = isDark ? AuthColors.text2OnDark : AuthColors.text2OnPaper;
    return TextButton.icon(
      onPressed: onPressed,
      icon: Icon(Icons.arrow_back_rounded, size: 16, color: color),
      label: Text(
        'Back to home',
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _AuthLabeledField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool autofocus;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final String? errorText;
  final Widget? suffixIcon;
  final Iterable<String>? autofillHints;
  final Color inkColor;
  final Color labelColor;
  final Color errorColor;
  final Color fillColor;
  final Color hairlineColor;

  const _AuthLabeledField({
    required this.label,
    this.hint,
    required this.controller,
    required this.focusNode,
    this.autofocus = false,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.errorText,
    this.suffixIcon,
    this.autofillHints,
    required this.inkColor,
    required this.labelColor,
    required this.errorColor,
    required this.fillColor,
    required this.hairlineColor,
  });

  @override
  State<_AuthLabeledField> createState() => _AuthLabeledFieldState();
}

class _AuthLabeledFieldState extends State<_AuthLabeledField> {
  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final focused = widget.focusNode.hasFocus;
    final hasError = widget.errorText != null;
    final borderColor = hasError
        ? widget.errorColor
        : focused
            ? AuthColors.emeraldDeep
            : widget.hairlineColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: AppTypography.caption.copyWith(
            color: widget.labelColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          constraints: const BoxConstraints(minHeight: 52),
          decoration: BoxDecoration(
            color: widget.fillColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: borderColor,
              width: focused || hasError ? 1.5 : 1.0,
            ),
            boxShadow: focused && !hasError
                ? const [
                    BoxShadow(
                      color: AuthColors.emeraldFocusRing,
                      spreadRadius: 3,
                      blurRadius: 0,
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            autofocus: widget.autofocus,
            autofillHints: widget.autofillHints,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onSubmitted: widget.onSubmitted,
            scrollPadding: const EdgeInsets.only(bottom: 120),
            style: AppTypography.body.copyWith(color: widget.inkColor),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle:
                  TextStyle(color: widget.labelColor.withOpacity(0.6)),
              suffixIcon: widget.suffixIcon,
              border: InputBorder.none,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            ),
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: 6),
          Text(
            widget.errorText!,
            style: AppTypography.caption.copyWith(
              color: widget.errorColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ],
    );
  }
}

class _GoogleGMarkPainter extends CustomPainter {
  final Color blue;
  final Color red;
  final Color yellow;
  final Color green;

  const _GoogleGMarkPainter({
    required this.blue,
    required this.red,
    required this.yellow,
    required this.green,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.18;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - stroke) / 2,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(rect, -0.35, 1.45, false, paint..color = blue);
    canvas.drawArc(rect, 1.10, 1.35, false, paint..color = green);
    canvas.drawArc(rect, 2.45, 1.15, false, paint..color = yellow);
    canvas.drawArc(rect, 3.60, 2.00, false, paint..color = red);

    canvas.drawLine(
      Offset(size.width * 0.52, size.height * 0.50),
      Offset(size.width * 0.92, size.height * 0.50),
      Paint()
        ..color = blue
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleGMarkPainter oldDelegate) =>
      blue != oldDelegate.blue ||
      red != oldDelegate.red ||
      yellow != oldDelegate.yellow ||
      green != oldDelegate.green;
}

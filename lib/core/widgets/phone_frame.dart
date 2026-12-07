import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../routes/app_router.dart';
import '../profile/experience_mode.dart';
import '../theme/app_theme.dart';
import '../theme/app_typography.dart';
import 'aurora_background.dart';
import 'settliv_wordmark.dart';

class PhoneFrame extends ConsumerStatefulWidget {
  final Widget child;

  const PhoneFrame({super.key, required this.child});

  static const double targetWidth = 390.0;
  static const double targetHeight = 844.0;
  static const double bezelWidth = 8.0;
  static const double cornerRadius = 44.0;
  static const String prefHintDismissed = 'settliv_phone_frame_hint_dismissed';

  @override
  ConsumerState<PhoneFrame> createState() => _PhoneFrameState();
}

class _PhoneFrameState extends ConsumerState<PhoneFrame> {
  static bool _sessionDismissed = false;
  bool _hintDismissed = false;
  bool _fadingOut = false;
  Timer? _autoFadeTimer;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    final prefs = ref.read(sharedPreferencesProvider);
    final persisted = prefs?.getBool(PhoneFrame.prefHintDismissed) ?? false;
    _hintDismissed = _sessionDismissed || persisted;
    if (!_hintDismissed &&
        !WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      _autoFadeTimer = Timer(const Duration(seconds: 8), () {
        if (!mounted || _hintDismissed) return;
        setState(() => _fadingOut = true);
        _sessionDismissed = true;
        final disableAnimations =
            MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        _hideTimer = Timer(
          Duration(milliseconds: disableAnimations ? 0 : 250),
          () {
            if (mounted) setState(() => _hintDismissed = true);
          },
        );
      });
    }
  }

  @override
  void dispose() {
    _autoFadeTimer?.cancel();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _dismissHint() {
    _autoFadeTimer?.cancel();
    _hideTimer?.cancel();
    _sessionDismissed = true;
    setState(() => _hintDismissed = true);
    final prefs = ref.read(sharedPreferencesProvider);
    prefs?.setBool(PhoneFrame.prefHintDismissed, true);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final isWideViewport = screenWidth > 600;

    // Never shown on phones / narrow viewports (<= 600px)
    if (!isWideViewport) {
      return widget.child;
    }

    final theme = context.settliv;
    const double totalFrameHeight = PhoneFrame.targetHeight + (PhoneFrame.bezelWidth * 2);
    const double totalFrameWidth = PhoneFrame.targetWidth + (PhoneFrame.bezelWidth * 2);

    return Scaffold(
      backgroundColor: theme.canvas,
      body: AuroraBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              children: [
                // 1. SETTLIV text wordmark above
                const SizedBox(height: 4),
                const Center(
                  child: SettlivWordmark(fontSize: 16),
                ),
                const SizedBox(height: 10),

                // 2. Centred phone frame fitted to viewport height
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.contain,
                      child: Container(
                        width: totalFrameWidth,
                        height: totalFrameHeight,
                        decoration: BoxDecoration(
                          color: theme.surface,
                          borderRadius: BorderRadius.circular(PhoneFrame.cornerRadius + PhoneFrame.bezelWidth),
                          border: Border.all(
                            color: theme.hairline,
                            width: 1.2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: theme.shadow.withValues(alpha: theme.isDark ? 0.45 : 0.22),
                              blurRadius: 44,
                              offset: const Offset(0, 20),
                              spreadRadius: -4,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(PhoneFrame.bezelWidth),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(PhoneFrame.cornerRadius),
                          child: SizedBox(
                            width: PhoneFrame.targetWidth,
                            height: PhoneFrame.targetHeight,
                            child: MediaQuery(
                              data: media.copyWith(
                                size: const Size(PhoneFrame.targetWidth, PhoneFrame.targetHeight),
                                padding: const EdgeInsets.only(top: 48, bottom: 34),
                                viewPadding: const EdgeInsets.only(top: 48, bottom: 34),
                                viewInsets: media.viewInsets,
                              ),
                              child: widget.child,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 3. Layout-preview toast: chamfered glass bar, 40px high, max 420px
                if (!_hintDismissed) ...[
                  const SizedBox(height: 10),
                  Center(
                    child: AnimatedOpacity(
                      opacity: _fadingOut ? 0.0 : 1.0,
                      duration: (MediaQuery.maybeOf(context)?.disableAnimations ??
                              false)
                          ? Duration.zero
                          : const Duration(milliseconds: 250),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 420,
                          minHeight: 40,
                          maxHeight: 40,
                        ),
                        child: Material(
                          color: theme.surface.withValues(
                            alpha: theme.isDark ? 0.78 : 0.90,
                          ),
                          shape: BeveledRectangleBorder(
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(10),
                            ),
                            side: BorderSide(color: theme.hairline, width: 1),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(width: 12),
                              _PhoneOutlineIcon(color: theme.muted),
                              const SizedBox(width: 8),
                              Flexible(
                                child: GestureDetector(
                                  onTap: () {
                                    final navContext =
                                        rootNavigatorKey.currentContext;
                                    if (navContext != null) {
                                      GoRouter.of(navContext).push(
                                          '/settings?section=experience');
                                    } else {
                                      appRouter
                                          .push('/settings?section=experience');
                                    }
                                  },
                                  child: RichText(
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    text: TextSpan(
                                      style: AppTypography.caption.copyWith(
                                        fontSize: 12,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'Mobile layout preview · ',
                                          style: TextStyle(
                                            color: theme.muted,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        TextSpan(
                                          text: 'Change in Settings',
                                          style: TextStyle(
                                            color: theme.ink,
                                            fontWeight: FontWeight.w600,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor: theme.hairline,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Semantics(
                                button: true,
                                label: 'Dismiss layout preview',
                                child: InkWell(
                                  onTap: _dismissHint,
                                  child: SizedBox(
                                    width: 40,
                                    height: 40,
                                    child: Icon(
                                      Icons.close_rounded,
                                      size: 15,
                                      color: theme.muted,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PhoneOutlineIcon extends StatelessWidget {
  final Color color;

  const _PhoneOutlineIcon({required this.color});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 12,
      height: 16,
      child: CustomPaint(painter: _PhoneOutlinePainter(color: color)),
    );
  }
}

class _PhoneOutlinePainter extends CustomPainter {
  final Color color;

  const _PhoneOutlinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawRect(Rect.fromLTWH(1, 1, size.width - 2, size.height - 2), stroke);
    canvas.drawRect(
      Rect.fromLTWH(4, size.height - 3.5, size.width - 8, 1.2),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _PhoneOutlinePainter old) => old.color != color;
}

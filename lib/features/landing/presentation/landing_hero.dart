import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_colors.dart';
import 'landing_controller.dart';
import 'landing_craft_primitives.dart';
import 'landing_stage_scenes.dart';
import 'landing_theme.dart';

class LandingHeroSection extends StatefulWidget {
  final LandingController controller;

  const LandingHeroSection({
    super.key,
    required this.controller,
  });

  @override
  State<LandingHeroSection> createState() => _LandingHeroSectionState();
}

class _LandingHeroSectionState extends State<LandingHeroSection>
    with TickerProviderStateMixin {
  late final AnimationController _entranceCtrl;
  late final AnimationController _floatCtrl;
  late final AnimationController _ambientCtrl;
  late final AnimationController _sceneProgressCtrl;

  int _sceneIndex = 0;
  bool _isHoveringStage = false;
  Offset _hoverNorm = Offset.zero;
  Timer? _sceneTimer;

  @override
  void initState() {
    super.initState();
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 640),
    )..forward();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat();

    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 14000),
    )..repeat();

    _sceneProgressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5500),
    )..forward();

    _startSceneTimer();
  }

  void _startSceneTimer() {
    _sceneTimer?.cancel();
    _sceneTimer = Timer.periodic(const Duration(milliseconds: 5500), (_) {
      if (!mounted || _isHoveringStage) return;
      _selectScene((_sceneIndex + 1) % kLandingScenes.length);
    });
  }

  void _selectScene(int index) {
    if (!mounted) return;
    setState(() => _sceneIndex = index);
    _sceneProgressCtrl
      ..reset()
      ..forward();
  }

  void _onStageHoverEnter() {
    if (!mounted) return;
    setState(() => _isHoveringStage = true);
    _sceneProgressCtrl.stop();
  }

  void _onStageHoverExit() {
    if (!mounted) return;
    setState(() {
      _isHoveringStage = false;
      _hoverNorm = Offset.zero;
    });
    _sceneProgressCtrl.forward();
  }

  void _onStageHoverMove(PointerEvent event, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    final nx = ((event.localPosition.dx / size.width) * 2 - 1).clamp(-1.0, 1.0);
    final ny = ((event.localPosition.dy / size.height) * 2 - 1).clamp(-1.0, 1.0);
    setState(() => _hoverNorm = Offset(nx, ny));
  }

  @override
  void dispose() {
    _sceneTimer?.cancel();
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    _ambientCtrl.dispose();
    _sceneProgressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isCompactStack = width < 900 || (width <= 960 && textScale > 1.2);
    final isHorizontalRail = width < 1100;

    return Stack(
      children: [
        const Positioned.fill(
          child: RepaintBoundary(
            child: _HeroBackdrop(),
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: LandingPalette.maxContentWidth,
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                isCompactStack ? 96 : (size.height <= 800 ? 84 : 96),
                24,
                isCompactStack ? 56 : (size.height <= 800 ? 28 : 48),
              ),
              child: isCompactStack
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildCopyColumn(width, disableAnimations),
                        const SizedBox(height: 36),
                        _buildStage(
                          height: 440,
                          disableAnimations: disableAnimations,
                        ),
                        const SizedBox(height: 20),
                        _buildRail(isHorizontal: true, disableAnimations: disableAnimations),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 5,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 28),
                                child: _buildCopyColumn(width, disableAnimations),
                              ),
                            ),
                            Expanded(
                              flex: 7,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: _buildStage(
                                      height: 560,
                                      disableAnimations: disableAnimations,
                                    ),
                                  ),
                                  if (!isHorizontalRail) ...[
                                    const SizedBox(width: 20),
                                    SizedBox(
                                      width: 196,
                                      child: _buildRail(
                                        isHorizontal: false,
                                        disableAnimations: disableAnimations,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),
                        if (isHorizontalRail) ...[
                          const SizedBox(height: 24),
                          _buildRail(
                            isHorizontal: true,
                            disableAnimations: disableAnimations,
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCopyColumn(double viewportWidth, bool disableAnimations) {
    final h1Size = viewportWidth <= 1440
        ? (viewportWidth * 0.048).clamp(64.0, 96.0)
        : (viewportWidth * 0.056).clamp(96.0, 112.0);
    final h1Style = TextStyle(
      fontFamily: AppTypography.fontBrand,
      fontFamilyFallback: AppTypography.brandFallback,
      fontSize: h1Size,
      fontWeight: FontWeight.w800,
      color: LandingColors.ink,
      letterSpacing: h1Size * -0.03,
      height: 1.02,
    );

    Widget wrapReveal({
      required double start,
      required double end,
      required Widget child,
    }) {
      if (disableAnimations) return child;
      final anim = CurvedAnimation(
        parent: _entranceCtrl,
        curve: Interval(start, end, curve: LandingPalette.ease),
      );
      return ClipRect(
        child: AnimatedBuilder(
          animation: anim,
          builder: (context, c) {
            return FractionalTranslation(
              translation: Offset(0, (1 - anim.value) * 0.45),
              child: Opacity(opacity: anim.value, child: c),
            );
          },
          child: child,
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        LandingMaskedLines(
          progress: disableAnimations ? null : _entranceCtrl,
          disableAnimations: disableAnimations,
          lines: [
            Text('Shared expenses,', style: h1Style),
            _EmeraldUnderlinedPhrase(
              text: 'settled cleanly.',
              style: h1Style,
              progress: disableAnimations ? null : _entranceCtrl,
            ),
          ],
        ),
        const SizedBox(height: 16),
        wrapReveal(
          start: 0.20,
          end: 0.85,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: const Text(
              'India-first expense splitting with UPI settlement. Free core. No ads.',
              style: TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 22,
                fontWeight: FontWeight.w400,
                color: LandingColors.ink2,
                height: 1.45,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        wrapReveal(
          start: 0.34,
          end: 1.0,
          child: Wrap(
            spacing: 14,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () => context.go('/signup'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LandingColors.azure,
                    foregroundColor: LandingColors.surface,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ).copyWith(
                    backgroundColor: WidgetStateProperty.resolveWith((states) {
                      if (states.contains(WidgetState.pressed)) {
                        return LandingColors.azurePressed;
                      }
                      return LandingColors.azure;
                    }),
                  ),
                  child: const Text(
                    'Create account',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              SizedBox(
                height: 52,
                child: TextButton.icon(
                  onPressed: () => context.go('/features'),
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text(
                    'Explore features',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: LandingColors.ink,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStage({
    required double height,
    required bool disableAnimations,
  }) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.controller.isLiteMode,
      builder: (context, isLite, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final stageSize = Size(constraints.maxWidth, height);
            final allowTilt = !isLite && !disableAnimations;
            final rx = allowTilt && _isHoveringStage
                ? (-_hoverNorm.dy * 4.5 * math.pi / 180)
                : 0.0;
            final ry = allowTilt && _isHoveringStage
                ? (_hoverNorm.dx * 4.5 * math.pi / 180)
                : 0.0;

            return MouseRegion(
              onEnter: (_) => _onStageHoverEnter(),
              onExit: (_) => _onStageHoverExit(),
              onHover: (e) {
                if (allowTilt) _onStageHoverMove(e, stageSize);
              },
              child: RepaintBoundary(
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LandingColors.heroGradient,
                    borderRadius: BorderRadius.circular(LandingPalette.radiusStage),
                    border: Border.all(
                      color: LandingColors.stageInnerHairline,
                      width: 1,
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: LandingColors.shadowTight,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                      BoxShadow(
                        color: LandingColors.shadowWide,
                        blurRadius: 44,
                        offset: Offset(0, 20),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      // Two subtle light fields on stage (top-left light source)
                      Positioned(
                        top: -80,
                        left: -80,
                        child: IgnorePointer(
                          child: Container(
                            width: 320,
                            height: 320,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  LandingColors.surface.withOpacity(0.24),
                                  LandingColors.surface.withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: -100,
                        right: -60,
                        child: IgnorePointer(
                          child: Container(
                            width: 340,
                            height: 340,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [
                                  LandingColors.cyan.withOpacity(0.32),
                                  LandingColors.cyan.withOpacity(0.0),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      // Static procedural grain overlay (3% opacity, cached once)
                      const Positioned.fill(
                        child: LandingStageGrainOverlay(),
                      ),
                      // Subtle emerald & coral nodes on stage
                      Positioned(
                        top: 28,
                        left: 28,
                        child: _StageNodeDot(
                          color: LandingColors.emerald,
                          label: kLandingScenes[_sceneIndex].number,
                        ),
                      ),
                      Positioned(
                        top: 28,
                        right: 28,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: math.max(120, constraints.maxWidth - 130),
                          ),
                          child: _StageScenePill(
                            title: kLandingScenes[_sceneIndex].title,
                            subtitle: kLandingScenes[_sceneIndex].label,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 24,
                        left: 28,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: LandingColors.coral,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      // Perspective 3D frames
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: Listenable.merge([
                            _floatCtrl,
                            _ambientCtrl,
                            _sceneProgressCtrl,
                          ]),
                          builder: (context, _) {
                            final floatY = disableAnimations
                                ? 0.0
                                : math.sin(_floatCtrl.value * 2 * math.pi) * 6.0;
                            final sceneProgress = disableAnimations
                                ? 1.0
                                : (_sceneProgressCtrl.value * 3.2).clamp(0.0, 1.0);
                            final ambient =
                                disableAnimations ? 0.0 : _ambientCtrl.value;

                            final matrix = Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..rotateX(rx)
                              ..rotateY(ry);

                            return TweenAnimationBuilder<Matrix4>(
                              tween: Matrix4Tween(begin: matrix, end: matrix),
                              duration: const Duration(milliseconds: 180),
                              curve: LandingPalette.ease,
                              builder: (context, m, child) {
                                return Transform(
                                  alignment: Alignment.center,
                                  transform: m,
                                  child: child,
                                );
                              },
                              child: Center(
                                child: SizedBox(
                                  width: math.min(constraints.maxWidth - 40, 520),
                                  height: height - 110,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Browser frame (back depth)
                                      Transform.translate(
                                        offset: Offset(-22, -10 + floatY * 0.65),
                                        child: _GlassDeviceFrame(
                                          width: math.min(
                                              constraints.maxWidth - 96, 390),
                                          height: height * 0.56,
                                          isPhone: false,
                                          sceneIndex: _sceneIndex,
                                          progress: sceneProgress,
                                          ambient: ambient,
                                        ),
                                      ),
                                      // Phone frame (front depth)
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: Transform.translate(
                                          offset: Offset(-6, -floatY),
                                          child: _GlassDeviceFrame(
                                            width: 176,
                                            height: height * 0.50,
                                            isPhone: true,
                                            sceneIndex: _sceneIndex,
                                            progress: sceneProgress,
                                            ambient: ambient,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRail({
    required bool isHorizontal,
    required bool disableAnimations,
  }) {
    final items = List.generate(kLandingScenes.length, (i) {
      final scene = kLandingScenes[i];
      final active = i == _sceneIndex;
      return _RailIndexItem(
        number: scene.number,
        title: scene.title,
        isActive: active,
        progressListenable:
            active && !disableAnimations ? _sceneProgressCtrl : null,
        onTap: () => _selectScene(i),
      );
    });

    final exploreAll = InkWell(
      onTap: () => context.go('/features'),
      borderRadius: BorderRadius.circular(10),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                'Explore all features',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTypography.fontBody,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: LandingColors.azure,
                ),
              ),
            ),
            SizedBox(width: 4),
            Icon(
              Icons.arrow_forward_rounded,
              size: 14,
              color: LandingColors.azure,
            ),
          ],
        ),
      ),
    );

    if (isHorizontal) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ...items,
          exploreAll,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ...items,
        const SizedBox(height: 8),
        const Divider(height: 1, color: LandingColors.hairline),
        const SizedBox(height: 6),
        exploreAll,
      ],
    );
  }
}

class _HeroBackdrop extends StatelessWidget {
  const _HeroBackdrop();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HeroBackdropPainter(),
    );
  }
}

class _HeroBackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Base cool white
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = LandingColors.background,
    );

    // Top-right soft azure light field
    final azureCenter = Offset(size.width * 0.82, size.height * 0.20);
    final azureRadius = math.max(size.width, size.height) * 0.45;
    canvas.drawCircle(
      azureCenter,
      azureRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            LandingColors.azureTint.withOpacity(0.85),
            LandingColors.azureTint.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: azureCenter, radius: azureRadius)),
    );

    // Bottom-left soft mint light field
    final mintCenter = Offset(size.width * 0.14, size.height * 0.86);
    final mintRadius = math.max(size.width, size.height) * 0.40;
    canvas.drawCircle(
      mintCenter,
      mintRadius,
      Paint()
        ..shader = RadialGradient(
          colors: [
            LandingColors.mintTint.withOpacity(0.75),
            LandingColors.mintTint.withOpacity(0.0),
          ],
        ).createShader(Rect.fromCircle(center: mintCenter, radius: mintRadius)),
    );

    // Faint 64px hairline grid fading radially
    const step = 64.0;
    final gridCenter = Offset(size.width * 0.56, size.height * 0.48);
    final fadeRadius = math.max(size.width, size.height) * 0.65;
    final gridPaint = Paint()
      ..strokeWidth = 1.0
      ..shader = RadialGradient(
        colors: [
          LandingColors.gridHairline,
          LandingColors.gridHairline.withOpacity(0.0),
        ],
      ).createShader(Rect.fromCircle(center: gridCenter, radius: fadeRadius));

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _EmeraldUnderlinedPhrase extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Animation<double>? progress;

  const _EmeraldUnderlinedPhrase({
    required this.text,
    required this.style,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(text, style: style),
        const SizedBox(height: 6),
        if (progress == null)
          Container(
            height: 4,
            width: 240,
            decoration: BoxDecoration(
              color: LandingColors.emerald,
              borderRadius: BorderRadius.circular(2),
            ),
          )
        else
          AnimatedBuilder(
            animation: progress!,
            builder: (context, _) {
              final t = CurvedAnimation(
                parent: progress!,
                curve: const Interval(0.22, 0.88, curve: LandingPalette.ease),
              ).value;
              return Container(
                height: 4,
                width: 240 * t,
                decoration: BoxDecoration(
                  color: LandingColors.emerald,
                  borderRadius: BorderRadius.circular(2),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _GlassDeviceFrame extends StatelessWidget {
  final double width;
  final double height;
  final bool isPhone;
  final int sceneIndex;
  final double progress;
  final double ambient;

  const _GlassDeviceFrame({
    required this.width,
    required this.height,
    required this.isPhone,
    required this.sceneIndex,
    required this.progress,
    required this.ambient,
  });

  @override
  Widget build(BuildContext context) {
    return LandingGlassPane(
      width: width,
      height: height,
      radius: isPhone ? 24 : 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            height: isPhone ? 26 : 30,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: LandingColors.hairline, width: 1),
              ),
            ),
            child: Row(
              children: [
                if (isPhone)
                  Center(
                    child: Container(
                      width: 28,
                      height: 4,
                      decoration: BoxDecoration(
                        color: LandingColors.ink3.withOpacity(0.35),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  )
                else ...[
                  _dot(LandingColors.coral),
                  const SizedBox(width: 5),
                  _dot(LandingColors.emerald),
                  const SizedBox(width: 5),
                  _dot(LandingColors.azure),
                ],
              ],
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 420),
              switchInCurve: LandingPalette.ease,
              switchOutCurve: LandingPalette.ease,
              transitionBuilder: (child, anim) {
                return FadeTransition(
                  opacity: anim,
                  child: Transform.translate(
                    offset: Offset(0, 8 * (1 - anim.value)),
                    child: child,
                  ),
                );
              },
              child: RepaintBoundary(
                key: ValueKey('scene-$sceneIndex-$isPhone'),
                child: CustomPaint(
                  size: Size.infinite,
                  painter: LandingScenePainter(
                    sceneIndex: sceneIndex,
                    progress: progress,
                    ambient: ambient,
                    isPhone: isPhone,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(Color color) {
    return Container(
      width: 6,
      height: 6,
      decoration: BoxDecoration(
        color: color.withOpacity(0.75),
        shape: BoxShape.circle,
      ),
    );
  }
}

class _StageNodeDot extends StatelessWidget {
  final Color color;
  final String label;

  const _StageNodeDot({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: LandingColors.surface.withOpacity(0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LandingColors.stageInnerHairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppTypography.fontHeading,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: LandingColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}

class _StageScenePill extends StatelessWidget {
  final String title;
  final String subtitle;

  const _StageScenePill({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: LandingColors.surface.withOpacity(0.18),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LandingColors.stageInnerHairline),
      ),
      child: Text(
        '$title · $subtitle',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontFamily: AppTypography.fontBody,
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: LandingColors.surface,
        ),
      ),
    );
  }
}

class _RailIndexItem extends StatelessWidget {
  final String number;
  final String title;
  final bool isActive;
  final Animation<double>? progressListenable;
  final VoidCallback onTap;

  const _RailIndexItem({
    required this.number,
    required this.title,
    required this.isActive,
    required this.progressListenable,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  number,
                  style: TextStyle(
                    fontFamily: AppTypography.fontHeading,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isActive ? LandingColors.azure : LandingColors.ink3,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 13,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                      color: isActive ? LandingColors.ink : LandingColors.ink2,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 5),
            Container(
              height: 2,
              width: 120,
              decoration: BoxDecoration(
                color: LandingColors.hairline,
                borderRadius: BorderRadius.circular(1),
              ),
              alignment: Alignment.centerLeft,
              child: isActive
                  ? (progressListenable == null
                      ? Container(
                          height: 2,
                          width: 120,
                          color: LandingColors.azure,
                        )
                      : AnimatedBuilder(
                          animation: progressListenable!,
                          builder: (context, _) {
                            return Container(
                              height: 2,
                              width: 120 * progressListenable!.value,
                              color: LandingColors.azure,
                            );
                          },
                        ))
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}

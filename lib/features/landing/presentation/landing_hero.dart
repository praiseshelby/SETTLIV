import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_components.dart';
import 'landing_controller.dart';
import 'landing_theme.dart';

class _SceneItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final String assetPath;

  const _SceneItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.assetPath,
  });
}

const List<_SceneItem> _kHeroScenes = [
  _SceneItem(
    title: 'Groups',
    subtitle: 'Invite by code, link, or username',
    icon: Icons.group_rounded,
    assetPath: 'assets/landing/groups_web.png',
  ),
  _SceneItem(
    title: 'Settle up',
    subtitle: 'See who pays whom, then settle',
    icon: Icons.check_circle_outline_rounded,
    assetPath: 'assets/landing/settle_up_web.png',
  ),
  _SceneItem(
    title: 'UPI',
    subtitle: 'Open UPI settlement directly',
    icon: Icons.qr_code_2_rounded,
    assetPath: 'assets/landing/settle_up_web.png',
  ),
  _SceneItem(
    title: 'Quick add',
    subtitle: 'Type it the way you say it',
    icon: Icons.flash_on_rounded,
    assetPath: 'assets/landing/quick_add_web.png',
  ),
  _SceneItem(
    title: 'Paste SMS',
    subtitle: 'Fill in what it can read',
    icon: Icons.sms_outlined,
    assetPath: 'assets/landing/paste_sms_web.png',
  ),
  _SceneItem(
    title: 'Insights',
    subtitle: 'See where the month went',
    icon: Icons.insights_rounded,
    assetPath: 'assets/landing/insights_web.png',
  ),
];

class LandingHeroSection extends StatefulWidget {
  final LandingController controller;
  final VoidCallback? onTryWithoutSigningUp;

  const LandingHeroSection({
    super.key,
    required this.controller,
    this.onTryWithoutSigningUp,
  });

  @override
  State<LandingHeroSection> createState() => _LandingHeroSectionState();
}

class _LandingHeroSectionState extends State<LandingHeroSection>
    with TickerProviderStateMixin {
  late final AnimationController _entranceCtrl;
  late final AnimationController _floatCtrl;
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
    _sceneTimer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (!mounted || _isHoveringStage) return;
      setState(() => _sceneIndex = (_sceneIndex + 1) % _kHeroScenes.length);
    });
  }

  @override
  void dispose() {
    _sceneTimer?.cancel();
    _entranceCtrl.dispose();
    _floatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isCompactStack = width < 900 || (width <= 960 && textScale > 1.2);

    return Container(
      color: LandingTheme.coolWhite,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LandingTheme.maxContentWidth,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              24,
              isCompactStack ? 100 : (size.height <= 800 ? 88 : 104),
              24,
              isCompactStack ? 56 : 52,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isCompactStack) ...[
                  _buildCopy(width, disableAnimations),
                  const SizedBox(height: 36),
                  _buildStage(height: 440, disableAnimations: disableAnimations),
                ] else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 5,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 32),
                          child: _buildCopy(width, disableAnimations),
                        ),
                      ),
                      Expanded(
                        flex: 7,
                        child: _buildStage(
                          height: 540,
                          disableAnimations: disableAnimations,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                _buildSwitcher(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCopy(double width, bool disableAnimations) {
    final h1Size = width <= 1440
        ? (width * 0.048).clamp(64.0, 96.0)
        : (width * 0.056).clamp(88.0, 112.0);
    final h1Style = TextStyle(
      fontFamily: AppTypography.fontBrand,
      fontFamilyFallback: AppTypography.brandFallback,
      fontSize: h1Size,
      fontWeight: FontWeight.w800,
      color: LandingTheme.inkNavy,
      letterSpacing: h1Size * -0.03,
      height: 1.02,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        KineticHeadline(
          progress: disableAnimations ? null : _entranceCtrl,
          disableAnimations: disableAnimations,
          lines: [
            Text('Split it.', style: h1Style),
            Text('Settle it.', style: h1Style),
            ShaderMask(
              shaderCallback: (b) =>
                  LandingTheme.azureCyanGradient.createShader(b),
              blendMode: BlendMode.srcIn,
              child: Text('Stay friends.', style: h1Style),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: const Text(
            'Settliv is the free expense splitter built for India: rupees, UPI, no ads.',
            style: TextStyle(
              fontFamily: AppTypography.fontBody,
              fontSize: 20,
              fontWeight: FontWeight.w400,
              color: LandingTheme.ink2,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 14,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              height: 52,
              child: ElevatedButton(
                onPressed: () => context.push('/signup'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: LandingTheme.azure,
                  foregroundColor: LandingTheme.surface,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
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
                onPressed: widget.onTryWithoutSigningUp ??
                    () => context.push('/features'),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'Try it without signing up',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: LandingTheme.inkNavy,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStage({
    required double height,
    required bool disableAnimations,
  }) {
    final active = _kHeroScenes[_sceneIndex];
    return ValueListenableBuilder<bool>(
      valueListenable: widget.controller.isLiteMode,
      builder: (context, isLite, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final allowTilt = !isLite && !disableAnimations;
            final rx = allowTilt && _isHoveringStage
                ? (-_hoverNorm.dy * 4.5 * math.pi / 180)
                : 0.0;
            final ry = allowTilt && _isHoveringStage
                ? (_hoverNorm.dx * 4.5 * math.pi / 180)
                : 0.0;

            return MouseRegion(
              onEnter: (_) => setState(() => _isHoveringStage = true),
              onExit: (_) => setState(() {
                _isHoveringStage = false;
                _hoverNorm = Offset.zero;
              }),
              onHover: (e) {
                if (!allowTilt) return;
                final nx = ((e.localPosition.dx / constraints.maxWidth) * 2 - 1)
                    .clamp(-1.0, 1.0);
                final ny = ((e.localPosition.dy / height) * 2 - 1)
                    .clamp(-1.0, 1.0);
                setState(() => _hoverNorm = Offset(nx, ny));
              },
              child: RepaintBoundary(
                child: Container(
                  height: height,
                  decoration: BoxDecoration(
                    gradient: LandingTheme.azureCyanGradient,
                    borderRadius: BorderRadius.circular(LandingTheme.radiusStage),
                    boxShadow: const [
                      BoxShadow(
                        color: LandingTheme.shadowTight,
                        blurRadius: 4,
                        offset: Offset(0, 2),
                      ),
                      BoxShadow(
                        color: LandingTheme.shadowWide,
                        blurRadius: 44,
                        offset: Offset(0, 20),
                      ),
                    ],
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Stack(
                    children: [
                      Positioned(
                        top: 24,
                        left: 24,
                        right: 24,
                        child: Align(
                          alignment: Alignment.topRight,
                          child: Callout(
                            label: '${active.title} · ${active.subtitle}',
                            accent: LandingTheme.emerald,
                            showTapIndicator: true,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: AnimatedBuilder(
                          animation: _floatCtrl,
                          builder: (context, child) {
                            final floatY = disableAnimations
                                ? 0.0
                                : math.sin(_floatCtrl.value * 2 * math.pi) * 6.0;
                            return Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.identity()
                                ..setEntry(3, 2, 0.0012)
                                ..rotateX(rx)
                                ..rotateY(ry),
                              child: Center(
                                child: SizedBox(
                                  width: math.min(constraints.maxWidth - 40, 560),
                                  height: height - 96,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Transform.translate(
                                        offset: Offset(-22, 8 + floatY * 0.6),
                                        child: DeviceFrame(
                                          assetPath: active.assetPath,
                                          isPhone: false,
                                          width: math.min(
                                              constraints.maxWidth - 110, 440),
                                          height: height * 0.64,
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.bottomRight,
                                        child: Transform.translate(
                                          offset: Offset(-6, -floatY),
                                          child: DeviceFrame(
                                            assetPath: 'assets/landing/groups_app.png',
                                            isPhone: true,
                                            width: 170,
                                            height: height * 0.56,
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

  Widget _buildSwitcher() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < _kHeroScenes.length; i++)
          InkWell(
            onTap: () => setState(() => _sceneIndex = i),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: i == _sceneIndex
                    ? LandingTheme.inkNavy
                    : LandingTheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: i == _sceneIndex
                      ? LandingTheme.inkNavy
                      : LandingTheme.hairline,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _kHeroScenes[i].icon,
                    size: 16,
                    color: i == _sceneIndex
                        ? LandingTheme.surface
                        : LandingTheme.azure,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _kHeroScenes[i].title,
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: i == _sceneIndex
                          ? LandingTheme.surface
                          : LandingTheme.inkNavy,
                    ),
                  ),
                ],
              ),
            ),
          ),
        TextButton.icon(
          onPressed: () => context.push('/features'),
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
          label: const Text('Explore all features'),
          style: TextButton.styleFrom(
            foregroundColor: LandingTheme.azure,
          ),
        ),
      ],
    );
  }
}

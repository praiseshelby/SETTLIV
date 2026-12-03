import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/auth/auth_repository.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_controller.dart';
import 'landing_theme.dart';

class LandingShell extends ConsumerStatefulWidget {
  final String activePath;
  final bool showPerf;
  final Widget Function(BuildContext context, LandingController controller)
      builder;

  const LandingShell({
    super.key,
    required this.activePath,
    required this.showPerf,
    required this.builder,
  });

  @override
  ConsumerState<LandingShell> createState() => _LandingShellState();
}

class _LandingShellState extends ConsumerState<LandingShell> {
  late final LandingController _controller;
  late final ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _controller = LandingController();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
    _controller.attachTimingsMonitor();
  }

  void _onScroll() {
    _controller.scrollOffset.value = _scrollController.offset;
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _openMobileMenu(BuildContext context, bool isGuest) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LandingTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _MobileMenuItem(
                  label: 'Features',
                  isActive: widget.activePath == '/features',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    context.push('/features');
                  },
                ),
                _MobileMenuItem(
                  label: 'About',
                  isActive: widget.activePath == '/about',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    context.push('/about');
                  },
                ),
                const Divider(height: 20, color: LandingTheme.hairline),
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    if (isGuest) {
                      context.go('/app');
                    } else {
                      context.push('/signin');
                    }
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: LandingTheme.inkNavy,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: Text(
                    isGuest ? 'Continue exploring' : 'Sign in',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      context.push('/signup');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LandingTheme.inkNavy,
                      foregroundColor: LandingTheme.surface,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Create account',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isNarrow = width < 900 || (width <= 1040 && textScale > 1.2);
    final isGuest = ref.watch(authStateProvider) is AuthGuest;

    return Scaffold(
      backgroundColor: LandingTheme.coolWhite,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: widget.builder(context, _controller),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ValueListenableBuilder<double>(
              valueListenable: _controller.scrollOffset,
              builder: (context, offset, _) {
                final condensed = offset > 40.0;
                return ValueListenableBuilder<bool>(
                  valueListenable: _controller.isLiteMode,
                  builder: (context, isLite, _) {
                    return _FullBleedNavBar(
                      activePath: widget.activePath,
                      condensed: condensed,
                      isLite: isLite,
                      isNarrow: isNarrow,
                      isGuest: isGuest,
                      onMenuTap: () => _openMobileMenu(context, isGuest),
                    );
                  },
                );
              },
            ),
          ),
          if (widget.showPerf)
            Positioned(
              right: 16,
              bottom: 16,
              child: LandingPerfBadge(controller: _controller),
            ),
        ],
      ),
    );
  }
}

class _FullBleedNavBar extends StatelessWidget {
  final String activePath;
  final bool condensed;
  final bool isLite;
  final bool isNarrow;
  final bool isGuest;
  final VoidCallback onMenuTap;

  const _FullBleedNavBar({
    required this.activePath,
    required this.condensed,
    required this.isLite,
    required this.isNarrow,
    required this.isGuest,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final bar = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: LandingTheme.ease,
      height: condensed ? LandingTheme.navHeightCondensed : LandingTheme.navHeight,
      width: double.infinity,
      decoration: BoxDecoration(
        color: isLite ? LandingTheme.navSolid : LandingTheme.navGlass,
        border: const Border(
          bottom: BorderSide(color: LandingTheme.hairline, width: 1),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LandingTheme.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: _NavWordmark(onTap: () => context.go('/')),
                  ),
                ),
                const SizedBox(width: 8),
                if (isNarrow) ...[
                  const Spacer(),
                  IconButton(
                    onPressed: onMenuTap,
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: LandingTheme.inkNavy,
                    ),
                    tooltip: 'Menu',
                  ),
                ] else ...[
                  const Spacer(),
                  _NavLink(
                    label: 'Features',
                    isActive: activePath == '/features',
                    onTap: () => context.push('/features'),
                  ),
                  const SizedBox(width: 8),
                  _NavLink(
                    label: 'About',
                    isActive: activePath == '/about',
                    onTap: () => context.push('/about'),
                  ),
                  const SizedBox(width: 16),
                  TextButton(
                    onPressed: () =>
                        isGuest ? context.go('/app') : context.push('/signin'),
                    style: TextButton.styleFrom(
                      foregroundColor: LandingTheme.inkNavy,
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(
                      isGuest ? 'Continue exploring' : 'Sign in',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => context.push('/signup'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LandingTheme.inkNavy,
                      foregroundColor: LandingTheme.surface,
                      elevation: 0,
                      minimumSize: const Size(0, 42),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Create account',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    if (isLite) {
      return bar;
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: bar,
      ),
    );
  }
}

class _NavWordmark extends StatefulWidget {
  final VoidCallback onTap;

  const _NavWordmark({required this.onTap});

  @override
  State<_NavWordmark> createState() => _NavWordmarkState();
}

class _NavWordmarkState extends State<_NavWordmark> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'SETTLIV',
                style: TextStyle(
                  fontFamily: AppTypography.fontBrand,
                  fontFamilyFallback: AppTypography.brandFallback,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: LandingTheme.inkNavy,
                  letterSpacing: -1.0,
                  height: 1.0,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 22,
                height: 12,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 260),
                      curve: LandingTheme.ease,
                      left: _hovered ? 7 : 0,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: LandingTheme.emerald,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 260),
                      curve: LandingTheme.ease,
                      right: _hovered ? 7 : 0,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: LandingTheme.coral,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavLink({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        height: 42,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: AppTypography.fontBody,
                  fontSize: 14.5,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  color: isActive ? LandingTheme.inkNavy : LandingTheme.ink2,
                ),
              ),
            ),
            if (isActive)
              Positioned(
                bottom: 4,
                child: Container(
                  height: 2,
                  width: 18,
                  decoration: BoxDecoration(
                    color: LandingTheme.azure,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MobileMenuItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _MobileMenuItem({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(
        label,
        style: TextStyle(
          fontFamily: AppTypography.fontBody,
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color: LandingTheme.inkNavy,
        ),
      ),
      trailing: isActive
          ? const Icon(Icons.check_rounded, size: 18, color: LandingTheme.inkNavy)
          : null,
    );
  }
}

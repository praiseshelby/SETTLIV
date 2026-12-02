import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_controller.dart';
import 'landing_theme.dart';

class LandingShell extends StatefulWidget {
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
  State<LandingShell> createState() => _LandingShellState();
}

class _LandingShellState extends State<LandingShell> {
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

  void _openMobileMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: LandingPalette.solidFill,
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
                    context.go('/features');
                  },
                ),
                _MobileMenuItem(
                  label: 'About',
                  isActive: widget.activePath == '/about',
                  onTap: () {
                    Navigator.of(ctx).pop();
                    context.go('/about');
                  },
                ),
                const Divider(height: 20, color: LandingPalette.hairline),
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    context.go('/signin');
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: LandingPalette.ink,
                    minimumSize: const Size.fromHeight(48),
                  ),
                  child: const Text(
                    'Sign in',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      context.go('/signup');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: LandingPalette.ink,
                      foregroundColor: LandingPalette.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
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
    final isNarrow = width < 900;

    return Scaffold(
      backgroundColor: LandingPalette.background,
      body: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              controller: _scrollController,
              child: widget.builder(context, _controller),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 12,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: LandingPalette.maxContentWidth,
                ),
                child: ValueListenableBuilder<double>(
                  valueListenable: _controller.scrollOffset,
                  builder: (context, offset, _) {
                    final condensed = offset > 40.0;
                    return ValueListenableBuilder<bool>(
                      valueListenable: _controller.isLiteMode,
                      builder: (context, isLite, _) {
                        return _FloatingNavBar(
                          activePath: widget.activePath,
                          condensed: condensed,
                          isLite: isLite,
                          isNarrow: isNarrow,
                          onMenuTap: () => _openMobileMenu(context),
                        );
                      },
                    );
                  },
                ),
              ),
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

class _FloatingNavBar extends StatelessWidget {
  final String activePath;
  final bool condensed;
  final bool isLite;
  final bool isNarrow;
  final VoidCallback onMenuTap;

  const _FloatingNavBar({
    required this.activePath,
    required this.condensed,
    required this.isLite,
    required this.isNarrow,
    required this.onMenuTap,
  });

  @override
  Widget build(BuildContext context) {
    final bar = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: LandingPalette.ease,
      height: condensed ? 56 : 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isLite ? LandingPalette.solidFill : LandingPalette.glassFill,
        borderRadius: BorderRadius.circular(LandingPalette.radiusCard),
        border: Border.all(color: LandingPalette.hairline, width: 1),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => context.go('/'),
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                'SETTLIV',
                style: TextStyle(
                  fontFamily: AppTypography.fontBrand,
                  fontFamilyFallback: AppTypography.brandFallback,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: LandingPalette.ink,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
          const Spacer(),
          if (isNarrow)
            IconButton(
              onPressed: onMenuTap,
              icon: const Icon(Icons.menu_rounded, color: LandingPalette.ink),
              tooltip: 'Menu',
            )
          else ...[
            _NavLink(
              label: 'Features',
              isActive: activePath == '/features',
              onTap: () => context.go('/features'),
            ),
            const SizedBox(width: 8),
            _NavLink(
              label: 'About',
              isActive: activePath == '/about',
              onTap: () => context.go('/about'),
            ),
            const SizedBox(width: 16),
            TextButton(
              onPressed: () => context.go('/signin'),
              style: TextButton.styleFrom(
                foregroundColor: LandingPalette.ink,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              ),
              child: const Text(
                'Sign in',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => context.go('/signup'),
              style: ElevatedButton.styleFrom(
                backgroundColor: LandingPalette.ink,
                foregroundColor: LandingPalette.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Create account',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ),
          ],
        ],
      ),
    );

    if (isLite) {
      return bar;
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(LandingPalette.radiusCard),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: bar,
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
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: isActive
                    ? LandingPalette.ink
                    : LandingPalette.secondaryInk,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              height: 2,
              width: isActive ? 18 : 0,
              decoration: BoxDecoration(
                color: LandingPalette.ink,
                borderRadius: BorderRadius.circular(1),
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
          color: LandingPalette.ink,
        ),
      ),
      trailing: isActive
          ? const Icon(Icons.check_rounded, size: 18, color: LandingPalette.ink)
          : null,
    );
  }
}

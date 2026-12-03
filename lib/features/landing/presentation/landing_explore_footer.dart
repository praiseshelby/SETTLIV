import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_components.dart';
import 'landing_controller.dart';
import 'landing_theme.dart';

class LandingExploreSection extends ConsumerWidget {
  final LandingController controller;

  const LandingExploreSection({
    super.key,
    required this.controller,
  });

  Future<void> _startGuest(BuildContext context, WidgetRef ref) async {
    await ref.read(authStateProvider.notifier).enterGuestMode();
    if (context.mounted) {
      context.go('/app');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isNarrow = MediaQuery.sizeOf(context).width < 900;

    return ColourBlockSection(
      backgroundColor: LandingTheme.azure,
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: isNarrow ? 72 : 112,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Poke around first. No account needed.',
            style: TextStyle(
              fontFamily: AppTypography.fontBrand,
              fontFamilyFallback: AppTypography.brandFallback,
              fontSize: 56,
              fontWeight: FontWeight.w700,
              color: LandingTheme.surface,
              letterSpacing: -1.6,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Text(
              'Open Settliv with sample data that stays on your device. Groups and invites need an account.',
              style: TextStyle(
                fontFamily: AppTypography.fontBody,
                fontSize: 20,
                fontWeight: FontWeight.w400,
                color: LandingTheme.surface.withOpacity(0.92),
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 14,
            runSpacing: 12,
            children: [
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: () => _startGuest(context, ref),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: LandingTheme.surface,
                    foregroundColor: LandingTheme.inkNavy,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Explore without an account',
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
                child: TextButton(
                  onPressed: () => context.push('/signup'),
                  style: TextButton.styleFrom(
                    foregroundColor: LandingTheme.surface,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Create account',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBody,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 44),
          const DeviceFrame(
            assetPath: 'assets/landing/dashboard_web.png',
            isPhone: false,
            height: 440,
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}

class LandingFooter extends ConsumerWidget {
  const LandingFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final isNarrow = width < 760;
    final wordmarkSize = (width * 0.14).clamp(64.0, 180.0);

    return Container(
      color: LandingTheme.inkNavy,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: LandingTheme.maxContentWidth,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 72, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'SETTLIV',
                    style: TextStyle(
                      fontFamily: AppTypography.fontBrand,
                      fontFamilyFallback: AppTypography.brandFallback,
                      fontSize: wordmarkSize,
                      fontWeight: FontWeight.w800,
                      color: LandingTheme.surface,
                      letterSpacing: wordmarkSize * -0.04,
                      height: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
                if (isNarrow)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _FooterColumn(
                        title: 'Product',
                        links: [
                          _FooterLink(
                            label: 'Features',
                            onTap: () => context.push('/features'),
                          ),
                          _FooterLink(
                            label: 'About',
                            onTap: () => context.push('/about'),
                          ),
                          _FooterLink(
                            label: 'Explore without an account',
                            onTap: () async {
                              await ref
                                  .read(authStateProvider.notifier)
                                  .enterGuestMode();
                              if (context.mounted) context.go('/app');
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _FooterColumn(
                        title: 'Account',
                        links: [
                          _FooterLink(
                            label: 'Sign in',
                            onTap: () => context.push('/signin'),
                          ),
                          _FooterLink(
                            label: 'Create account',
                            onTap: () => context.push('/signup'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _FooterColumn(
                        title: 'Legal',
                        links: [
                          _FooterLink(
                            label: 'Privacy policy',
                            onTap: () => context.push('/privacy'),
                          ),
                        ],
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _FooterColumn(
                          title: 'Product',
                          links: [
                            _FooterLink(
                              label: 'Features',
                              onTap: () => context.push('/features'),
                            ),
                            _FooterLink(
                              label: 'About',
                              onTap: () => context.push('/about'),
                            ),
                            _FooterLink(
                              label: 'Explore without an account',
                              onTap: () async {
                                await ref
                                    .read(authStateProvider.notifier)
                                    .enterGuestMode();
                                if (context.mounted) context.go('/app');
                              },
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _FooterColumn(
                          title: 'Account',
                          links: [
                            _FooterLink(
                              label: 'Sign in',
                              onTap: () => context.push('/signin'),
                            ),
                            _FooterLink(
                              label: 'Create account',
                              onTap: () => context.push('/signup'),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _FooterColumn(
                          title: 'Legal',
                          links: [
                            _FooterLink(
                              label: 'Privacy policy',
                              onTap: () => context.push('/privacy'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 40),
                Text(
                  '© 2026 Settliv',
                  style: TextStyle(
                    fontFamily: AppTypography.fontBody,
                    fontSize: 13,
                    color: LandingTheme.surface.withOpacity(0.65),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterLink {
  final String label;
  final VoidCallback onTap;

  const _FooterLink({
    required this.label,
    required this.onTap,
  });
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<_FooterLink> links;

  const _FooterColumn({
    required this.title,
    required this.links,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: AppTypography.fontBody,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: LandingTheme.surface.withOpacity(0.58),
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 12),
        for (final link in links)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: link.onTap,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  link.label,
                  style: TextStyle(
                    fontFamily: AppTypography.fontBody,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: LandingTheme.surface.withOpacity(0.90),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

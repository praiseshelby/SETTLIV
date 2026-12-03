import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_colors.dart';
import 'landing_controller.dart';
import 'landing_craft_primitives.dart';
import 'landing_explore_footer.dart';
import 'landing_feature_illustrations.dart';
import 'landing_shell.dart';
import 'landing_theme.dart';

class _FeatureSectionData {
  final String number;
  final String shortLabel;
  final String eyebrow;
  final String title;
  final String? accentPhrase;
  final String subtitle;
  final String body;

  const _FeatureSectionData({
    required this.number,
    required this.shortLabel,
    required this.eyebrow,
    required this.title,
    this.accentPhrase,
    required this.subtitle,
    required this.body,
  });
}

const List<_FeatureSectionData> _kSections = [
  _FeatureSectionData(
    number: '01',
    shortLabel: 'Groups',
    eyebrow: 'Shared ledgers',
    title: 'Groups built for real people',
    accentPhrase: 'real people',
    subtitle: 'Invite by username, 8-character join code, or shareable link.',
    body:
        'Multi-user groups stay synced across members. Invitees accept or decline cleanly, and every member can pick a stock avatar or upload a photo.',
  ),
  _FeatureSectionData(
    number: '02',
    shortLabel: 'Adding',
    eyebrow: 'Fast capture',
    title: 'Add expenses in seconds',
    accentPhrase: 'in seconds',
    subtitle: 'Natural-language Quick add and rule-based bank SMS parsing.',
    body:
        'Type a sentence into Quick add or paste a bank SMS to fill in what it can read; review before saving. On Android, optional opt-in SMS suggestions run on-device.',
  ),
  _FeatureSectionData(
    number: '03',
    shortLabel: 'Splits',
    eyebrow: 'Exact math',
    title: 'Splits and clear balances',
    accentPhrase: 'clear balances',
    subtitle: 'Equal, Exact, Percent, and Shares splits with net views.',
    body:
        'Choose how each expense divides across members and inspect what you are owed or owe across every person and group.',
  ),
  _FeatureSectionData(
    number: '04',
    shortLabel: 'Settle',
    eyebrow: 'Zero friction',
    title: 'Settle up in direct transfers',
    accentPhrase: 'direct transfers',
    subtitle: 'Simplified group balances, UPI settlement, and gentle nudges.',
    body:
        'Settliv simplifies group debts into direct transfers, opens UPI settlement directly, and lets you nudge members when balances linger.',
  ),
  _FeatureSectionData(
    number: '05',
    shortLabel: 'Insights',
    eyebrow: 'Spend clarity',
    title: 'Insights and Month in review',
    accentPhrase: 'Month in review',
    subtitle: 'Category breakdowns, daily rhythm, and monthly recaps.',
    body:
        'See where your money goes across categories and track how each month compares without spreadsheets.',
  ),
  _FeatureSectionData(
    number: '06',
    shortLabel: 'India',
    eyebrow: 'Built for India',
    title: 'Exact paise and Indian grouping',
    accentPhrase: 'Indian grouping',
    subtitle: 'Stored in integer paise, formatted cleanly, settled via UPI.',
    body:
        'Every calculation runs in exact integer paise to prevent rounding drift, displays Indian digit grouping, and connects straight to UPI.',
  ),
  _FeatureSectionData(
    number: '07',
    shortLabel: 'Privacy',
    eyebrow: 'Private by design',
    title: 'Your ledger stays yours',
    accentPhrase: 'stays yours',
    subtitle: 'Row-level security for user data and on-device smart parsing.',
    body:
        'Backend tables enforce per-user row-level security, smart expense parsing runs locally on-device, and the app carries zero ads or upsells.',
  ),
  _FeatureSectionData(
    number: '08',
    shortLabel: 'Screens',
    eyebrow: 'One app, every screen',
    title: 'App and Web in one codebase',
    accentPhrase: 'one codebase',
    subtitle: 'App layout, Web expanded, and Web compact in light and dark.',
    body:
        'Every screen adapts across desktop browsers and phones. After signing in on touch devices, you can switch between App and Web in Settings > Experience.',
  ),
  _FeatureSectionData(
    number: '09',
    shortLabel: 'Free',
    eyebrow: 'No paywalls',
    title: 'Free core, no ads',
    accentPhrase: 'no ads',
    subtitle: 'Expense splitting, UPI settlement, and insights stay free.',
    body:
        'Start immediately without an account using on-device demo data, or create a free account when you want shared groups and invites.',
  ),
];

class LandingFeaturesView extends ConsumerStatefulWidget {
  final bool showPerf;

  const LandingFeaturesView({
    super.key,
    this.showPerf = false,
  });

  @override
  ConsumerState<LandingFeaturesView> createState() =>
      _LandingFeaturesViewState();
}

class _LandingFeaturesViewState extends ConsumerState<LandingFeaturesView> {
  final List<GlobalKey> _sectionKeys =
      List.generate(_kSections.length, (_) => GlobalKey());
  final ValueNotifier<int> _activeIndex = ValueNotifier<int>(0);
  LandingController? _attachedController;

  void _attachScrollSpy(LandingController controller) {
    if (_attachedController == controller) return;
    _attachedController?.scrollOffset.removeListener(_onScroll);
    _attachedController = controller;
    controller.scrollOffset.addListener(_onScroll);
  }

  void _onScroll() {
    var best = 0;
    var bestDist = double.infinity;
    for (var i = 0; i < _sectionKeys.length; i++) {
      final ctx = _sectionKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      final dist = (top - 160).abs();
      if (dist < bestDist) {
        bestDist = dist;
        best = i;
      }
    }
    if (_activeIndex.value != best) {
      _activeIndex.value = best;
    }
  }

  void _scrollToSection(int index) {
    final ctx = _sectionKeys[index].currentContext;
    if (ctx == null) return;
    _activeIndex.value = index;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 500),
      curve: LandingPalette.ease,
      alignment: 0.14,
    );
  }

  @override
  void dispose() {
    _attachedController?.scrollOffset.removeListener(_onScroll);
    _activeIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LandingShell(
      activePath: '/features',
      showPerf: widget.showPerf,
      builder: (context, controller) {
        _attachScrollSpy(controller);
        final width = MediaQuery.sizeOf(context).width;
        final disableAnimations = MediaQuery.disableAnimationsOf(context);
        final isNarrow = width < 900;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              color: LandingColors.background,
              padding: const EdgeInsets.fromLTRB(24, 124, 24, 48),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingPalette.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          TextButton.icon(
                            onPressed: () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go('/');
                              }
                            },
                            icon: const Icon(Icons.arrow_back_rounded, size: 16),
                            label: const Text('Back'),
                            style: TextButton.styleFrom(
                              foregroundColor: LandingColors.ink,
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Home / Features',
                            style: TextStyle(
                              fontFamily: AppTypography.fontBody,
                              fontSize: 13,
                              color: LandingColors.ink3,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'FEATURES',
                        style: TextStyle(
                          fontFamily: AppTypography.fontBody,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: LandingColors.azure,
                          letterSpacing: 0.96,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            LandingColors.heroGradient.createShader(bounds),
                        blendMode: BlendMode.srcIn,
                        child: Text(
                          'Everything Settliv does',
                          style: TextStyle(
                            fontFamily: AppTypography.fontBrand,
                            fontFamilyFallback: AppTypography.brandFallback,
                            fontSize: isNarrow ? 44 : 68,
                            fontWeight: FontWeight.w800,
                            color: LandingColors.ink,
                            letterSpacing: -2.0,
                            height: 1.04,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 620),
                        child: const Text(
                          'India-first group expense sharing, exact paise math, UPI settlement, and private personal tracking.',
                          style: TextStyle(
                            fontFamily: AppTypography.fontBody,
                            fontSize: 22,
                            fontWeight: FontWeight.w400,
                            color: LandingColors.ink2,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Sticky in-page index with scroll-spy highlight
            Container(
              decoration: const BoxDecoration(
                color: LandingColors.surface,
                border: Border.symmetric(
                  horizontal: BorderSide(color: LandingColors.hairline, width: 1),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingPalette.maxContentWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: ValueListenableBuilder<int>(
                      valueListenable: _activeIndex,
                      builder: (context, active, _) {
                        return SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: List.generate(_kSections.length, (i) {
                              final s = _kSections[i];
                              final isSelected = i == active;
                              return Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: InkWell(
                                  onTap: () => _scrollToSection(i),
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 8,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? LandingColors.azureTint
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      s.shortLabel,
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontBody,
                                        fontSize: 13,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? LandingColors.azure
                                            : LandingColors.ink2,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),

            // 9 alternating sections
            ValueListenableBuilder<bool>(
              valueListenable: controller.isLiteMode,
              builder: (context, isLite, _) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: LandingPalette.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        children: List.generate(_kSections.length, (i) {
                          final s = _kSections[i];
                          final textFirst = i.isEven;
                          final copy = Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              LandingSectionHeader(
                                eyebrow: s.eyebrow,
                                title: s.title,
                                accentPhrase: s.accentPhrase,
                                subtitle: s.subtitle,
                                disableAnimations: true,
                              ),
                              const SizedBox(height: 16),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 520),
                                child: Text(
                                  s.body,
                                  style: const TextStyle(
                                    fontFamily: AppTypography.fontBody,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w400,
                                    color: LandingColors.ink2,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                            ],
                          );
                          final illustration = LandingFeatureIllustrationPanel(
                            sectionIndex: i,
                            disableAnimations: disableAnimations,
                            isLite: isLite,
                          );

                          return Container(
                            key: _sectionKeys[i],
                            padding: EdgeInsets.symmetric(
                              vertical: isNarrow ? 56 : 88,
                            ),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: LandingColors.hairline,
                                  width: 1,
                                ),
                              ),
                            ),
                            child: isNarrow
                                ? Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      copy,
                                      const SizedBox(height: 32),
                                      illustration,
                                    ],
                                  )
                                : Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      if (textFirst) ...[
                                        Expanded(
                                          flex: 5,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                right: 48),
                                            child: copy,
                                          ),
                                        ),
                                        Expanded(flex: 6, child: illustration),
                                      ] else ...[
                                        Expanded(flex: 6, child: illustration),
                                        Expanded(
                                          flex: 5,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                left: 48),
                                            child: copy,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                          );
                        }),
                      ),
                    ),
                  ),
                );
              },
            ),

            // Closing band
            Container(
              color: LandingColors.background,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 88),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingPalette.maxContentWidth,
                  ),
                  child: Wrap(
                    spacing: 16,
                    runSpacing: 14,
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
                        child: TextButton(
                          onPressed: () async {
                            await ref
                                .read(authStateProvider.notifier)
                                .enterGuestMode();
                            if (context.mounted) context.go('/app');
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: LandingColors.ink,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            'Explore without an account',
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
                ),
              ),
            ),

            const LandingFooter(),
          ],
        );
      },
    );
  }
}

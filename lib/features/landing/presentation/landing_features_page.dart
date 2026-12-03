import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_provider.dart';
import '../../../core/theme/app_typography.dart';
import 'landing_components.dart';
import 'landing_controller.dart';
import 'landing_explore_footer.dart';
import 'landing_shell.dart';
import 'landing_theme.dart';

class _FeatureSectionData {
  final String shortLabel;
  final String eyebrow;
  final String title;
  final String subtitle;
  final String body;
  final String assetPath;
  final Color blockColor;

  const _FeatureSectionData({
    required this.shortLabel,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.assetPath,
    required this.blockColor,
  });
}

const List<_FeatureSectionData> _kSections = [
  _FeatureSectionData(
    shortLabel: 'Groups',
    eyebrow: 'Shared ledgers',
    title: 'Groups built for real people',
    subtitle: 'Invite by username, 8-character join code, or shareable link.',
    body:
        'Multi-user groups stay synced across members. Invitees accept or decline cleanly, and every member can pick a stock avatar or upload a photo.',
    assetPath: 'assets/landing/groups_web.png',
    blockColor: LandingTheme.coolWhite,
  ),
  _FeatureSectionData(
    shortLabel: 'Quick add',
    eyebrow: 'Fast capture',
    title: 'Add expenses in seconds',
    subtitle: 'Natural-language Quick add and rule-based bank SMS parsing.',
    body:
        'Type a sentence into Quick add or paste a bank SMS to fill in what it can read; review before saving. On Android, optional opt-in SMS suggestions run on-device.',
    assetPath: 'assets/landing/quick_add_web.png',
    blockColor: LandingTheme.surface,
  ),
  _FeatureSectionData(
    shortLabel: 'Splits',
    eyebrow: 'Exact math',
    title: 'Splits and clear balances',
    subtitle: 'Equal, Exact, Percent, and Shares splits with net views.',
    body:
        'Choose how each expense divides across members and inspect what you are owed or owe across every person and group.',
    assetPath: 'assets/landing/group_detail_web.png',
    blockColor: LandingTheme.coolWhite,
  ),
  _FeatureSectionData(
    shortLabel: 'Settle up',
    eyebrow: 'Zero friction',
    title: 'Settle up in direct transfers',
    subtitle: 'Simplified group balances, UPI settlement, and gentle nudges.',
    body:
        'Settliv simplifies group debts into direct transfers, opens UPI settlement directly, and lets you nudge members when balances linger.',
    assetPath: 'assets/landing/settle_up_web.png',
    blockColor: LandingTheme.surface,
  ),
  _FeatureSectionData(
    shortLabel: 'Insights',
    eyebrow: 'Spend clarity',
    title: 'Insights and Month in review',
    subtitle: 'Category breakdowns, daily rhythm, and monthly recaps.',
    body:
        'See where your money goes across categories and track how each month compares without spreadsheets.',
    assetPath: 'assets/landing/insights_web.png',
    blockColor: LandingTheme.mintTint,
  ),
  _FeatureSectionData(
    shortLabel: 'India',
    eyebrow: 'Built for India',
    title: 'Exact paise and Indian grouping',
    subtitle: 'Stored in integer paise, formatted cleanly, settled via UPI.',
    body:
        'Every calculation runs in exact integer paise to prevent rounding drift, displays Indian digit grouping, and connects straight to UPI.',
    assetPath: 'assets/landing/records_web.png',
    blockColor: LandingTheme.surface,
  ),
  _FeatureSectionData(
    shortLabel: 'Privacy',
    eyebrow: 'Private by design',
    title: 'Your ledger stays yours',
    subtitle: 'Row-level security for user data and on-device smart parsing.',
    body:
        'Backend tables enforce per-user row-level security, smart expense parsing runs locally on-device, and the app carries zero ads or upsells.',
    assetPath: 'assets/landing/budgets_web.png',
    blockColor: LandingTheme.coolWhite,
  ),
  _FeatureSectionData(
    shortLabel: 'Layouts',
    eyebrow: 'One app, every screen',
    title: 'App and Web in one codebase',
    subtitle: 'App layout, Web expanded, and Web compact in light and dark.',
    body:
        'Every screen adapts across desktop browsers and phones. After signing in on touch devices, you can switch between App and Web in Settings > Experience.',
    assetPath: 'assets/landing/dashboard_compact.png',
    blockColor: LandingTheme.surface,
  ),
  _FeatureSectionData(
    shortLabel: 'Free',
    eyebrow: 'No paywalls',
    title: 'Free core, no ads',
    subtitle: 'Expense splitting, UPI settlement, and insights stay free.',
    body:
        'Start immediately without an account using on-device demo data, or create a free account when you want shared groups and invites.',
    assetPath: 'assets/landing/dashboard_web.png',
    blockColor: LandingTheme.mintTint,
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
      curve: LandingTheme.ease,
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
        final isNarrow = width < 900;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColourBlockSection(
              backgroundColor: LandingTheme.coolWhite,
              padding: const EdgeInsets.fromLTRB(24, 120, 24, 48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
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
                          foregroundColor: LandingTheme.inkNavy,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Home / Features',
                        style: TextStyle(
                          fontFamily: AppTypography.fontBody,
                          fontSize: 13,
                          color: LandingTheme.ink3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        LandingTheme.azureCyanGradient.createShader(bounds),
                    blendMode: BlendMode.srcIn,
                    child: Text(
                      'Everything Settliv does',
                      style: TextStyle(
                        fontFamily: AppTypography.fontBrand,
                        fontFamilyFallback: AppTypography.brandFallback,
                        fontSize: isNarrow ? 44 : 68,
                        fontWeight: FontWeight.w800,
                        color: LandingTheme.inkNavy,
                        letterSpacing: -2.0,
                        height: 1.04,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: const Text(
                      'India-first group expense sharing, exact paise math, UPI settlement, and private personal tracking.',
                      style: TextStyle(
                        fontFamily: AppTypography.fontBody,
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        color: LandingTheme.ink2,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Container(
              decoration: const BoxDecoration(
                color: LandingTheme.surface,
                border: Border.symmetric(
                  horizontal: BorderSide(color: LandingTheme.hairline, width: 1),
                ),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: LandingTheme.maxContentWidth,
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
                                          ? LandingTheme.azureTint
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      s.shortLabel,
                                      style: TextStyle(
                                        fontFamily: AppTypography.fontBody,
                                        fontSize: 13.5,
                                        fontWeight: isSelected
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                        color: isSelected
                                            ? LandingTheme.azure
                                            : LandingTheme.ink2,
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

            for (var i = 0; i < _kSections.length; i++)
              Container(
                key: _sectionKeys[i],
                child: ColourBlockSection(
                  backgroundColor: _kSections[i].blockColor,
                  padding: EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: isNarrow ? 56 : 84,
                  ),
                  child: isNarrow
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _FeatureCopy(section: _kSections[i]),
                            const SizedBox(height: 28),
                            DeviceFrame(
                              assetPath: _kSections[i].assetPath,
                              height: 320,
                            ),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            if (i.isEven) ...[
                              Expanded(
                                flex: 5,
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 48),
                                  child: _FeatureCopy(section: _kSections[i]),
                                ),
                              ),
                              Expanded(
                                flex: 6,
                                child: DeviceFrame(
                                  assetPath: _kSections[i].assetPath,
                                  height: 360,
                                ),
                              ),
                            ] else ...[
                              Expanded(
                                flex: 6,
                                child: DeviceFrame(
                                  assetPath: _kSections[i].assetPath,
                                  height: 360,
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: Padding(
                                  padding: const EdgeInsets.only(left: 48),
                                  child: _FeatureCopy(section: _kSections[i]),
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
              ),

            ColourBlockSection(
              backgroundColor: LandingTheme.coolWhite,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 80),
              child: Wrap(
                spacing: 16,
                runSpacing: 14,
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
                    child: TextButton(
                      onPressed: () async {
                        await ref
                            .read(authStateProvider.notifier)
                            .enterGuestMode();
                        if (context.mounted) context.go('/app');
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: LandingTheme.inkNavy,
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

            const LandingFooter(),
          ],
        );
      },
    );
  }
}

class _FeatureCopy extends StatelessWidget {
  final _FeatureSectionData section;

  const _FeatureCopy({required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          section.eyebrow.toUpperCase(),
          style: const TextStyle(
            fontFamily: AppTypography.fontBody,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: LandingTheme.azure,
            letterSpacing: 0.96,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          section.title,
          style: const TextStyle(
            fontFamily: AppTypography.fontBrand,
            fontFamilyFallback: AppTypography.brandFallback,
            fontSize: 44,
            fontWeight: FontWeight.w700,
            color: LandingTheme.inkNavy,
            letterSpacing: -1.2,
            height: 1.06,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          section.subtitle,
          style: const TextStyle(
            fontFamily: AppTypography.fontBody,
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: LandingTheme.inkNavy,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            section.body,
            style: const TextStyle(
              fontFamily: AppTypography.fontBody,
              fontSize: 17,
              fontWeight: FontWeight.w400,
              color: LandingTheme.ink2,
              height: 1.6,
            ),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  Future<void> pumpLanding(
    WidgetTester tester, {
    required Size size,
    bool disableAnimations = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createAppRouter(
      initialLocation: '/',
      readAuthStatus: () => const AuthSignedOut(),
      hasPendingOAuthCode: () => false,
      isDesktopWebLandingEligible: () => true,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: MediaQueryData(
            size: size,
            disableAnimations: disableAnimations,
          ),
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 800));
  }

  testWidgets('1366x768 renders full hero above fold with zero overflow',
      (tester) async {
    await pumpLanding(tester, size: const Size(1366, 768));

    expect(find.text('Split it.'), findsOneWidget);
    expect(find.text('Settle it.'), findsOneWidget);
    expect(find.text('Stay friends.'), findsOneWidget);
    expect(
      find.text(
        'Settliv is the free expense splitter built for India: rupees, UPI, no ads.',
      ),
      findsOneWidget,
    );
    expect(find.text('Create account'), findsWidgets);
    expect(find.text('Try it without signing up'), findsOneWidget);
    expect(find.text('Groups'), findsWidgets);
    expect(find.text('Settle up'), findsOneWidget);
    expect(find.text('UPI'), findsOneWidget);
    expect(find.text('Quick add'), findsOneWidget);
    expect(find.text('Paste SMS'), findsOneWidget);
    expect(find.text('Insights'), findsWidgets);

    // Primary CTA in the hero fits within 768px viewport height
    final heroBtnBox = tester.getBottomRight(find.text('Create account').first);
    expect(heroBtnBox.dy, lessThan(768));
  });

  testWidgets('1920x1080 renders full hero and rail click switches stage scene',
      (tester) async {
    await pumpLanding(tester, size: const Size(1920, 1080));

    expect(find.text('Groups · Invite by code, link, or username'), findsOneWidget);
    final upiBtn = find.text('UPI');
    await Scrollable.ensureVisible(tester.element(upiBtn), alignment: 0.5);
    await tester.pump();
    await tester.tap(upiBtn);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('UPI · Open UPI settlement directly'), findsOneWidget);
  });

  testWidgets('disableAnimations renders static hero composition',
      (tester) async {
    await pumpLanding(
      tester,
      size: const Size(1440, 900),
      disableAnimations: true,
    );

    expect(find.text('Split it.'), findsOneWidget);
    expect(find.text('Stay friends.'), findsOneWidget);
  });

  testWidgets('<900px stacks stage below copy without overflow',
      (tester) async {
    await pumpLanding(tester, size: const Size(820, 900));

    final h1Bottom = tester.getBottomLeft(find.text('Stay friends.')).dy;
    final stagePillTop = tester
        .getTopLeft(find.text('Groups · Invite by code, link, or username'))
        .dy;
    expect(stagePillTop, greaterThan(h1Bottom));
  });
}

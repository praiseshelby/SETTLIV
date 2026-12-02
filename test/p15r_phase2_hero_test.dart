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

    expect(find.text('Shared expenses,'), findsOneWidget);
    expect(find.text('settled cleanly.'), findsOneWidget);
    expect(
      find.text(
        'India-first expense splitting with UPI settlement. Free core. No ads.',
      ),
      findsOneWidget,
    );
    expect(find.text('Create account'), findsNWidgets(4));
    expect(find.text('Explore features'), findsOneWidget);
    expect(find.text('01'), findsNWidgets(2)); // stage badge + rail
    expect(find.text('Groups'), findsOneWidget);
    expect(find.text('Settle up'), findsOneWidget);
    expect(find.text('UPI settlement'), findsOneWidget);
    expect(find.text('Quick add'), findsOneWidget);
    expect(find.text('Paste bank SMS'), findsOneWidget);
    expect(find.text('Insights'), findsNWidgets(2));
    expect(find.text('Explore all features'), findsOneWidget);

    // Everything in the hero fits within 768px viewport height
    final heroBtnBox = tester.getBottomRight(find.text('Explore features'));
    expect(heroBtnBox.dy, lessThan(768));
  });

  testWidgets('1920x1080 renders full hero and rail click switches stage scene',
      (tester) async {
    await pumpLanding(tester, size: const Size(1920, 1080));

    expect(find.text('Groups · Code · Link · Username'), findsOneWidget);
    await tester.tap(find.text('UPI settlement'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 450));

    expect(find.text('UPI settlement · QR · Instant check'), findsOneWidget);
  });

  testWidgets('disableAnimations renders static hero composition',
      (tester) async {
    await pumpLanding(
      tester,
      size: const Size(1440, 900),
      disableAnimations: true,
    );

    expect(find.text('Shared expenses,'), findsOneWidget);
    expect(find.text('Explore all features'), findsOneWidget);
  });

  testWidgets('<900px stacks stage below copy without overflow',
      (tester) async {
    await pumpLanding(tester, size: const Size(820, 900));

    final h1Bottom = tester.getBottomLeft(find.text('settled cleanly.')).dy;
    final stagePillTop =
        tester.getTopLeft(find.text('Groups · Code · Link · Username')).dy;
    expect(stagePillTop, greaterThan(h1Bottom));
  });
}

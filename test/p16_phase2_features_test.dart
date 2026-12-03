import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/features/landing/presentation/landing_feature_illustrations.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  testWidgets('/features renders header, sticky index, 9 sections, and closing band',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createAppRouter(
      initialLocation: '/features',
      readAuthStatus: () => const AuthSignedOut(),
      hasPendingOAuthCode: () => false,
      isDesktopWebLandingEligible: () => true,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp.router(
          routerConfig: router,
          theme: AppTheme.light(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Everything Settliv does'), findsOneWidget);
    expect(find.text('01 Groups'), findsOneWidget);
    expect(find.text('09 Free'), findsOneWidget);
    expect(
      find.byType(LandingFeatureIllustrationPanel, skipOffstage: false),
      findsNWidgets(9),
    );
    expect(find.text('© 2026 Settliv', skipOffstage: false), findsOneWidget);
  });
}

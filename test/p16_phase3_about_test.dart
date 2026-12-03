import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  testWidgets('/about renders opening, How it works, Principles, Built line, and footer',
      (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createAppRouter(
      initialLocation: '/about',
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

    expect(find.text('Cleaner expense sharing, built for India.'), findsOneWidget);
    expect(find.text('Three'), findsOneWidget);
    expect(find.text('quiet steps'), findsOneWidget);
    expect(find.text('Add'), findsOneWidget);
    expect(find.text('Share'), findsOneWidget);
    expect(find.text('Settle'), findsOneWidget);
    expect(find.text('Free core', skipOffstage: false), findsOneWidget);
    expect(find.text('No ads or upsells', skipOffstage: false), findsOneWidget);
    expect(find.text('Private by default', skipOffstage: false), findsOneWidget);
    expect(find.text('India-first', skipOffstage: false), findsOneWidget);
    expect(
      find.text('Built with Flutter and Supabase.', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('© 2026 Settliv', skipOffstage: false), findsOneWidget);
  });
}

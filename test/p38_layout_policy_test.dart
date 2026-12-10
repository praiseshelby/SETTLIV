import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:settliv/core/auth/auth_provider.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/auth/demo_session_stub.dart';
import 'package:settliv/core/profile/app_view_offer_store_stub.dart';
import 'package:settliv/core/profile/device_profile.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/theme/app_theme.dart';
import 'package:settliv/core/widgets/demo_reminder_toast.dart';
import 'package:settliv/core/widgets/experience_shell.dart';
import 'package:settliv/core/widgets/guest_demo_strip.dart';
import 'package:settliv/core/widgets/phone_frame.dart';

class _GuestAuthNotifier extends AuthStateNotifier {
  @override
  AuthStatus build() => const AuthGuest();
}

void main() {
  group('B2: classifyDevice', () {
    test('detects phones with coarse+no-hover+minSide<600+mobile hint', () {
      // iPhone 14
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 390,
          userAgent:
              'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) AppleWebKit/605.1.15 Mobile/15E148',
          maxTouchPoints: 5,
        ),
        DeviceClass.phone,
      );
      // Pixel 7
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 412,
          userAgent:
              'Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 Chrome/116.0.0.0 Mobile Safari/537.36',
          maxTouchPoints: 5,
          userAgentDataMobile: true,
        ),
        DeviceClass.phone,
      );
      // Landscape phone still uses minScreenSideCssPx (390 < 600)
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 390,
          userAgent:
              'Mozilla/5.0 (Linux; Android 13; Pixel 7) Chrome/116.0 Mobile Safari/537.36',
          maxTouchPoints: 5,
        ),
        DeviceClass.phone,
      );
    });

    test('detects tablets including iPadOS Macintosh with touchPoints > 1', () {
      // iPad Mini / Pro
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 768,
          userAgent:
              'Mozilla/5.0 (iPad; CPU OS 16_0 like Mac OS X) AppleWebKit/605.1.15',
          maxTouchPoints: 5,
        ),
        DeviceClass.tablet,
      );
      // iPadOS Safari reporting Macintosh + maxTouchPoints=5
      expect(
        classifyDevice(
          hasCoarsePointer: false,
          hasNoHover: false,
          minScreenSideCssPx: 820,
          userAgent:
              'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15',
          maxTouchPoints: 5,
        ),
        DeviceClass.tablet,
      );
      // Galaxy Tab S8 (Android without Mobile)
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 800,
          userAgent:
              'Mozilla/5.0 (Linux; Android 12; SM-X700) AppleWebKit/537.36 Chrome/116.0 Safari/537.36',
          maxTouchPoints: 10,
          userAgentDataMobile: false,
        ),
        DeviceClass.tablet,
      );
    });

    test('detects desktop and smart TVs as desktop', () {
      expect(
        classifyDevice(
          hasCoarsePointer: false,
          hasNoHover: false,
          minScreenSideCssPx: 900,
          userAgent:
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0.0.0 Safari/537.36',
          maxTouchPoints: 0,
        ),
        DeviceClass.desktop,
      );
      // Smart TV / Tizen
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 1080,
          userAgent: 'Mozilla/5.0 (SMART-TV; Linux; Tizen 6.5)',
          maxTouchPoints: 0,
        ),
        DeviceClass.desktop,
      );
    });
  });

  group('B3: resolveEffectiveExperience', () {
    const phone = DeviceProfile(deviceClass: DeviceClass.phone);
    const tablet = DeviceProfile(deviceClass: DeviceClass.tablet);
    const desktop = DeviceProfile(deviceClass: DeviceClass.desktop);

    test('public/pre-dashboard routes ALWAYS use web layout', () {
      for (final profile in [phone, tablet, desktop]) {
        for (final mode in ExperienceMode.values) {
          expect(
            resolveEffectiveExperience(
              profile: profile,
              mode: mode,
              isDashboard: false,
            ),
            EffectiveExperience.web,
          );
        }
      }
    });

    test('tablets NEVER get app view or preview', () {
      for (final mode in ExperienceMode.values) {
        expect(
          resolveEffectiveExperience(
            profile: tablet,
            mode: mode,
            isDashboard: true,
          ),
          EffectiveExperience.web,
        );
      }
    });

    test('phones default to web and only use app when opted in', () {
      expect(
        resolveEffectiveExperience(profile: phone, mode: ExperienceMode.auto),
        EffectiveExperience.web,
      );
      expect(
        resolveEffectiveExperience(profile: phone, mode: ExperienceMode.web),
        EffectiveExperience.web,
      );
      expect(
        resolveEffectiveExperience(profile: phone, mode: ExperienceMode.app),
        EffectiveExperience.app,
      );
    });
  });

  group('B4: AppViewOfferStore 30-day gating', () {
    setUp(AppViewOfferStore.resetForTest);

    test('shows on phone when unset or >= 30 days old, suppressed < 30 days', () {
      final t0 = DateTime(2026, 1, 1);
      expect(AppViewOfferStore.shouldShowOffer(isPhone: false, now: t0), isFalse);
      expect(AppViewOfferStore.shouldShowOffer(isPhone: true, now: t0), isTrue);

      AppViewOfferStore.save('web', now: t0);
      expect(
        AppViewOfferStore.shouldShowOffer(
          isPhone: true,
          now: t0.add(const Duration(days: 29)),
        ),
        isFalse,
      );
      expect(
        AppViewOfferStore.shouldShowOffer(
          isPhone: true,
          now: t0.add(const Duration(days: 30)),
        ),
        isTrue,
      );
    });
  });

  group('B1: PhoneFrame uniform geometry & GuestDemoStrip clip', () {
    testWidgets('PhoneFrame has 10px uniform bezel, 36px cornerRadius, zero safe area',
        (tester) async {
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      EdgeInsets? innerPadding;
      EdgeInsets? innerViewPadding;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(_GuestAuthNotifier.new),
          ],
          child: MaterialApp(
            theme: AppTheme.dark(),
            home: Scaffold(
              body: PhoneFrame(
                child: Builder(
                  builder: (ctx) {
                    innerPadding = MediaQuery.paddingOf(ctx);
                    innerViewPadding = MediaQuery.viewPaddingOf(ctx);
                    return const Column(
                      children: [
                        GuestDemoStrip(variant: GuestDemoStripVariant.mobile),
                        Expanded(child: Center(child: Text('FrameBody'))),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(PhoneFrame.bezelWidth, 10.0);
      expect(PhoneFrame.cornerRadius, 36.0);
      expect(PhoneFrame.cornerRadius + PhoneFrame.bezelWidth, 46.0);
      expect(innerPadding, EdgeInsets.zero);
      expect(innerViewPadding, EdgeInsets.zero);

      final stripSize = tester.getSize(find.byType(GuestDemoStrip));
      expect(stripSize.height, 28.0);
    });

    for (final width in [320.0, 360.0, 390.0, 412.0]) {
      testWidgets('GuestDemoStrip renders without overflow at width $width',
          (tester) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authStateProvider.overrideWith(_GuestAuthNotifier.new),
            ],
            child: MaterialApp(
              theme: AppTheme.dark(),
              home: const Scaffold(
                body: GuestDemoStrip(variant: GuestDemoStripVariant.mobile),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        final rect = tester.getRect(find.byType(GuestDemoStrip));
        expect(rect.height, 28.0);
        expect(rect.width, width);
      });
    }
  });

  group('B4: Sequential overlay queue', () {
    setUp(() {
      AppViewOfferStore.resetForTest();
      DemoSession.clearEnteredDemo();
      DemoSession.setTourReminderPending(false);
    });

    testWidgets('phone guest sees tour offer -> app-view offer -> demo toast one at a time',
        (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final router = GoRouter(
        initialLocation: '/',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => ExperienceShell(
              navigationShell: shell,
              forceOverlayQueueInTests: true,
            ),
            branches: [
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (_, __) => const Scaffold(
                      body: Center(child: Text('HomeBody')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith(_GuestAuthNotifier.new),
            deviceProfileProvider.overrideWithValue(
              const DeviceProfile(deviceClass: DeviceClass.phone),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.dark(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Guest tour offer dialog is shown, NOT app-view offer yet.
      expect(find.text('Want a one-minute tour?'), findsOneWidget);
      expect(find.text('Prefer a full-screen feel?'), findsNothing);
      expect(find.byType(DemoReminderToast), findsNothing);

      // Skip tour -> Stage 2: Phone app-view offer sheet opens.
      await tester.tap(find.text('Skip to app'));
      await tester.pumpAndSettle();

      expect(find.text('Want a one-minute tour?'), findsNothing);
      expect(find.text('Prefer a full-screen feel?'), findsOneWidget);
      expect(find.byType(DemoReminderToast), findsNothing);

      // Stay on web -> Stage 2 closes, offer persisted, no simultaneous modals.
      await tester.tap(find.text('Stay on web'));
      await tester.pumpAndSettle();

      expect(find.text('Prefer a full-screen feel?'), findsNothing);
      expect(AppViewOfferStore.read()?.choice, 'web');
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/core/profile/device_profile.dart';
import 'package:settliv/core/profile/experience_mode.dart';
import 'package:settliv/core/profile/experience_session_stub.dart';
import 'package:settliv/routes/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('P40 F1: resolveInitialRouteForGo & AuthGuest stay on /signin|/signup', () {
    test('expired session counts as signed-out for signin/signup', () {
      expect(
        resolveInitialRouteForGo('signin', isSignedIn: true, isExpired: true),
        '/signin',
      );
      expect(
        resolveInitialRouteForGo('signup', isSignedIn: true, isExpired: true),
        '/signup',
      );
      expect(
        resolveInitialRouteForGo('signin', isSignedIn: true, isExpired: false),
        '/',
      );
      expect(
        resolveInitialRouteForGo('signup', isSignedIn: true, isExpired: false),
        '/',
      );
    });

    test('AuthGuest on /signin or /signup stays on auth screen without redirecting to dashboard', () {
      for (final route in ['/signin', '/signup']) {
        final router = createAppRouter(
          initialLocation: route,
          readAuthStatus: () => const AuthGuest(),
          isOnboardingPending: () => true,
        );
        expect(router.routeInformationProvider.value.uri.path, route);
      }
    });
  });

  group('P40 F3: AuthErrorMapper unreachable backend', () {
    test('maps network, 5xx and HTML/non-JSON errors to calm unreachable message', () {
      const expected = "Can't reach Settliv right now. Try again in a minute.";
      expect(AuthErrorMapper.map('SocketException: failed host lookup'), expected);
      expect(AuthErrorMapper.map('ClientException: Failed to fetch'), expected);
      expect(AuthErrorMapper.map('AuthRetryableFetchException: 526'), expected);
      expect(AuthErrorMapper.map('HTTP 502 Bad Gateway <!DOCTYPE html><html>'), expected);
      expect(AuthErrorMapper.map('FormatException: Unexpected character <'), expected);
    });
  });

  group('P40 F4: classifyDevice & layout policy', () {
    test('table of device classes including small portrait phone-like without Mobi UA', () {
      // iPhone
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 390,
          maxScreenSideCssPx: 844,
          userAgent: 'Mozilla/5.0 (iPhone; CPU iPhone OS 16_0 like Mac OS X) Mobile/15E148',
          maxTouchPoints: 5,
        ),
        DeviceClass.phone,
      );
      // Pixel
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 412,
          maxScreenSideCssPx: 915,
          userAgent: 'Mozilla/5.0 (Linux; Android 13; Pixel 7) Mobile Safari/537.36',
          maxTouchPoints: 5,
          userAgentDataMobile: true,
        ),
        DeviceClass.phone,
      );
      // Small portrait phone-like without Mobi hint (360x800, ratio >= 1.6)
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 360,
          maxScreenSideCssPx: 800,
          userAgent: 'Mozilla/5.0 (X11; Linux aarch64) Chrome/120.0.0.0 Safari/537.36',
          maxTouchPoints: 5,
        ),
        DeviceClass.phone,
      );
      // iPad Mini
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 768,
          maxScreenSideCssPx: 1024,
          userAgent: 'Mozilla/5.0 (iPad; CPU OS 16_0 like Mac OS X)',
          maxTouchPoints: 5,
        ),
        DeviceClass.tablet,
      );
      // iPadOS desktop UA
      expect(
        classifyDevice(
          hasCoarsePointer: false,
          hasNoHover: false,
          minScreenSideCssPx: 1024,
          maxScreenSideCssPx: 1366,
          userAgent: 'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) Safari/605.1.15',
          maxTouchPoints: 5,
        ),
        DeviceClass.tablet,
      );
      // Galaxy Tab
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 800,
          maxScreenSideCssPx: 1280,
          userAgent: 'Mozilla/5.0 (Linux; Android 12; SM-X700) Safari/537.36',
          maxTouchPoints: 10,
          userAgentDataMobile: false,
        ),
        DeviceClass.tablet,
      );
      // 1024x600 touch smart display -> tablet (desktopLike)
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 600,
          maxScreenSideCssPx: 1024,
          userAgent: 'Mozilla/5.0 (X11; Linux aarch64) Chrome/120.0.0.0',
          maxTouchPoints: 5,
        ),
        DeviceClass.tablet,
      );
      // TV
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 1080,
          maxScreenSideCssPx: 1920,
          userAgent: 'Mozilla/5.0 (SMART-TV; Linux; Tizen 6.5)',
          maxTouchPoints: 0,
        ),
        DeviceClass.desktop,
      );
      // Unfolded foldable (673x841 >= 600) -> tablet (desktopLike)
      expect(
        classifyDevice(
          hasCoarsePointer: true,
          hasNoHover: true,
          minScreenSideCssPx: 673,
          maxScreenSideCssPx: 841,
          userAgent: 'Mozilla/5.0 (Linux; Android 14; Pixel Fold) Mobile Safari/537.36',
          maxTouchPoints: 5,
        ),
        DeviceClass.tablet,
      );
      // Desktop
      expect(
        classifyDevice(
          hasCoarsePointer: false,
          hasNoHover: false,
          minScreenSideCssPx: 900,
          maxScreenSideCssPx: 1440,
          userAgent: 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) Chrome/120.0.0.0',
          maxTouchPoints: 0,
        ),
        DeviceClass.desktop,
      );
    });

    test('ExperienceModeNotifier persists phone layout independently and resets only desktopLike on exit', () async {
      ExperienceSession.resetForTest();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      const phone = DeviceProfile(deviceClass: DeviceClass.phone);
      final phoneNotifier = ExperienceModeNotifier(prefs, phone);
      expect(
        resolveEffectiveExperience(profile: phone, mode: phoneNotifier.state),
        EffectiveExperience.app,
      );
      await phoneNotifier.setMode(ExperienceMode.web);
      expect(ExperienceSession.readPhoneLayout(), 'web');
      await phoneNotifier.resetOnExit();
      expect(phoneNotifier.state, ExperienceMode.web);
      expect(ExperienceSession.readPhoneLayout(), 'web');

      const tablet = DeviceProfile(deviceClass: DeviceClass.tablet);
      final tabletNotifier = ExperienceModeNotifier(prefs, tablet);
      expect(
        resolveEffectiveExperience(profile: tablet, mode: tabletNotifier.state),
        EffectiveExperience.web,
      );
      await tabletNotifier.setMode(ExperienceMode.app);
      expect(ExperienceSession.readMode(), 'app');
      await tabletNotifier.resetOnExit();
      expect(tabletNotifier.state, ExperienceMode.auto);
      expect(ExperienceSession.readMode(), isNull);
    });
  });
}

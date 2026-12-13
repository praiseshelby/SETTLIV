import 'package:flutter_test/flutter_test.dart';
import 'package:settliv/core/auth/auth_repository.dart';
import 'package:settliv/routes/app_router.dart';

void main() {
  group('F6: resolveInitialRouteForGo', () {
    test('maps signin/signup/explore/default for signed-out and signed-in', () {
      expect(resolveInitialRouteForGo('signin', isSignedIn: false), '/signin');
      expect(resolveInitialRouteForGo('signup', isSignedIn: false), '/signup');
      expect(resolveInitialRouteForGo('signin', isSignedIn: true), '/');
      expect(resolveInitialRouteForGo('signup', isSignedIn: true), '/');
      expect(resolveInitialRouteForGo('explore', isSignedIn: false), '/demo-notice');
      expect(resolveInitialRouteForGo(null, isSignedIn: false), '/');
      expect(resolveInitialRouteForGo('unknown', isSignedIn: false), '/');
    });

    test('router on /signin during AuthLoading stays on /signin without /auth-loading flash', () {
      final router = createAppRouter(
        initialLocation: '/signin',
        readAuthStatus: () => const AuthLoading(),
      );
      expect(router.routeInformationProvider.value.uri.path, '/signin');
    });

    test('router on /signup during AuthLoading stays on /signup without /auth-loading flash', () {
      final router = createAppRouter(
        initialLocation: '/signup',
        readAuthStatus: () => const AuthLoading(),
      );
      expect(router.routeInformationProvider.value.uri.path, '/signup');
    });
  });
}

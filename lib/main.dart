import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/auth/auth_callback_classifier.dart';
import 'core/auth/auth_provider.dart';
import 'core/auth/auth_repository.dart';
import 'core/auth/demo_session_stub.dart'
    if (dart.library.js_interop) 'core/auth/demo_session_web.dart';
import 'core/auth/lock_screen.dart';
import 'core/auth/oauth_web_helper_stub.dart'
    if (dart.library.js_interop) 'core/auth/oauth_web_helper_web.dart';
import 'core/auth/screen_lock_provider.dart';
import 'core/config/app_config.dart';
import 'core/profile/experience_mode.dart';
import 'core/profile/layout_diagnostics_stub.dart'
    if (dart.library.js_interop) 'core/profile/layout_diagnostics_web.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/widgets/experience_transition_overlay.dart';
import 'core/widgets/phone_frame.dart';
import 'data/repositories/in_memory_app_repository.dart';
import 'data/repositories/join_code_helper.dart';
import 'intro_handshake_stub.dart'
    if (dart.library.js_interop) 'intro_handshake_web.dart';
import 'routes/app_router.dart';
import 'supabase_config.dart';

const String kBuildMarker = 'p40';

bool _isDashboardPath(String path) {
  if (path == '/welcome' ||
      path == '/signin' ||
      path == '/signup' ||
      path == '/demo-notice' ||
      path == '/auth-loading' ||
      path == '/privacy' ||
      path == '/reset-password' ||
      path == '/tour' ||
      path.startsWith('/join')) {
    return false;
  }
  return true;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  debugPrint(kBuildMarker);
  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (_) {}
  if (prefs != null) {
    final joinCode = extractJoinCodeFromUri(Uri.base);
    if (joinCode != null && joinCode.isNotEmpty) {
      await PendingJoinCodeStore(prefs).save(joinCode);
    }
  }
  try {
    await SupabaseConfig.initializeIfConfigured();
  } catch (e, st) {
    if (kDebugMode) {
      debugPrint('SupabaseConfig.initializeIfConfigured error: $e\n$st');
    }
  }
  if (kIsWeb && SupabaseConfig.isInitialized) {
    final preResult = classifyAuthCallback(Uri.base);
    if (preResult.hasCallbackParams) {
      if (preResult.errorCode != null ||
          preResult.reasonCode != null ||
          preResult.kind == AuthCallbackKind.emailLinkExpired ||
          preResult.kind == AuthCallbackKind.linkUsedOrInvalid ||
          preResult.kind == AuthCallbackKind.accessDenied) {
        debugPrint('Auth callback error: ${preResult.reasonCode ?? preResult.kind.name}');
        SupabaseConfig.pendingCallbackResult = preResult;
      } else if (preResult.code != null && preResult.code!.isNotEmpty) {
        try {
          if (Supabase.instance.client.auth.currentSession == null) {
            await Supabase.instance.client.auth
                .exchangeCodeForSession(preResult.code!);
          }
          if (preResult.kind == AuthCallbackKind.recovery) {
            SupabaseConfig.pendingCallbackResult = preResult;
          } else if (Supabase.instance.client.auth.currentSession == null &&
              preResult.kind == AuthCallbackKind.signupConfirmed) {
            SupabaseConfig.pendingCallbackResult = preResult;
          }
        } catch (e) {
          final errResult = classifyAuthCallback(Uri.base, exchangeError: e);
          debugPrint('Auth callback exchange failed: ${errResult.reasonCode ?? errResult.kind.name}');
          SupabaseConfig.pendingCallbackResult = errResult;
        }
      } else if (preResult.accessToken != null &&
          preResult.accessToken!.isNotEmpty) {
        if (preResult.kind == AuthCallbackKind.recovery) {
          SupabaseConfig.pendingCallbackResult = preResult;
        } else if (Supabase.instance.client.auth.currentSession == null &&
            preResult.kind == AuthCallbackKind.signupConfirmed) {
          SupabaseConfig.pendingCallbackResult = preResult;
        }
      }
      cleanAuthCallbackFromUrl();
    }
  }

  runApp(
    ProviderScope(
      overrides: [
        if (prefs != null) sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const SettlivApp(),
    ),
  );
}

/// Custom scroll behavior that hides scrollbars and overscroll glows app-wide,
/// while supporting touch, mouse drag, trackpad, and mouse wheel scrolling.
class SettlivScrollBehavior extends MaterialScrollBehavior {
  const SettlivScrollBehavior();

  @override
  Widget buildScrollbar(
      BuildContext context, Widget child, ScrollableDetails details) {
    // Hide ALL scrollbars
    return child;
  }

  @override
  Widget buildOverscrollIndicator(
      BuildContext context, Widget child, ScrollableDetails details) {
    // No overscroll glow
    return child;
  }

  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.trackpad,
      };
}

class SettlivApp extends ConsumerStatefulWidget {
  final GoRouter? router;
  final String? initialGoParam;
  const SettlivApp({super.key, this.router, this.initialGoParam});

  @override
  ConsumerState<SettlivApp> createState() => _SettlivAppState();
}

class _SettlivAppState extends ConsumerState<SettlivApp>
    with WidgetsBindingObserver {
  late bool _revealReady;
  bool _postRevealLite = false;
  Timer? _liteTimer;
  final ChangeNotifier _authRefresh = ChangeNotifier();
  GoRouter? _managedRouter;
  GoRouter? _observedRouter;
  String? _lastRoutePath;
  bool _exploreHandled = false;

  String? get _effectiveGo =>
      widget.initialGoParam ?? (kIsWeb ? Uri.base.queryParameters['go'] : null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (_effectiveGo == 'explore' &&
        DemoSession.isReloadNavigation() &&
        DemoSession.isEnteredDemo) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _exploreHandled) return;
        if (ref.read(authStateProvider) is AuthSignedOut) {
          _exploreHandled = true;
          unawaited(ref.read(authStateProvider.notifier).enterGuestMode());
        }
      });
    }
    _revealReady = !isIntroRevealSupported;
    if (!_revealReady) {
      listenForIntroReveal(() {
        if (mounted && !_revealReady) {
          setState(() {
            _revealReady = true;
            _postRevealLite = true;
          });
          _liteTimer?.cancel();
          _liteTimer = Timer(const Duration(milliseconds: 900), () {
            if (mounted && _postRevealLite) {
              setState(() => _postRevealLite = false);
            }
          });
        }
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(
        ref
            .read(appStateProvider.notifier)
            .refreshFromRemoteIfSupported()
            .catchError((_) {}),
      );
    }
  }

  @override
  void dispose() {
    _observedRouter?.routerDelegate.removeListener(_onRouterChanged);
    WidgetsBinding.instance.removeObserver(this);
    _liteTimer?.cancel();
    _authRefresh.dispose();
    super.dispose();
  }

  String _readRoutePath(GoRouter router) {
    final configUri = router.routerDelegate.currentConfiguration.uri;
    if (configUri.path.isNotEmpty) return configUri.path;
    return router.routeInformationProvider.value.uri.path;
  }

  void _onRouterChanged() {
    final router = _observedRouter;
    if (router == null) return;
    final nextPath = _readRoutePath(router);
    if (nextPath != _lastRoutePath) {
      _lastRoutePath = nextPath;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final profile = ref.watch(deviceProfileProvider);
    final mode = ref.watch(experienceModeProvider);
    ref.listen<AuthStatus>(authStateProvider, (_, next) {
      if (_effectiveGo == 'explore' &&
          DemoSession.isReloadNavigation() &&
          DemoSession.isEnteredDemo &&
          !_exploreHandled &&
          next is AuthSignedOut) {
        _exploreHandled = true;
        unawaited(ref.read(authStateProvider.notifier).enterGuestMode());
      }
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      _authRefresh.notifyListeners();
    });
    ref.listen<bool>(onboardingPendingProvider, (_, __) {
      // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
      _authRefresh.notifyListeners();
    });
    final hasStoredSession = () {
      try {
        if (!SupabaseConfig.isSupabaseConfigured ||
            !SupabaseConfig.isInitialized) {
          return false;
        }
        final session = Supabase.instance.client.auth.currentSession;
        if (session == null || session.isExpired) return false;
        final expiresIn = session.expiresIn;
        if (expiresIn != null && expiresIn <= 0) return false;
        final expiresAt = session.expiresAt;
        if (expiresAt != null &&
            expiresAt * 1000 <= DateTime.now().millisecondsSinceEpoch) {
          return false;
        }
        return true;
      } catch (_) {
        return false;
      }
    }();
    final router = widget.router ??
        (_managedRouter ??= createAppRouter(
          initialLocation: resolveInitialRouteForGo(
            _effectiveGo,
            isSignedIn: hasStoredSession,
          ),
          readAuthStatus: () => ref.read(authStateProvider),
          refreshListenable: _authRefresh,
          isOnboardingPending: () => ref.read(onboardingPendingProvider),
          readPendingJoinCode: () =>
              PendingJoinCodeStore(ref.read(sharedPreferencesProvider)).read(),
        ));
    if (!identical(_observedRouter, router)) {
      _observedRouter?.routerDelegate.removeListener(_onRouterChanged);
      _observedRouter = router;
      _lastRoutePath = _readRoutePath(router);
      router.routerDelegate.addListener(_onRouterChanged);
    }

    return MaterialApp.router(
      title: 'SETTLIV',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const SettlivScrollBehavior(),
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        final lockState = ref.watch(screenLockProvider);
        final Widget content = (AppConfig.kScreenLockEnabled && lockState.isLocked)
            ? const LockScreen()
            : child;

        final media = MediaQuery.of(context);
        final routePath = _readRoutePath(router);
        final isDashboard = _isDashboardPath(routePath);
        final effectiveExperience = resolveEffectiveExperience(
          profile: profile,
          mode: mode,
          isDashboard: isDashboard,
        );
        final showPhoneFrame = profile.isDesktopLike &&
            effectiveExperience == EffectiveExperience.app &&
            isDashboard;

        final layoutDiag = showPhoneFrame
            ? 'app_preview'
            : (profile.isPhone
                ? (effectiveExperience == EffectiveExperience.app
                    ? 'app_view'
                    : 'mobile_web')
                : (media.size.width >= 1100
                    ? 'web_expanded'
                    : 'web_compact'));
        setDocumentLayoutDiagnostics(
          device: profile.diagnosticName,
          layout: layoutDiag,
        );

        final Widget framed = showPhoneFrame
            ? PhoneFrame(child: content)
            : content;
        return TickerMode(
          enabled: _revealReady,
          child: MediaQuery(
            data: _postRevealLite
                ? media.copyWith(disableAnimations: true)
                : media,
            child: ExperienceTransitionOverlay(child: framed),
          ),
        );
      },
    );
  }
}

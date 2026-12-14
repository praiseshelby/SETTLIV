import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/auth/auth_provider.dart';
import '../core/auth/demo_session_stub.dart'
    if (dart.library.js_interop) '../core/auth/demo_session_web.dart';
import '../core/auth/oauth_web_helper_stub.dart'
    if (dart.library.js_interop) '../core/auth/oauth_web_helper_web.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/groups/presentation/groups_screen.dart';
import '../features/groups/presentation/widgets/join_and_invites_sheets.dart';
import '../data/repositories/join_code_helper.dart';
import '../features/activity/presentation/activity_screen.dart';
import '../features/insights/presentation/insights_screen.dart';
import '../features/plan/presentation/plan_screen.dart';
import '../features/balances/presentation/balances_screen.dart';
import '../features/add_expense/presentation/add_expense_screen.dart';
import '../features/group_detail/presentation/group_detail_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/recurring_expenses_screen.dart';
import '../features/auth/presentation/auth_screens.dart';
import '../features/auth/presentation/privacy_policy_screen.dart';
import '../features/auth/presentation/set_new_password_screen.dart';
import '../features/onboarding/presentation/demo_notice_screen.dart';
import '../features/onboarding/presentation/onboarding_tour_screen.dart';
import '../core/auth/auth_repository.dart';
import '../core/widgets/experience_shell.dart';
import '../core/theme/app_theme.dart';
import '../data/models/expense.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

/// Master toggle for the in-app Flutter landing pages.
/// Disabled in Prompt 19 in favor of the static landing site in `landing/`.
const bool kFlutterLandingEnabled = false;

/// Resolves the initial router path from the web `?go=` query parameter.
String resolveInitialRouteForGo(
  String? go, {
  bool isSignedIn = false,
  bool isExpired = false,
}) {
  final validSession = isSignedIn && !isExpired;
  switch (go) {
    case 'signin':
      return validSession ? '/' : '/signin';
    case 'signup':
      return validSession ? '/' : '/signup';
    case 'explore':
      if (DemoSession.isReloadNavigation() && DemoSession.isEnteredDemo) {
        return '/';
      }
      return '/demo-notice';
    default:
      return '/';
  }
}

bool _defaultLandingEligible() =>
    kFlutterLandingEnabled &&
    kIsWeb &&
    defaultTargetPlatform != TargetPlatform.android &&
    defaultTargetPlatform != TargetPlatform.iOS;

GoRouter createAppRouter({
  String initialLocation = '/',
  AuthStatus Function()? readAuthStatus,
  Listenable? refreshListenable,
  bool Function()? hasPendingOAuthCode,
  bool Function()? isOnboardingPending,
  bool Function()? isDesktopWebLandingEligible,
  String? Function()? readPendingJoinCode,
}) => GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: initialLocation,
  refreshListenable: refreshListenable,
  redirect: (context, state) {
    if (readAuthStatus == null) return null;
    final status = readAuthStatus();
    final loc = state.uri.path;
    final fullUri = state.uri.toString();
    final isAuthRoute =
        loc == '/welcome' || loc == '/signin' || loc == '/signup';
    final isLoadingRoute = loc == '/auth-loading';
    final isTourRoute = loc == '/tour';
    final landingEligible =
        (isDesktopWebLandingEligible ?? _defaultLandingEligible)();
    final pendingOAuth = hasPendingOAuthCode?.call() ??
        (Uri.base.queryParameters['code']?.isNotEmpty == true);
    final isLandingRoute =
        loc == '/' || loc == '/features' || loc == '/about';
    final isGuestOrSignedOut =
        status is AuthSignedOut || status is AuthGuest;
    final isPublicRoute = isAuthRoute ||
        loc == '/privacy' ||
        loc == '/demo-notice' ||
        (landingEligible &&
            isLandingRoute &&
            isGuestOrSignedOut &&
            !pendingOAuth);
    final debugRoute = state.uri.queryParameters['debug'] == 'route' ||
        Uri.base.queryParameters['debug'] == 'route';

    String? traceReturn(String? target, String reason) {
      if (debugRoute && landingEligible) {
        debugPrint(
          '[route-gate] loc=$loc status=${status.runtimeType} '
          'landingEligible=$landingEligible pendingOAuth=$pendingOAuth '
          'reason=$reason -> ${target ?? "stay"}',
        );
      }
      return target;
    }

    if (status is AuthLoading || (status is AuthSignedOut && pendingOAuth)) {
      if (landingEligible && isLandingRoute && !pendingOAuth) {
        return traceReturn(null, 'landing_during_auth_loading');
      }
      if (isLoadingRoute) return traceReturn(null, 'already_auth_loading');
      if (status is AuthLoading &&
          !pendingOAuth &&
          (loc == '/signin' || loc == '/signup')) {
        return traceReturn(null, 'auth_route_direct_during_loading');
      }
      if (fullUri == '/' || fullUri.isEmpty || isAuthRoute) {
        return traceReturn('/auth-loading', 'auth_loading_root');
      }
      return traceReturn(
        '/auth-loading?from=${Uri.encodeComponent(fullUri)}',
        'auth_loading_from',
      );
    }

    if (status is AuthRecoveryPending) {
      return traceReturn(
        loc == '/reset-password' ? null : '/reset-password',
        'recovery_pending',
      );
    }

    if (status is AuthSignedIn) {
      final onboardingPending = isOnboardingPending?.call() ?? false;
      if (onboardingPending) {
        return traceReturn(isTourRoute ? null : '/tour', 'signed_in_onboarding');
      }
      if (isTourRoute) {
        return traceReturn('/', 'signed_in_tour_done');
      }
      if (isAuthRoute || isLoadingRoute || loc == '/demo-notice') {
        final pendingJoin = readPendingJoinCode?.call() ??
            extractJoinCodeFromUri(Uri.base);
        if (pendingJoin != null && pendingJoin.isNotEmpty) {
          return traceReturn('/join?code=$pendingJoin', 'signed_in_pending_join');
        }
        final from = state.uri.queryParameters['from'];
        if (from != null &&
            from.startsWith('/') &&
            !from.startsWith('/welcome') &&
            !from.startsWith('/signin') &&
            !from.startsWith('/signup') &&
            !from.startsWith('/auth-loading') &&
            !from.startsWith('/tour')) {
          return traceReturn(from, 'signed_in_from');
        }
        return traceReturn('/', 'signed_in_home');
      }
      final urlJoin = state.uri.queryParameters['join'] ??
          readPendingJoinCode?.call() ??
          extractJoinCodeFromUri(Uri.base);
      if (urlJoin != null &&
          urlJoin.isNotEmpty &&
          loc != '/join' &&
          !loc.startsWith('/join/')) {
        return traceReturn('/join?code=$urlJoin', 'signed_in_url_join');
      }
      return traceReturn(null, 'signed_in_allow');
    }

    if (status is AuthGuest) {
      if (loc == '/signin' || loc == '/signup' || loc == '/demo-notice') {
        return traceReturn(null, 'guest_auth_or_demo_route');
      }
      final onboardingPending = isOnboardingPending?.call() ?? false;
      if (onboardingPending) {
        return traceReturn(isTourRoute ? null : '/tour', 'guest_onboarding');
      }
      if (loc == '/join' ||
          loc.startsWith('/join/') ||
          state.uri.queryParameters.containsKey('join') ||
          state.uri.queryParameters.containsKey('joinCode') ||
          state.uri.queryParameters.containsKey('invite')) {
        return traceReturn('/groups?sharingGate=1', 'guest_sharing_gate');
      }
      if (isAuthRoute || isLoadingRoute || isTourRoute) {
        final from = state.uri.queryParameters['from'];
        if (from != null &&
            from.startsWith('/') &&
            !from.startsWith('/welcome') &&
            !from.startsWith('/signin') &&
            !from.startsWith('/signup') &&
            !from.startsWith('/auth-loading') &&
            !from.startsWith('/tour')) {
          return traceReturn(from, 'guest_from');
        }
        return traceReturn(landingEligible ? '/app' : '/', 'guest_home');
      }
      return traceReturn(null, 'guest_allow');
    }

    if (status is AuthConfirmationPending) {
      if (isPublicRoute) return traceReturn(null, 'confirmation_public');
      return traceReturn('/signin', 'confirmation_signin');
    }

    if (status is AuthSignedOut) {
      if (isPublicRoute) return traceReturn(null, 'signed_out_public');
      if (isLoadingRoute) {
        final from = state.uri.queryParameters['from'];
        if (landingEligible && (from == null || from == '/')) {
          return traceReturn('/', 'signed_out_loading_to_landing');
        }
        return traceReturn('/welcome', 'signed_out_loading_to_welcome');
      }
      if (fullUri == '/' || fullUri.isEmpty) {
        return traceReturn('/welcome', 'signed_out_mobile_welcome');
      }
      return traceReturn(
        '/welcome?from=${Uri.encodeComponent(fullUri)}',
        'signed_out_from_welcome',
      );
    }

    return traceReturn(null, 'fallthrough');
  },
  errorBuilder: (context, state) {
    if (kDebugMode) {
      debugPrint('GoRouter errorBuilder (${state.uri}): ${state.error}');
    }
    return const WelcomeAuthScreen();
  },
  routes: [
    // 4-Tab Navigation Shell: Home, Groups, Records, Insights (+ is centre button)
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        final status = readAuthStatus?.call();
        final showLanding =
            (isDesktopWebLandingEligible ?? _defaultLandingEligible)() &&
                (status is AuthSignedOut ||
                    status is AuthGuest ||
                    status is AuthLoading) &&
                state.uri.path == '/';
        if (showLanding) {
          return navigationShell;
        }
        return ExperienceShell(
          navigationShell: navigationShell,
        );
      },
      branches: [
        // Tab 0: Home / Desktop-web Landing
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
            ),
            GoRoute(
              path: '/app',
              builder: (context, state) => const HomeScreen(),
            ),
          ],
        ),
        // Tab 1: Groups
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/groups',
              builder: (context, state) => const GroupsScreen(),
            ),
          ],
        ),
        // Tab 2: Records
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/records',
              builder: (context, state) => const ActivityScreen(),
            ),
          ],
        ),
        // Tab 3: Insights
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/insights',
              builder: (context, state) => const InsightsScreen(),
              routes: [
                GoRoute(
                  path: 'budgets',
                  builder: (context, state) => const InsightsScreen(initialTab: InsightsTab.budgets),
                ),
              ],
            ),
          ],
        ),
        // Tab 4: Budgets (Standalone top-level route on Web)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/budgets',
              builder: (context, state) => const PlanScreen(),
            ),
          ],
        ),
      ],
    ),

    // Backward-compatibility redirects
    GoRoute(
      path: '/activity',
      redirect: (context, state) => '/records',
    ),
    GoRoute(
      path: '/plan',
      redirect: (context, state) => '/insights/budgets',
    ),

    // Pushed routes (ABOVE the shell, docked bar is never shown on them)
    // 280ms fade + 8px rise + blur 8 to 0 page transition
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/balances',
      pageBuilder: (context, state) => _buildWebPageTransition(
        key: state.pageKey,
        child: const BalancesScreen(),
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/add',
      pageBuilder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        final initialExpense = extra?['initialExpense'] as Expense?;
        final initialText = extra?['initialText'] as String?;
        final preselectedGroupId = extra?['preselectedGroupId'] as String?;
        final initialTabIndex = (extra?['initialTabIndex'] as int?) ?? 0;

        return CustomTransitionPage<String?>(
          key: state.pageKey,
          child: AddExpenseScreen(
              initialExpense: initialExpense,
              initialText: initialText,
              preselectedGroupId: preselectedGroupId,
              initialTabIndex: initialTabIndex,
          ),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            const begin = Offset(0.0, 1.0);
            const end = Offset.zero;
            const curve = Curves.easeOutCubic;
            final tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
            return SlideTransition(
              position: animation.drive(tween),
              child: child,
            );
          },
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/group/:id',
      pageBuilder: (context, state) => _buildWebPageTransition(
        key: state.pageKey,
        child: GroupDetailScreen(groupId: state.pathParameters['id'] ?? ''),
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/settings',
      pageBuilder: (context, state) {
        final section = state.uri.queryParameters['section'];
        return _buildWebPageTransition(
          key: state.pageKey,
          child: SettingsScreen(initialSection: section),
        );
      },
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/settings/recurring',
      pageBuilder: (context, state) => _buildWebPageTransition(
        key: state.pageKey,
        child: const RecurringExpensesScreen(),
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/auth-loading',
      builder: (context, state) => const _AuthLoadingScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/welcome',
      builder: (context, state) => WelcomeAuthScreen(
        fromLocation: state.uri.queryParameters['from'],
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/signin',
      builder: (context, state) => AuthScreen(
        initialMode: AuthFormMode.signIn,
        fromLocation: state.uri.queryParameters['from'],
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/signup',
      builder: (context, state) => AuthScreen(
        initialMode: AuthFormMode.signUp,
        fromLocation: state.uri.queryParameters['from'],
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/demo-notice',
      builder: (context, state) => DemoNoticeScreen(
        fromLocation: state.uri.queryParameters['from'],
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/tour',
      builder: (context, state) => const OnboardingTourScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/privacy',
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/reset-password',
      builder: (context, state) => const SetNewPasswordScreen(),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/join',
      builder: (context, state) => JoinLinkPage(
        code: state.uri.queryParameters['code'] ??
            state.uri.queryParameters['join'],
      ),
    ),
    GoRoute(
      parentNavigatorKey: rootNavigatorKey,
      path: '/join/:code',
      builder: (context, state) => JoinLinkPage(
        code: state.pathParameters['code'],
      ),
    ),
  ],
);

Page<dynamic> _buildWebPageTransition({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 280),
    reverseTransitionDuration: const Duration(milliseconds: 240),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );

      final slide = Tween<Offset>(
        begin: const Offset(0.0, 0.012),
        end: Offset.zero,
      ).animate(curved);

      final fade = Tween<double>(begin: 0.0, end: 1.0).animate(curved);

      return AnimatedBuilder(
        animation: curved,
        builder: (context, _) {
          final blurSigma = (1.0 - curved.value) * 8.0;
          Widget content = FadeTransition(
            opacity: fade,
            child: SlideTransition(
              position: slide,
              child: child,
            ),
          );

          if (blurSigma > 0.4) {
            content = ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: content,
            );
          }
          return content;
        },
      );
    },
  );
}

final appRouter = createAppRouter();

class _AuthLoadingScreen extends ConsumerStatefulWidget {
  const _AuthLoadingScreen();

  @override
  ConsumerState<_AuthLoadingScreen> createState() => _AuthLoadingScreenState();
}

class _AuthLoadingScreenState extends ConsumerState<_AuthLoadingScreen> {
  Timer? _timeoutTimer;

  @override
  void initState() {
    super.initState();
    _timeoutTimer = Timer(const Duration(seconds: 6), () {
      if (!mounted) return;
      ref.read(authStateProvider.notifier).forceSignedOut();
      replaceUrlToWelcome();
      context.go('/welcome');
    });
  }

  @override
  void dispose() {
    _timeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.settliv.canvas,
      body: const SizedBox.shrink(),
    );
  }
}

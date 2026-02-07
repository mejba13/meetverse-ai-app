import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/providers/biometric_provider.dart';
import '../../features/auth/presentation/screens/biometric_gate_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/meeting_room/presentation/screens/pre_join_screen.dart';
import '../../features/meeting_room/presentation/screens/meeting_room_screen.dart';
import '../../features/action_items/presentation/screens/action_items_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/preferences_screen.dart';
import '../../features/ai_features/presentation/screens/ai_summary_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/organization/presentation/screens/organization_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import 'page_transitions.dart';
import 'route_names.dart';
import 'shell_scaffold.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  final biometricRequired = ref.watch(biometricEnabledProvider).valueOrNull ?? false;
  final biometricPassed = ref.watch(biometricPassedProvider);

  return GoRouter(
    initialLocation: RouteNames.dashboard,
    debugLogDiagnostics: true,
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isAuthRoute = state.matchedLocation == RouteNames.login ||
          state.matchedLocation == RouteNames.register;
      final isBiometricRoute = state.matchedLocation == RouteNames.biometric;

      if (!isLoggedIn && !isAuthRoute) return RouteNames.login;
      if (isLoggedIn && isAuthRoute) return RouteNames.dashboard;

      // Biometric gate: redirect to biometric screen if enabled and not yet passed
      if (isLoggedIn && biometricRequired && !biometricPassed && !isBiometricRoute) {
        return RouteNames.biometric;
      }
      if (isBiometricRoute && (!biometricRequired || biometricPassed)) {
        return RouteNames.dashboard;
      }

      return null;
    },
    routes: [
      // Auth routes (outside shell)
      GoRoute(
        path: RouteNames.login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteNames.biometric,
        name: 'biometric',
        builder: (context, state) => const BiometricGateScreen(),
      ),

      // Main shell with bottom nav
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          // Dashboard tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.dashboard,
                name: 'dashboard',
                builder: (context, state) => const DashboardScreen(),
              ),
            ],
          ),
          // Action Items tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.actionItems,
                name: 'actionItems',
                builder: (context, state) => const ActionItemsScreen(),
              ),
            ],
          ),
          // Notifications tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.notifications,
                name: 'notifications',
                builder: (context, state) => const NotificationsScreen(),
              ),
            ],
          ),
          // Profile tab
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: RouteNames.profile,
                name: 'profile',
                builder: (context, state) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'edit',
                    name: 'editProfile',
                    builder: (context, state) => const EditProfileScreen(),
                  ),
                  GoRoute(
                    path: 'preferences',
                    name: 'preferences',
                    builder: (context, state) => const PreferencesScreen(),
                  ),
                  GoRoute(
                    path: 'organization',
                    name: 'organization',
                    builder: (context, state) => const OrganizationScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),

      // Full-screen routes (outside shell) with slide-up transitions
      GoRoute(
        path: RouteNames.preJoin,
        name: 'preJoin',
        pageBuilder: (context, state) {
          final meetingId = state.pathParameters['id']!;
          return slideUpTransitionPage(
            key: state.pageKey,
            child: PreJoinScreen(meetingId: meetingId),
          );
        },
      ),
      GoRoute(
        path: RouteNames.meetingRoom,
        name: 'meetingRoom',
        pageBuilder: (context, state) {
          final meetingId = state.pathParameters['id']!;
          return slideUpTransitionPage(
            key: state.pageKey,
            child: MeetingRoomScreen(meetingId: meetingId),
          );
        },
      ),
      GoRoute(
        path: RouteNames.aiSummary,
        name: 'aiSummary',
        pageBuilder: (context, state) {
          final meetingId = state.pathParameters['id']!;
          return slideUpTransitionPage(
            key: state.pageKey,
            child: AiSummaryScreen(meetingId: meetingId),
          );
        },
      ),
      GoRoute(
        path: RouteNames.search,
        name: 'search',
        pageBuilder: (context, state) => fadeTransitionPage(
          key: state.pageKey,
          child: const SearchScreen(),
        ),
      ),
      GoRoute(
        path: RouteNames.meetingChat,
        name: 'meetingChat',
        pageBuilder: (context, state) {
          final meetingId = state.pathParameters['id']!;
          return slideUpTransitionPage(
            key: state.pageKey,
            child: ChatScreen(meetingId: meetingId),
          );
        },
      ),
    ],
  );
});

import 'package:go_router/go_router.dart';
import '../../features/accounts/screens/add_account_screen.dart';
import '../../features/accounts/screens/code_list_screen.dart';
import '../../features/accounts/screens/manual_entry_screen.dart';
import '../../features/auth/screens/lock_screen.dart';
import '../../features/auth/screens/pin_setup_screen.dart';
import '../../features/onboarding/screens/onboarding_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../shared/widgets/bottom_nav_shell.dart';
import 'routes.dart';

/// Returns the list of top-level routes for the app.
///
/// The redirect logic lives in [main.dart] (inside [_MFAuthAppState]) so it
/// can directly call `ref.read(...)` without a provider dependency cycle.
List<RouteBase> buildRoutes() => [
      GoRoute(
        path: Routes.lock,
        builder: (_, _) => const LockScreen(),
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
        routes: [
          GoRoute(
            path: 'pin-setup',
            builder: (_, _) => const PinSetupScreen(),
          ),
        ],
      ),
      // Full-screen account screens (outside the shell — no bottom nav)
      GoRoute(
        path: Routes.addAccount,
        builder: (_, _) => const AddAccountScreen(),
        routes: [
          GoRoute(
            path: 'manual',
            builder: (_, _) => const ManualEntryScreen(),
          ),
        ],
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => BottomNavShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.codes,
                builder: (_, _) => const CodeListScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.settings,
                builder: (_, _) => const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ];

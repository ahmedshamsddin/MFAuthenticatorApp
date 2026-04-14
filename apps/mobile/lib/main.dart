import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/providers/app_lock_provider.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/storage/storage_service.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/pin_provider.dart';
import 'features/settings/screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load persisted PIN and accounts JSON from secure storage before runApp so
  // that providers can start synchronously without an async loading state.
  final saved = await StorageService.loadAll();

  runApp(
    ProviderScope(
      overrides: [
        preloadedPinProvider.overrideWithValue(saved.pin),
        preloadedAccountsJsonProvider.overrideWithValue(saved.accountsJson),
      ],
      child: const MFAuthApp(),
    ),
  );
}

class MFAuthApp extends ConsumerStatefulWidget {
  const MFAuthApp({super.key});

  @override
  ConsumerState<MFAuthApp> createState() => _MFAuthAppState();
}

class _MFAuthAppState extends ConsumerState<MFAuthApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = GoRouter(
      initialLocation: Routes.lock,
      redirect: _redirect,
      routes: buildRoutes(),
    );
  }

  String? _redirect(BuildContext context, GoRouterState state) {
    final lockStatus = ref.read(appLockProvider);
    final pin = ref.read(pinProvider);
    final location = state.matchedLocation;

    // No PIN set → must complete onboarding first
    if (pin == null) {
      if (location.startsWith('/onboarding')) return null;
      return Routes.onboarding;
    }

    // PIN exists but app is locked → show lock screen
    if (lockStatus == AppLockStatus.locked) {
      if (location == Routes.lock) return null;
      return Routes.lock;
    }

    // Unlocked → redirect away from lock/onboarding to codes
    if (location == Routes.lock || location.startsWith('/onboarding')) {
      return Routes.codes;
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Refresh GoRouter whenever lock or PIN state changes so redirect re-fires.
    ref.listen(appLockProvider, (_, _) => _router.refresh());
    ref.listen(pinProvider, (_, _) => _router.refresh());

    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'MF Authenticator',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
    );
  }
}

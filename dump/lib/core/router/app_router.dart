import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/identity_screen.dart';
import '../../features/intake/presentation/intake_screen.dart';
import '../../features/vault/presentation/vault_screen.dart';
import '../../features/nexus/presentation/nexus_screen.dart';
import '../../features/lab/presentation/lab_screen.dart';
import '../shell/main_shell.dart';
import '../providers/auth_provider.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authStateProvider);
  return GoRouter(
    initialLocation: '/vault',
    redirect: (context, state) {
      final isLoggedIn = authState.valueOrNull != null;
      final isLoginRoute = state.matchedLocation == '/login';
      if (!isLoggedIn && !isLoginRoute) return '/login';
      if (isLoggedIn && isLoginRoute) return '/vault';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/vault',
            builder: (context, state) => const VaultScreen(),
          ),
          GoRoute(
            path: '/intake',
            builder: (context, state) => const IntakeScreen(),
          ),
          GoRoute(
            path: '/nexus',
            builder: (context, state) => const NexusScreen(),
          ),
          GoRoute(
            path: '/lab',
            builder: (context, state) => const LabScreen(),
          ),
          GoRoute(
            path: '/identity',
            builder: (context, state) => const IdentityScreen(),
          ),
        ],
      ),
    ],
  );
});

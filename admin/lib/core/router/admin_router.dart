import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fasoskills_core/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:fasoskills_core/features/auth/presentation/screens/splash_screen.dart';
import 'package:fasoskills_core/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:fasoskills_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:fasoskills_core/core/theme/app_theme.dart';
import '../di/injection.dart';

import '../../features/auth/presentation/screens/admin_login_screen.dart';
import '../../features/dashboard/presentation/screens/admin_dashboard_screen.dart';
import '../../features/artisans/presentation/screens/admin_artisans_screen.dart';
import '../../features/artisans/presentation/screens/admin_artisan_detail_screen.dart';
import '../../features/categories/presentation/screens/admin_categories_screen.dart';
import '../../features/moderation/presentation/screens/admin_moderation_screen.dart';
import '../../features/profile/presentation/screens/admin_profile_screen.dart';

import '../../features/dashboard/presentation/screens/admin_users_screen.dart';
import '../../features/dashboard/presentation/screens/admin_requests_screen.dart';
import '../../features/dashboard/presentation/screens/admin_claims_screen.dart';
import '../../features/dashboard/presentation/screens/admin_administrators_screen.dart';
import '../../features/dashboard/presentation/screens/admin_audit_logs_screen.dart';
import '../../features/dashboard/presentation/screens/admin_settings_screen.dart';
import '../../features/dashboard/presentation/screens/admin_stats_screen.dart';

/// Navigation of the administration app (§7.2).
/// Every `/admin/*` screen requires an authenticated administrator; the
/// [AuthBloc] already refuses any other role, this guard is a second barrier.
class AdminRouter {
  final AuthBloc authBloc;

  AdminRouter({required this.authBloc});

  static const home = '/admin/dashboard';

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (BuildContext context, GoRouterState state) {
      final authState = authBloc.state;
      final loc = state.matchedLocation;
      final isSplash = loc == '/splash';
      final isLogin = loc == '/login' || loc == '/forgot-password';

      if (authState is AuthInitial) return isSplash ? null : '/splash';
      if (authState is AuthLoading && isSplash) return null;

      final isAdmin = authState is Authenticated && authState.user.isAdmin;
      if (!isAdmin) return isLogin ? null : '/login';

      if (isSplash || isLogin) return home;
      return null;
    },
    routes: [
      GoRoute(
          path: '/splash', builder: (context, state) => const SplashScreen()),
      GoRoute(
          path: '/login',
          builder: (context, state) => const AdminLoginScreen()),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => ForgotPasswordScreen(
          repository: getIt<AuthRepository>(),
          initialEmail: state.uri.queryParameters['email'],
          accentColor: AppTheme.adminIndigo,
          onDone: () => context.go('/login'),
        ),
      ),
      GoRoute(
          path: '/admin/dashboard',
          builder: (context, state) => const AdminDashboardScreen()),
      GoRoute(
          path: '/admin/users',
          builder: (context, state) => const AdminUsersScreen()),
      GoRoute(
          path: '/admin/artisans',
          builder: (context, state) => const AdminArtisansScreen()),
      GoRoute(
        path: '/admin/artisans/:id',
        builder: (context, state) =>
            AdminArtisanDetailScreen(artisanId: state.pathParameters['id']!),
      ),
      GoRoute(
          path: '/admin/categories',
          builder: (context, state) => const AdminCategoriesScreen()),
      GoRoute(
          path: '/admin/requests',
          builder: (context, state) => const AdminRequestsScreen()),
      GoRoute(
          path: '/admin/claims',
          builder: (context, state) => const AdminClaimsScreen()),
      GoRoute(
          path: '/admin/stats',
          builder: (context, state) => const AdminStatsScreen()),
      GoRoute(
          path: '/admin/administrators',
          builder: (context, state) => const AdminAdministratorsScreen()),
      GoRoute(
          path: '/admin/audit-logs',
          builder: (context, state) => const AdminAuditLogsScreen()),
      GoRoute(
          path: '/admin/settings',
          builder: (context, state) => const AdminSettingsScreen()),
      GoRoute(
          path: '/admin/moderation',
          builder: (context, state) => const AdminModerationScreen()),
      GoRoute(
          path: '/admin/profile',
          builder: (context, state) => const AdminProfileScreen()),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

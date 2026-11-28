import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:fasoskills_core/core/theme/app_theme.dart';
import 'package:fasoskills_core/features/auth/presentation/bloc/auth_bloc.dart';

import 'core/di/injection.dart';
import 'core/router/admin_router.dart';
import 'features/dashboard/presentation/bloc/admin_dashboard_bloc.dart';
import 'features/artisans/presentation/bloc/admin_artisans_bloc.dart';
import 'features/categories/presentation/bloc/categories_bloc.dart';
import 'features/moderation/presentation/bloc/moderation_bloc.dart';

/// FasoSkills Admin: back-office built and shipped separately from the
/// client/artisan app, so that no administration code is embedded in it.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr_FR');
  await setupDependencyInjection();
  runApp(const FasoSkillsAdminApp());
}

class FasoSkillsAdminApp extends StatefulWidget {
  const FasoSkillsAdminApp({super.key});

  @override
  State<FasoSkillsAdminApp> createState() => _FasoSkillsAdminAppState();
}

class _FasoSkillsAdminAppState extends State<FasoSkillsAdminApp> {
  late final AuthBloc _authBloc = getIt<AuthBloc>();
  late final AdminRouter _router = AdminRouter(authBloc: _authBloc);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: _authBloc),
        BlocProvider<AdminDashboardBloc>(
            create: (_) => getIt<AdminDashboardBloc>()),
        BlocProvider<AdminArtisansBloc>(
            create: (_) => getIt<AdminArtisansBloc>()),
        BlocProvider<CategoriesBloc>(create: (_) => getIt<CategoriesBloc>()),
        BlocProvider<ModerationBloc>(create: (_) => getIt<ModerationBloc>()),
      ],
      child: MaterialApp.router(
        title: 'FasoSkills Admin',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: _router.router,
      ),
    );
  }
}

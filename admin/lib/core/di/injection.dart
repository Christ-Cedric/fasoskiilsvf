import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:fasoskills_core/core/network/api_client.dart';
import 'package:fasoskills_core/core/storage/cache_service.dart';
import 'package:fasoskills_core/core/storage/secure_storage_service.dart';
import 'package:fasoskills_core/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:fasoskills_core/features/auth/domain/repositories/auth_repository.dart';
import 'package:fasoskills_core/features/auth/presentation/bloc/auth_bloc.dart';

import '../../features/dashboard/domain/repositories/admin_dashboard_repository.dart';
import '../../features/dashboard/data/repositories/admin_dashboard_repository_impl.dart';
import '../../features/dashboard/presentation/bloc/admin_dashboard_bloc.dart';

import '../../features/artisans/domain/repositories/admin_artisans_repository.dart';
import '../../features/artisans/data/repositories/admin_artisans_repository_impl.dart';
import '../../features/artisans/presentation/bloc/admin_artisans_bloc.dart';

import '../../features/categories/domain/repositories/admin_categories_repository.dart';
import '../../features/categories/data/repositories/admin_categories_repository_impl.dart';
import '../../features/categories/presentation/bloc/categories_bloc.dart';

import '../../features/moderation/domain/repositories/moderation_repository.dart';
import '../../features/moderation/data/repositories/moderation_repository_impl.dart';
import '../../features/moderation/presentation/bloc/moderation_bloc.dart';

import '../../features/dashboard/domain/repositories/admin_extended_repository.dart';
import '../../features/dashboard/data/repositories/admin_extended_repository_impl.dart';

final getIt = GetIt.instance;

/// Composition root of the administration app (F4).
Future<void> setupDependencyInjection() async {
  // 1. Core services & storage
  getIt.registerLazySingleton<SecureStorageService>(
      () => SecureStorageService());
  getIt.registerLazySingleton<CacheService>(() => CacheService());
  getIt.registerLazySingleton<http.Client>(() => http.Client());

  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(
      client: getIt<http.Client>(),
      storage: getIt<SecureStorageService>(),
    ),
  );

  // 2. Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      apiClient: getIt<ApiClient>(),
      storage: getIt<SecureStorageService>(),
    ),
  );

  getIt.registerLazySingleton<AdminDashboardRepository>(
    () => AdminDashboardRepositoryImpl(
      apiClient: getIt<ApiClient>(),
      cacheService: getIt<CacheService>(),
    ),
  );

  getIt.registerLazySingleton<AdminExtendedRepository>(
    () => AdminExtendedRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<AdminArtisansRepository>(
    () => AdminArtisansRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<AdminCategoriesRepository>(
    () => AdminCategoriesRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  getIt.registerLazySingleton<ModerationRepository>(
    () => ModerationRepositoryImpl(apiClient: getIt<ApiClient>()),
  );

  // 3. BLoCs
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(
      authRepository: getIt<AuthRepository>(),
      // Only administrators may open a session in the back-office.
      allowedRoles: const {'admin'},
      roleDeniedMessage: 'Accès réservé aux administrateurs FasoSkills.',
    ),
  );

  getIt.registerFactory<AdminDashboardBloc>(
    () => AdminDashboardBloc(
      dashboardRepository: getIt<AdminDashboardRepository>(),
      artisansRepository: getIt<AdminArtisansRepository>(),
      categoriesRepository: getIt<AdminCategoriesRepository>(),
    ),
  );

  getIt.registerFactory<AdminArtisansBloc>(
    () => AdminArtisansBloc(repository: getIt<AdminArtisansRepository>()),
  );

  getIt.registerFactory<CategoriesBloc>(
    () => CategoriesBloc(repository: getIt<AdminCategoriesRepository>()),
  );

  getIt.registerFactory<ModerationBloc>(
    () => ModerationBloc(repository: getIt<ModerationRepository>()),
  );
}
